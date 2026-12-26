#import "RimeBridge.h"
#include <rime_api.h>

@interface RimeBridge ()
@property (nonatomic, assign) RimeSessionId sessionId;
@property (nonatomic, assign) BOOL started;
@property (nonatomic, assign) BOOL setupDone;
@property (nonatomic, copy) NSString *savedSharedDir;
@property (nonatomic, copy) NSString *savedUserDir;
@end

@implementation RimeBridge

+ (instancetype)shared {
    static RimeBridge *instance = nil;
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{
        instance = [[self alloc] init];
    });
    return instance;
}

- (void)startWithSharedDataDir:(NSString *)sharedDir userDataDir:(NSString *)userDir {
    if (self.started) { return; }
    RimeApi *api = rime_get_api();
    if (!api) { return; }

    self.savedSharedDir = sharedDir;
    self.savedUserDir = userDir;

    RIME_STRUCT(RimeTraits, traits);
    traits.shared_data_dir = sharedDir.UTF8String;
    traits.user_data_dir = userDir.UTF8String;
    traits.distribution_name = "MyRimeKeyboard";
    traits.distribution_code_name = "MyRimeKeyboard";
    traits.distribution_version = "1.3";
    traits.app_name = "rime.ios.custom";

    if (!self.setupDone) {
        api->setup(&traits);
        self.setupDone = YES;
    }
    api->initialize(&traits);
    self.sessionId = api->create_session();
    self.started = YES;
}

- (BOOL)redeployWithSchema:(NSString *)schemaId {
    RimeApi *api = rime_get_api();
    if (!api || !self.savedSharedDir || !self.savedUserDir) { return NO; }

    if (self.sessionId) {
        api->clear_composition(self.sessionId);
        api->destroy_session(self.sessionId);
        self.sessionId = 0;
    }
    if (self.started) {
        api->finalize();
        self.started = NO;
    }

    RIME_STRUCT(RimeTraits, traits);
    traits.shared_data_dir = self.savedSharedDir.UTF8String;
    traits.user_data_dir = self.savedUserDir.UTF8String;
    traits.distribution_name = "MyRimeKeyboard";
    traits.distribution_code_name = "MyRimeKeyboard";
    traits.distribution_version = "1.3";
    traits.app_name = "rime.ios.custom";

    api->initialize(&traits);
    self.sessionId = api->create_session();
    self.started = YES;

    if (!self.sessionId) { return NO; }
    if (schemaId.length == 0) { return YES; }

    BOOL ok = api->select_schema(self.sessionId, schemaId.UTF8String) ? YES : NO;
    if (!ok && ![schemaId isEqualToString:@"rime_frost"]) {
        api->select_schema(self.sessionId, "rime_frost");
        return NO;
    }
    return ok;
}

- (void)syncUserData {
    RimeApi *api = rime_get_api();
    if (!api || !self.started) { return; }
    if (api->sync_user_data) {
        api->sync_user_data();
    }
}

- (BOOL)selectSchema:(NSString *)schemaId {
    RimeApi *api = rime_get_api();
    if (!api || !self.sessionId) { return NO; }
    return api->select_schema(self.sessionId, schemaId.UTF8String) ? YES : NO;
}

- (BOOL)processKey:(int32_t)keycode modifiers:(int32_t)modifiers {
    RimeApi *api = rime_get_api();
    if (!api || !self.sessionId) { return NO; }
    return api->process_key(self.sessionId, keycode, modifiers) ? YES : NO;
}

/// 严格钳制在 [0, totalLen] 范围内移动拼音光标，禁止从末尾右滑绕回开头
- (BOOL)moveCaretByOffset:(NSInteger)delta {
    RimeApi *api = rime_get_api();
    if (!api || !self.sessionId || delta == 0) { return NO; }
    if (!api->get_input || !api->get_caret_pos || !api->set_caret_pos) { return NO; }

    const char *raw = api->get_input(self.sessionId);
    if (raw == NULL || raw[0] == '\0') { return NO; }

    NSInteger totalLen = (NSInteger)strlen(raw);
    NSInteger current = (NSInteger)api->get_caret_pos(self.sessionId);
    NSInteger target = current + delta;
    if (target < 0) { target = 0; }
    if (target > totalLen) { target = totalLen; }
    if (target == current) { return NO; }

    api->set_caret_pos(self.sessionId, (size_t)target);
    return YES;
}

