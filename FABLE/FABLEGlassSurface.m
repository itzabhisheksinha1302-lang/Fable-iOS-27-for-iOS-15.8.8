#import "FABLEGlassSurface.h"
@interface FABLEGlassSurface ()
@property (nonatomic, strong) UIVisualEffectView *blurView;
@property (nonatomic, strong) UIView *highlightView;
@end
@implementation FABLEGlassSurface
- (instancetype)initWithFrame:(CGRect)frame {
    if ((self = [super initWithFrame:frame])) {
        _cornerRadius = 24.0;
        _tintColor = [UIColor colorWithWhite:1 alpha:0.16];
        _highlightOpacity = 0.42;
        self.backgroundColor = UIColor.clearColor;
        self.clipsToBounds = YES;
        [self applyMaterial];
    }
    return self;
}
- (void)applyMaterial {
    if (!self.blurView) {
        UIBlurEffect *effect;
        if (@available(iOS 13.0, *)) effect = [UIBlurEffect effectWithStyle:UIBlurEffectStyleSystemMaterial];
        else effect = [UIBlurEffect effectWithStyle:UIBlurEffectStyleLight];
        self.blurView = [[UIVisualEffectView alloc] initWithEffect:effect];
        self.blurView.frame = self.bounds;
        self.blurView.autoresizingMask = UIViewAutoresizingFlexibleWidth | UIViewAutoresizingFlexibleHeight;
        [self addSubview:self.blurView];
        self.highlightView = [UIView new];
        self.highlightView.userInteractionEnabled = NO;
        self.highlightView.layer.borderWidth = 0.7;
        self.highlightView.layer.borderColor = [UIColor colorWithWhite:1 alpha:0.34].CGColor;
        self.highlightView.frame = self.bounds;
        self.highlightView.autoresizingMask = UIViewAutoresizingFlexibleWidth | UIViewAutoresizingFlexibleHeight;
        [self addSubview:self.highlightView];
    }
    self.layer.cornerRadius = self.cornerRadius;
    self.blurView.layer.cornerRadius = self.cornerRadius;
    self.highlightView.layer.cornerRadius = self.cornerRadius;
    CGFloat red=1, green=1, blue=1, alpha=1, white=1;
    if (![self.tintColor getRed:&red green:&green blue:&blue alpha:&alpha]) {
        [self.tintColor getWhite:&white alpha:&alpha]; red=green=blue=white;
    }
    self.highlightView.backgroundColor = [UIColor colorWithRed:red green:green blue:blue alpha:alpha*self.highlightOpacity];
}
@end
