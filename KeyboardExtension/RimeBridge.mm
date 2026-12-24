#import "RimeBridge.h"
#include <rime_api.h>

@interface RimeBridge ()
@property (nonatomic, assign) RimeSessionId sessionId;
@property (nonatomic, assign) BOOL started;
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

    RIME_STRUCT(RimeTraits, traits);
    traits.shared_data_dir = sharedDir.UTF8String;
    traits.user_data_dir = userDir.UTF8String;
    traits.distribution_name = "MyRimeKeyboard";
    traits.distribution_code_name = "MyRimeKeyboard";
    traits.distribution_version = "1.0";
    traits.app_name = "rime.ios.custom";

    api->setup(&traits);
    api->initialize(&traits);
    self.sessionId = api->create_session();
    self.started = YES;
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

- (BOOL)selectCandidateAtIndex:(NSInteger)index {
    RimeApi *api = rime_get_api();
    if (!api || !self.sessionId) { return NO; }
    return api->select_candidate_on_current_page(self.sessionId, (size_t)index) ? YES : NO;
}

- (void)clearComposition {
    RimeApi *api = rime_get_api();
    if (!api || !self.sessionId) { return; }
    api->clear_composition(self.sessionId);
}

- (BOOL)isComposing {
    RimeApi *api = rime_get_api();
    if (!api || !self.sessionId) { return NO; }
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

@end
