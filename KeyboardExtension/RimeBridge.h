#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

@interface RimeBridge : NSObject

+ (instancetype)shared;
- (void)startWithSharedDataDir:(NSString *)sharedDir userDataDir:(NSString *)userDir;
- (BOOL)selectSchema:(NSString *)schemaId;
- (BOOL)processKey:(int32_t)keycode modifiers:(int32_t)modifiers;
- (BOOL)selectCandidateAtIndex:(NSInteger)index;
- (void)clearComposition;
- (BOOL)isComposing;
- (nullable NSString *)preeditText;
- (NSInteger)caretPosition;
- (nullable NSString *)consumeCommitText;
- (NSArray<NSString *> *)candidates;
- (NSArray<NSString *> *)fetchCandidates:(NSInteger)limit;
- (BOOL)selectCandidateGlobal:(NSInteger)index;


@end

NS_ASSUME_NONNULL_END
