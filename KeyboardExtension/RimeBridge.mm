#import "RimeBridge.h"
#include <rime_api.h>
#include <CoreFoundation/CoreFoundation.h>
#include <string.h>

static CFStringRef const kMyRimeSyncWillStartNotification =
    CFSTR("com.myrimekeyboard.userdb.sync.willStart");
static CFStringRef const kMyRimeSyncDidFinishNotification =
    CFSTR("com.myrimekeyboard.userdb.sync.didFinish");

namespace {

class ScopedRimeContext {
public:
    explicit ScopedRimeContext(RimeApi *api) : api_(api) {
        RIME_STRUCT_INIT(RimeContext, ctx_);
    }
    ~ScopedRimeContext() {
        if (api_ && acquired_) { api_->free_context(&ctx_); }
    }
    ScopedRimeContext(const ScopedRimeContext &) = delete;
    ScopedRimeContext &operator=(const ScopedRimeContext &) = delete;

    bool fetch(RimeSessionId sid) {
        if (!api_ || !sid) return false;
        acquired_ = (api_->get_context(sid, &ctx_) == True);
        return acquired_;
    }
    const RimeContext &get() const { return ctx_; }

private:
    RimeApi *api_ = nullptr;
    RimeContext ctx_{};
    bool acquired_ = false;
};

class ScopedRimeCommit {
public:
    explicit ScopedRimeCommit(RimeApi *api) : api_(api) {
        RIME_STRUCT_INIT(RimeCommit, commit_);
    }
    ~ScopedRimeCommit() {
        if (api_ && acquired_) { api_->free_commit(&commit_); }
    }
    ScopedRimeCommit(const ScopedRimeCommit &) = delete;
    ScopedRimeCommit &operator=(const ScopedRimeCommit &) = delete;

    bool fetch(RimeSessionId sid) {
        if (!api_ || !sid) return false;
        acquired_ = (api_->get_commit(sid, &commit_) == True);
        return acquired_;
    }
    const RimeCommit &get() const { return commit_; }

private:
    RimeApi *api_ = nullptr;
    RimeCommit commit_{};
    bool acquired_ = false;
};

} // namespace

@interface RimeBridge ()
@property (nonatomic, assign) RimeSessionId sessionId;
@property (nonatomic, assign) BOOL started;
@property (nonatomic, assign) BOOL setupDone;
@property (nonatomic, assign) BOOL pausedForExternalSync;
@property (nonatomic, copy) NSString *savedSharedDir;
@property (nonatomic, copy) NSString *savedUserDir;
@property (nonatomic, copy) NSString *activeSchemaId;
@end

static void MyRimeDarwinCallback(CFNotificationCenterRef center,
                                 void *observer,
                                 CFNotificationName name,
                                 const void *object,
                                 CFDictionaryRef userInfo) {
    RimeBridge *bridge = (__bridge RimeBridge *)observer;
    if (!bridge || !name) { return; }
    if (CFStringCompare(name, kMyRimeSyncWillStartNotification, 0) == kCFCompareEqualTo) {
        [bridge finalizeForExternalSync];
    } else if (CFStringCompare(name, kMyRimeSyncDidFinishNotification, 0) == kCFCompareEqualTo) {
        bridge.pausedForExternalSync = NO;
    }
}

@implementation RimeBridge

+ (instancetype)shared {
    static RimeBridge *instance = nil;
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{
        instance = [[self alloc] init];
    });
    return instance;
}

- (instancetype)init {
    self = [super init];
    if (self) {
        CFNotificationCenterRef center = CFNotificationCenterGetDarwinNotifyCenter();
        CFNotificationCenterAddObserver(center,
                                        (__bridge const void *)self,
                                        MyRimeDarwinCallback,
                                        kMyRimeSyncWillStartNotification,
                                        NULL,
                                        CFNotificationSuspensionBehaviorDeliverImmediately);
        CFNotificationCenterAddObserver(center,
                                        (__bridge const void *)self,
                                        MyRimeDarwinCallback,
                                        kMyRimeSyncDidFinishNotification,
                                        NULL,
                                        CFNotificationSuspensionBehaviorDeliverImmediately);
    }
    return self;
}

