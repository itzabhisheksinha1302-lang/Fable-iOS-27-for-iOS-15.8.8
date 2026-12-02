#import "FABLEGlassSurface.h"

@interface FABLEGlassSurface ()
@property (nonatomic, strong) UIVisualEffectView *blurView;
@property (nonatomic, strong) UIView *tintView;
@property (nonatomic, strong) UIView *edgeView;
@property (nonatomic, strong) CAGradientLayer *sheenLayer;
@end

@implementation FABLEGlassSurface

- (instancetype)initWithFrame:(CGRect)frame {
    if ((self = [super initWithFrame:frame])) {
        _cornerRadius = 24.0;
        _tintColor = [UIColor colorWithWhite:1.0 alpha:0.075];
        _highlightOpacity = 0.16;
        self.backgroundColor = UIColor.clearColor;
        self.clipsToBounds = YES;
        [self applyMaterial];
    }
    return self;
}

- (void)applyMaterial {
    if (!self.blurView) {
        UIBlurEffectStyle style;
        if (@available(iOS 13.0, *)) style = UIBlurEffectStyleSystemThinMaterial;
        else style = UIBlurEffectStyleLight;
        self.blurView = [[UIVisualEffectView alloc] initWithEffect:[UIBlurEffect effectWithStyle:style]];
        self.blurView.frame = self.bounds;
        self.blurView.autoresizingMask = UIViewAutoresizingFlexibleWidth | UIViewAutoresizingFlexibleHeight;
        self.blurView.userInteractionEnabled = NO;
        [self addSubview:self.blurView];

        self.tintView = [UIView new];
        self.tintView.frame = self.bounds;
        self.tintView.autoresizingMask = UIViewAutoresizingFlexibleWidth | UIViewAutoresizingFlexibleHeight;
        self.tintView.userInteractionEnabled = NO;
        [self addSubview:self.tintView];

        self.edgeView = [UIView new];
        self.edgeView.frame = self.bounds;
        self.edgeView.autoresizingMask = UIViewAutoresizingFlexibleWidth | UIViewAutoresizingFlexibleHeight;
        self.edgeView.backgroundColor = UIColor.clearColor;
        self.edgeView.userInteractionEnabled = NO;
        self.edgeView.layer.borderWidth = 0.55;
        self.edgeView.layer.borderColor = [UIColor colorWithWhite:1.0 alpha:0.22].CGColor;
        [self addSubview:self.edgeView];

        self.sheenLayer = [CAGradientLayer layer];
        self.sheenLayer.startPoint = CGPointMake(0.5, 0.0);
        self.sheenLayer.endPoint = CGPointMake(0.5, 1.0);
        self.sheenLayer.colors = @[
            (id)[UIColor colorWithWhite:1.0 alpha:0.13].CGColor,
            (id)[UIColor colorWithWhite:1.0 alpha:0.025].CGColor,
            (id)[UIColor clearColor].CGColor
        ];
        self.sheenLayer.locations = @[@0.0, @0.22, @0.72];
        [self.layer addSublayer:self.sheenLayer];
    }

    self.layer.cornerRadius = self.cornerRadius;
    if (@available(iOS 13.0, *)) self.layer.cornerCurve = kCACornerCurveContinuous;
    self.blurView.layer.cornerRadius = self.cornerRadius;
    self.blurView.clipsToBounds = YES;
    self.tintView.layer.cornerRadius = self.cornerRadius;
    self.edgeView.layer.cornerRadius = self.cornerRadius;
    self.sheenLayer.cornerRadius = self.cornerRadius;
    self.sheenLayer.frame = self.bounds;

    CGFloat red = 1.0, green = 1.0, blue = 1.0, alpha = 0.075, white = 1.0;
    if (![self.tintColor getRed:&red green:&green blue:&blue alpha:&alpha]) {
        [self.tintColor getWhite:&white alpha:&alpha];
        red = green = blue = white;
    }
    CGFloat restrainedAlpha = MIN(0.22, MAX(0.0, alpha * self.highlightOpacity));
    self.tintView.backgroundColor = [UIColor colorWithRed:red green:green blue:blue alpha:restrainedAlpha];
}

@end