- (BOOL)selectCandidateAtIndex:(NSInteger)index {
    RimeApi *api = rime_get_api();
    if (!api || !self.sessionId) { return NO; }
    return api->select_candidate_on_current_page(self.sessionId, (size_t)index) ? YES : NO;
}

/// 调用 librime 原生接口删除用户词典词条
- (BOOL)deleteCandidateGlobal:(NSInteger)index {
    RimeApi *api = rime_get_api();
    if (!api || !self.sessionId || index < 0 || !api->delete_candidate) { return NO; }
    return api->delete_candidate(self.sessionId, (size_t)index) ? YES : NO;
}

- (void)clearComposition {
    RimeApi *api = rime_get_api();
    if (!api || !self.sessionId) { return; }
    api->clear_composition(self.sessionId);
}

- (BOOL)isComposing {
    RimeApi *api = rime_get_api();
    if (!api || !self.sessionId) { return NO; }
    if (api->get_input) {
        const char *raw = api->get_input(self.sessionId);
        return (raw != NULL && raw[0] != '\0');
    }
    RIME_STRUCT(RimeContext, context);
    BOOL composing = NO;
    if (api->get_context(self.sessionId, &context)) {
        composing = (context.composition.length > 0);
        api->free_context(&context);
    }
    return composing;
}

- (nullable NSString *)preeditText {
    RimeApi *api = rime_get_api();
    if (!api || !self.sessionId) { return nil; }
    RIME_STRUCT(RimeContext, context);
    NSString *result = nil;
    if (api->get_context(self.sessionId, &context)) {
        if (context.composition.preedit != NULL) {
            result = [NSString stringWithUTF8String:context.composition.preedit];
        }
        api->free_context(&context);
    }
    return result;
}

- (nullable NSString *)rawInput {
    RimeApi *api = rime_get_api();
    if (!api || !self.sessionId || !api->get_input) { return nil; }
    const char *raw = api->get_input(self.sessionId);
    if (raw == NULL) { return nil; }
    return [NSString stringWithUTF8String:raw];
}

- (NSInteger)caretPosition {
    RimeApi *api = rime_get_api();
    if (!api || !self.sessionId) { return 0; }
    RIME_STRUCT(RimeContext, context);
    if (!api->get_context(self.sessionId, &context)) { return 0; }

    NSInteger utf16Pos = 0;
    if (context.composition.preedit && context.composition.cursor_pos > 0) {
        int byteLen = context.composition.cursor_pos;
        if (context.composition.length > 0 && byteLen > context.composition.length) {
            byteLen = context.composition.length;
        }
        NSString *prefix = [[NSString alloc] initWithBytes:context.composition.preedit
                                                    length:byteLen
                                                  encoding:NSUTF8StringEncoding];
        utf16Pos = prefix ? prefix.length : byteLen;
    }
    api->free_context(&context);
    return utf16Pos;
}

- (nullable NSString *)consumeCommitText {
    RimeApi *api = rime_get_api();
    if (!api || !self.sessionId) { return nil; }
    RIME_STRUCT(RimeCommit, commit);
    NSString *result = nil;
    if (api->get_commit(self.sessionId, &commit)) {
        if (commit.text != NULL) {
            result = [NSString stringWithUTF8String:commit.text];
        }
        api->free_commit(&commit);
    }
    return result;
}

- (NSArray<NSString *> *)candidates {
    RimeApi *api = rime_get_api();
    if (!api || !self.sessionId) { return @[]; }
    NSMutableArray<NSString *> *list = [NSMutableArray array];
    RIME_STRUCT(RimeContext, context);
    if (api->get_context(self.sessionId, &context)) {
        for (int i = 0; i < context.menu.num_candidates; i++) {
            const char *text = context.menu.candidates[i].text;
            if (text != NULL) {
                [list addObject:[NSString stringWithUTF8String:text]];
            }
        }
        api->free_context(&context);
    }
    return list;
}