- (void)dealloc {
    CFNotificationCenterRemoveEveryObserver(CFNotificationCenterGetDarwinNotifyCenter(),
                                            (__bridge const void *)self);
}

- (void)startWithSharedDataDir:(NSString *)sharedDir userDataDir:(NSString *)userDir {
    self.savedSharedDir = sharedDir;
    self.savedUserDir = userDir;
    if (self.started) { return; }
    RimeApi *api = rime_get_api();
    if (!api) { return; }

    RIME_STRUCT(RimeTraits, traits);
    traits.shared_data_dir = sharedDir.UTF8String;
    traits.user_data_dir = userDir.UTF8String;
    traits.distribution_name = "MyRimeKeyboard";
    traits.distribution_code_name = "MyRimeKeyboard";
    traits.distribution_version = "1.7";
    traits.app_name = "rime.ios.custom";

    if (!self.setupDone) {
        api->setup(&traits);
        self.setupDone = YES;
    }
    api->initialize(&traits);
    self.sessionId = api->create_session();
    self.started = YES;
    self.pausedForExternalSync = NO;
}

/// 宿主 App 执行 userdb.txt 同步前释放 LevelDB 独占文件锁，避免跨进程库损坏
- (void)finalizeForExternalSync {
    self.pausedForExternalSync = YES;
    RimeApi *api = rime_get_api();
    if (!api) { return; }
    if (self.sessionId) {
        api->clear_composition(self.sessionId);
        api->destroy_session(self.sessionId);
        self.sessionId = 0;
    }
    if (self.started) {
        api->finalize();
        self.started = NO;
    }
}

- (void)ensureStartedIfNeeded {
    if (self.started || self.pausedForExternalSync) { return; }
    if (self.savedSharedDir.length == 0 || self.savedUserDir.length == 0) { return; }
    [self startWithSharedDataDir:self.savedSharedDir userDataDir:self.savedUserDir];
    if (self.activeSchemaId.length > 0 && self.sessionId) {
        [self selectSchema:self.activeSchemaId];
    }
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
    traits.distribution_version = "1.7";
    traits.app_name = "rime.ios.custom";

    api->initialize(&traits);
    self.sessionId = api->create_session();
    self.started = YES;
    self.pausedForExternalSync = NO;

    if (!self.sessionId) { return NO; }
    if (schemaId.length == 0) { return YES; }

    BOOL ok = api->select_schema(self.sessionId, schemaId.UTF8String) ? YES : NO;
    if (ok) {
        self.activeSchemaId = schemaId;
    } else if (![schemaId isEqualToString:@"rime_frost"]) {
        api->select_schema(self.sessionId, "rime_frost");
        self.activeSchemaId = @"rime_frost";
        return NO;
    }
    return ok;
}

- (void)syncUserData {
    [self ensureStartedIfNeeded];
    RimeApi *api = rime_get_api();
    if (!api || !self.started) { return; }
    if (api->sync_user_data) {
        api->sync_user_data();
    }
}

- (BOOL)selectSchema:(NSString *)schemaId {
    [self ensureStartedIfNeeded];
    RimeApi *api = rime_get_api();
    if (!api || !self.sessionId) { return NO; }
    BOOL ok = api->select_schema(self.sessionId, schemaId.UTF8String) ? YES : NO;
    if (ok) { self.activeSchemaId = schemaId; }
    return ok;
}

- (BOOL)processKey:(int32_t)keycode modifiers:(int32_t)modifiers {
    [self ensureStartedIfNeeded];
    RimeApi *api = rime_get_api();
    if (!api || !self.sessionId) { return NO; }
    return api->process_key(self.sessionId, keycode, modifiers) ? YES : NO;
}

/// 严格钳制在 [0, totalLen] 范围内移动拼音光标，禁止从末尾右滑绕回开头
- (BOOL)moveCaretByOffset:(NSInteger)delta {
    [self ensureStartedIfNeeded];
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
    [self ensureStartedIfNeeded];
    RimeApi *api = rime_get_api();
    if (!api || !self.sessionId) { return NO; }
    return api->select_candidate_on_current_page(self.sessionId, (size_t)index) ? YES : NO;
}

