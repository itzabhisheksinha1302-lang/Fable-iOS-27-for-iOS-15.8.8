#import <UIKit/UIKit.h>
NS_ASSUME_NONNULL_BEGIN
@interface FABLEDIslandController : NSObject
+ (instancetype)shared;
- (void)installIfNeeded;
- (void)refresh;
- (void)showMusicTitle:(NSString *)title subtitle:(NSString *)subtitle;
- (void)showStatus:(NSString *)status symbol:(NSString *)symbol duration:(NSTimeInterval)duration;
- (void)dismiss;
- (void)startCountdownForSeconds:(NSTimeInterval)seconds;
- (void)cancelCountdown;
- (void)setAssistantInteractiveView:(nullable UIView *)view;
@end
NS_ASSUME_NONNULL_END
