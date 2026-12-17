#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

@interface UE2PackageBridge : NSObject

+ (NSDictionary<NSString *, id> *)inspectPackageAtPath:(NSString *)path
                                              maxNames:(NSInteger)maxNames;

@end

NS_ASSUME_NONNULL_END
