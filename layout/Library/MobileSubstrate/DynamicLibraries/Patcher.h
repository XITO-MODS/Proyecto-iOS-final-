#import <simd/simd.h>
#import <Foundation/Foundation.h>
#import <UIKit/UIKit.h>

@interface Patcher : NSObject
+ (void)start;
+ (void)setFeature:(NSInteger)tag enabled:(BOOL)enabled;
+ (BOOL)isFeatureEnabled:(NSInteger)tag;
+ (UIWindow *)keyWindow;
@end