- (NSArray<NSString *> *)fetchCandidates:(NSInteger)limit {
    RimeApi *api = rime_get_api();
    if (!api || !self.sessionId || limit <= 0) { return @[]; }

    BOOL movedToEnd = NO;
    size_t savedCaret = 0;
    if (api->get_input && api->get_caret_pos && api->set_caret_pos) {
        const char *rawInput = api->get_input(self.sessionId);
        if (rawInput != NULL) {
            size_t totalLen = strlen(rawInput);
            savedCaret = api->get_caret_pos(self.sessionId);
            if (savedCaret < totalLen) {
                api->set_caret_pos(self.sessionId, totalLen);
                movedToEnd = YES;
            }
        }
    }

    NSMutableArray<NSString *> *list = [NSMutableArray array];
    RimeCandidateListIterator iterator = {0};
    if (api->candidate_list_begin(self.sessionId, &iterator)) {
        while (api->candidate_list_next(&iterator) && (NSInteger)list.count < limit) {
            if (iterator.candidate.text != NULL) {
                NSString *text = [NSString stringWithUTF8String:iterator.candidate.text];
                if (text) { [list addObject:text]; }
            }
        }
        api->candidate_list_end(&iterator);
    }

    if (movedToEnd) { api->set_caret_pos(self.sessionId, savedCaret); }
    return list;
}

- (BOOL)selectCandidateGlobal:(NSInteger)index {
    RimeApi *api = rime_get_api();
    if (!api || !self.sessionId || index < 0) { return NO; }
    if (api->get_input && api->get_caret_pos && api->set_caret_pos) {
        const char *rawInput = api->get_input(self.sessionId);
        if (rawInput != NULL) {
            size_t totalLen = strlen(rawInput);
            if (api->get_caret_pos(self.sessionId) < totalLen) {
                api->set_caret_pos(self.sessionId, totalLen);
            }
        }
    }
    return api->select_candidate(self.sessionId, (size_t)index) ? YES : NO;
}

- (RimeSnapshot *)fetchSnapshot:(NSInteger)limit {
    RimeSnapshot *snap = [[RimeSnapshot alloc] init];
    snap.preeditText = @"";
    snap.rawInput = @"";
    snap.candidates = @[];

    RimeApi *api = rime_get_api();
    if (!api || !self.sessionId) { return snap; }

    RIME_STRUCT(RimeCommit, commit);
    if (api->get_commit(self.sessionId, &commit)) {
        if (commit.text != NULL) {
            snap.commitText = [NSString stringWithUTF8String:commit.text];
        }
        api->free_commit(&commit);
    }

    RIME_STRUCT(RimeContext, context);
    if (api->get_context(self.sessionId, &context)) {
        if (context.composition.preedit != NULL) {
            snap.preeditText = [NSString stringWithUTF8String:context.composition.preedit] ?: @"";
            if (context.composition.cursor_pos > 0) {
                int byteLen = context.composition.cursor_pos;
                if (context.composition.length > 0 && byteLen > context.composition.length) {
                    byteLen = context.composition.length;
                }
                NSString *prefix = [[NSString alloc] initWithBytes:context.composition.preedit
                                                            length:byteLen
                                                          encoding:NSUTF8StringEncoding];
                snap.caretPosition = prefix ? prefix.length : byteLen;
            }
        }
        api->free_context(&context);
    }

    BOOL movedToEnd = NO;
    size_t savedCaret = 0;
    if (api->get_input) {
        const char *rawInput = api->get_input(self.sessionId);
        if (rawInput != NULL) {
            snap.rawInput = [NSString stringWithUTF8String:rawInput] ?: @"";
            if (snap.preeditText.length > 0 && api->get_caret_pos && api->set_caret_pos) {
                size_t totalLen = strlen(rawInput);
                savedCaret = api->get_caret_pos(self.sessionId);
                if (savedCaret < totalLen) {
                    api->set_caret_pos(self.sessionId, totalLen);
                    movedToEnd = YES;
                }
            }
        }
    }

    if (snap.preeditText.length > 0 && limit > 0) {
        NSMutableArray<NSString *> *list = [NSMutableArray arrayWithCapacity:(NSUInteger)limit];
        RimeCandidateListIterator iterator = {0};
        if (api->candidate_list_begin(self.sessionId, &iterator)) {
            while (api->candidate_list_next(&iterator) && (NSInteger)list.count < limit) {
                if (iterator.candidate.text != NULL) {
                    NSString *text = [NSString stringWithUTF8String:iterator.candidate.text];
                    if (text) { [list addObject:text]; }
                }
            }
            api->candidate_list_end(&iterator);
        }
        snap.candidates = list;
    }

    if (movedToEnd) { api->set_caret_pos(self.sessionId, savedCaret); }
    return snap;
}
@end

@implementation RimeSnapshot
@end