- (BOOL)deleteCandidateGlobal:(NSInteger)index {
    [self ensureStartedIfNeeded];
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
    ScopedRimeContext ctx(api);
    return ctx.fetch(self.sessionId) && (ctx.get().composition.length > 0);
}

- (nullable NSString *)preeditText {
    RimeApi *api = rime_get_api();
    if (!api || !self.sessionId) { return nil; }
    ScopedRimeContext ctx(api);
    if (ctx.fetch(self.sessionId) && ctx.get().composition.preedit != NULL) {
        return [NSString stringWithUTF8String:ctx.get().composition.preedit];
    }
    return nil;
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
    ScopedRimeContext ctx(api);
    if (!ctx.fetch(self.sessionId)) { return 0; }

    const RimeComposition &comp = ctx.get().composition;
    if (comp.preedit && comp.cursor_pos > 0) {
        int byteLen = comp.cursor_pos;
        if (comp.length > 0 && byteLen > comp.length) { byteLen = comp.length; }
        NSString *prefix = [[NSString alloc] initWithBytes:comp.preedit
                                                    length:(NSUInteger)byteLen
                                                  encoding:NSUTF8StringEncoding];
        return prefix ? (NSInteger)prefix.length : byteLen;
    }
    return 0;
}

- (nullable NSString *)consumeCommitText {
    RimeApi *api = rime_get_api();
    if (!api || !self.sessionId) { return nil; }
    ScopedRimeCommit commit(api);
    if (commit.fetch(self.sessionId) && commit.get().text != NULL) {
        return [NSString stringWithUTF8String:commit.get().text];
    }
    return nil;
}

- (NSArray<NSString *> *)candidates {
    RimeApi *api = rime_get_api();
    if (!api || !self.sessionId) { return @[]; }
    NSMutableArray<NSString *> *list = [NSMutableArray array];
    ScopedRimeContext ctx(api);
    if (ctx.fetch(self.sessionId)) {
        for (int i = 0; i < ctx.get().menu.num_candidates; i++) {
            const char *text = ctx.get().menu.candidates[i].text;
            if (text != NULL) {
                NSString *s = [NSString stringWithUTF8String:text];
                if (s) { [list addObject:s]; }
            }
        }
    }
    return list;
}

/// 中段改字时临时移至整串末尾取全量候选词，取完后无损恢复原光标位置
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

    if (movedToEnd) { api->set_caret_pos(self.sessionId, savedCaret); }
    return list;
}

/// 选词或按空格前先将中段光标移至末尾，与 fetchSnapshot 全串候选索引 100% 对齐，改完中段字母直接按空格即可整句上屏
- (BOOL)selectCandidateGlobal:(NSInteger)index {
    [self ensureStartedIfNeeded];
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

    {
        ScopedRimeCommit commit(api);
        if (commit.fetch(self.sessionId) && commit.get().text != NULL) {
            snap.commitText = [NSString stringWithUTF8String:commit.get().text];
        }
    }

    {
        ScopedRimeContext ctx(api);
        if (ctx.fetch(self.sessionId)) {
            const RimeComposition &comp = ctx.get().composition;
            if (comp.preedit != NULL) {
                snap.preeditText = [NSString stringWithUTF8String:comp.preedit] ?: @"";
                if (comp.cursor_pos > 0) {
                    int byteLen = comp.cursor_pos;
                    if (comp.length > 0 && byteLen > comp.length) { byteLen = comp.length; }
                    NSString *prefix = [[NSString alloc] initWithBytes:comp.preedit
                                                                length:(NSUInteger)byteLen
                                                              encoding:NSUTF8StringEncoding];
                    snap.caretPosition = prefix ? (NSInteger)prefix.length : byteLen;
                }
            }
        }
    }

    // 保留输入框真实中段光标位置（snap.caretPosition），但临时移至全串末尾读取整串拼音候选词，取完后无损还原光标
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
