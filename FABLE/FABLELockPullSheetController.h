#import <UIKit/UIKit.h>
NS_ASSUME_NONNULL_BEGIN
@interface FABLELockPullSheetController : NSObject <UIGestureRecognizerDelegate>
+ (instancetype)shared;
- (void)installInWindow:(UIWindow *)window;
- (BOOL)claimsBottomGestureAtPoint:(CGPoint)point inWindow:(UIWindow *)window;
@end
NS_ASSUME_NONNULL_END
