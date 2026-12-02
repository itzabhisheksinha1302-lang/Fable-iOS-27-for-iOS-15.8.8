#import <UIKit/UIKit.h>
NS_ASSUME_NONNULL_BEGIN
@interface FABLEGlassSurface : UIView
@property (nonatomic) CGFloat cornerRadius;
@property (nonatomic, strong) UIColor *tintColor;
@property (nonatomic) CGFloat highlightOpacity;
- (void)applyMaterial;
@end
NS_ASSUME_NONNULL_END
