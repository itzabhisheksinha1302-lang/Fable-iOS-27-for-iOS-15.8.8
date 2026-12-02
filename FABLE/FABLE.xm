#import <UIKit/UIKit.h>
#import "FABLEPreferences.h"
#import "FABLEDIslandController.h"
#import "FABLEGlassSurface.h"
#import "FABLELockStudioController.h"
#import "FABLELockPullSheetController.h"
#import <objc/message.h>
#import <objc/runtime.h>

@interface FABLELockScreenGestureTarget : NSObject
- (void)openStudio:(UILongPressGestureRecognizer *)gesture;
@end
@implementation FABLELockScreenGestureTarget
- (void)openStudio:(UILongPressGestureRecognizer *)gesture {
    if (gesture.state != UIGestureRecognizerStateBegan) return;
    UIView *source = gesture.view;
    UIWindow *window = source.window;
    if (!window) return;
    [[FABLELockPullSheetController shared] installInWindow:window];
    [[FABLELockStudioController shared] presentFromWindow:window];
}
@end
static char kFABLELockGestureTargetKey;
static char kFABLECCOriginalStyleKey;
static NSInteger const kFABLECCGlassTag = 0xFAB131;

@interface FABLEGestureController : NSObject <UIGestureRecognizerDelegate>
@property(nonatomic,weak) UIWindow *window;
@property(nonatomic,strong) UIView *indicator;
- (instancetype)initWithWindow:(UIWindow *)window;
- (void)handlePan:(UIPanGestureRecognizer *)gesture;
@end

@implementation FABLEGestureController
- (instancetype)initWithWindow:(UIWindow *)window {
    if ((self=[super init])) {
        _window=window;
        _indicator=[[UIView alloc] initWithFrame:CGRectMake((window.bounds.size.width-108.0)/2.0,window.bounds.size.height-12.0,108.0,4.0)];
        _indicator.backgroundColor=[UIColor colorWithWhite:1.0 alpha:0.78];
        _indicator.layer.cornerRadius=2.0;
        _indicator.layer.shadowColor=UIColor.blackColor.CGColor;
        _indicator.layer.shadowOpacity=0.22;
        _indicator.layer.shadowRadius=3.0;
        _indicator.userInteractionEnabled=NO;
        _indicator.autoresizingMask=UIViewAutoresizingFlexibleTopMargin|UIViewAutoresizingFlexibleLeftMargin|UIViewAutoresizingFlexibleRightMargin;
        [window addSubview:_indicator];
        UIPanGestureRecognizer *pan=[[UIPanGestureRecognizer alloc] initWithTarget:self action:@selector(handlePan:)];
        pan.cancelsTouchesInView=NO;
        pan.delaysTouchesBegan=NO;
        pan.delegate=self;
        [window addGestureRecognizer:pan];
    }
    return self;
}
- (BOOL)gestureRecognizer:(UIGestureRecognizer *)gestureRecognizer shouldReceiveTouch:(UITouch *)touch {
    CGPoint point=[touch locationInView:self.window];
    if ([[FABLELockPullSheetController shared] claimsBottomGestureAtPoint:point inWindow:self.window]) return NO;
    return point.y >= self.window.bounds.size.height-44.0;
}
- (void)handlePan:(UIPanGestureRecognizer *)gesture {
    NSUserDefaults *prefs=[[NSUserDefaults alloc] initWithSuiteName:@"com.fable.ios27"];
    BOOL enabled=(![prefs objectForKey:@"Enabled"] || [prefs boolForKey:@"Enabled"]);
    BOOL gestures=(![prefs objectForKey:@"GestureNavigationEnabled"] || [prefs boolForKey:@"GestureNavigationEnabled"]);
    self.indicator.hidden=!(enabled && gestures);
    if (!enabled || !gestures || gesture.state!=UIGestureRecognizerStateEnded) return;
    CGPoint velocity=[gesture velocityInView:self.window];
    CGPoint translation=[gesture translationInView:self.window];
    Class switcherClass=objc_getClass("SBMainSwitcherViewController");
    SEL sharedSelector=NSSelectorFromString(@"sharedInstance");
    id switcher=nil;
    if (switcherClass && [switcherClass respondsToSelector:sharedSelector])
        switcher=((id(*)(id,SEL))objc_msgSend)(switcherClass,sharedSelector);
    if (translation.y < -72.0 || velocity.y < -650.0) {
        SEL activate=NSSelectorFromString(@"activateSwitcher");
        if (switcher && [switcher respondsToSelector:activate])
            ((void(*)(id,SEL))objc_msgSend)(switcher,activate);
    } else if (translation.y > 65.0 || velocity.y > 650.0) {
        SEL dismiss=NSSelectorFromString(@"dismissSwitcher");
        if (switcher && [switcher respondsToSelector:dismiss])
            ((void(*)(id,SEL))objc_msgSend)(switcher,dismiss);
    }
}
@end

static char kFABLEGestureControllerKey;
static void FABLEInstallGestureNavigation(UIWindow *window) {
    if (!window || window.windowLevel > UIWindowLevelNormal || objc_getAssociatedObject(window,&kFABLEGestureControllerKey)) return;
    FABLEGestureController *controller=[[FABLEGestureController alloc] initWithWindow:window];
    objc_setAssociatedObject(window,&kFABLEGestureControllerKey,controller,OBJC_ASSOCIATION_RETAIN_NONATOMIC);
}

@interface CCUIContentModuleContentContainerView : UIView
@end

static UIView *FABLEFindIconImageView(UIView *view) {
    for (UIView *child in view.subviews) {
        if ([child isKindOfClass:UIImageView.class] && child.bounds.size.width >= 24 && child.bounds.size.height >= 24) return child;
        UIView *nested = FABLEFindIconImageView(child);
        if (nested) return nested;
    }
    return nil;
}

static void FABLERefreshIconTree(UIView *root) {
    NSString *className = NSStringFromClass(root.class);
    if ([className isEqualToString:@"SBIconView"] || [className isEqualToString:@"SBWallpaperEffectView"] || [className isEqualToString:@"SBFLockScreenDateView"]) [root setNeedsLayout];
    for (UIView *child in root.subviews) FABLERefreshIconTree(child);
}

static void FABLEApplyIconPreferences(UIView *iconView) {
    NSUserDefaults *prefs = [[NSUserDefaults alloc] initWithSuiteName:@"com.fable.ios27"];
    BOOL enabled = ![prefs objectForKey:@"Enabled"] || [prefs boolForKey:@"Enabled"];
    NSInteger style = [prefs objectForKey:@"HomeIconStyle"] ? [prefs integerForKey:@"HomeIconStyle"] : 2;
    BOOL glassEnabled = ![prefs objectForKey:@"LiquidGlassEnabled"] || [prefs boolForKey:@"LiquidGlassEnabled"];
    BOOL large = [prefs boolForKey:@"HomeLargeIcons"];
    if (!enabled) { UIView *oldImage = FABLEFindIconImageView(iconView); [[oldImage viewWithTag:0xFAB127] removeFromSuperview]; oldImage.transform = CGAffineTransformIdentity; oldImage.layer.cornerRadius = 0; oldImage.clipsToBounds = NO; oldImage.tintColor = nil; return; }
    if (!glassEnabled && style == 2) style = 0;
    UIView *imageView = nil;
    SEL imageSelector = NSSelectorFromString(@"iconImageView");
    if ([iconView respondsToSelector:imageSelector]) imageView = ((id (*)(id, SEL))objc_msgSend)(iconView, imageSelector);
    if (![imageView isKindOfClass:UIView.class]) imageView = FABLEFindIconImageView(iconView);
    if (!imageView) return;

    imageView.transform = CGAffineTransformMakeScale(large ? 1.04 : 1.0, large ? 1.04 : 1.0);
    UIView *overlay = [imageView viewWithTag:0xFAB127];
    if (style == 1 || style == 2 || style == 3) {
        if (!overlay) {
            overlay = [[UIView alloc] initWithFrame:imageView.bounds];
            overlay.tag = 0xFAB127;
            overlay.userInteractionEnabled = NO;
            overlay.autoresizingMask = UIViewAutoresizingFlexibleWidth | UIViewAutoresizingFlexibleHeight;
            [imageView addSubview:overlay];
        }
        overlay.hidden = NO;
        overlay.layer.cornerRadius = 14.0;
        overlay.layer.borderWidth = style == 2 ? 0.45 : 0.35;
        overlay.layer.borderColor = [UIColor colorWithWhite:1 alpha:(style == 2 ? 0.24 : 0.18)].CGColor;
        if (style == 1) overlay.backgroundColor = [UIColor colorWithRed:0.20 green:0.43 blue:0.78 alpha:0.18];
        else if (style == 2) overlay.backgroundColor = [UIColor colorWithWhite:1 alpha:0.065];
        else overlay.backgroundColor = [UIColor colorWithWhite:0.02 alpha:0.34];
        imageView.layer.cornerRadius = 14.0;
        imageView.clipsToBounds = YES;
    } else {
        [overlay removeFromSuperview];
        imageView.layer.borderWidth = 0;
        imageView.clipsToBounds = NO;
    }
    imageView.tintColor = nil;
}


static char kFABLEOriginalClockStyleKey;

static void FABLERestoreClockLabels(UIView *view) {
    for (UIView *child in view.subviews) {
        if ([child isKindOfClass:UILabel.class]) {
            UILabel *label=(UILabel *)child;
            NSDictionary *original=objc_getAssociatedObject(label,&kFABLEOriginalClockStyleKey);
            if (original) {
                label.font=original[@"font"];
                label.textColor=original[@"color"];
                label.transform=[original[@"transform"] CGAffineTransformValue];
                label.layer.shadowColor=[original[@"shadowColor"] CGColor];
                label.layer.shadowOpacity=[original[@"shadowOpacity"] floatValue];
                label.layer.shadowRadius=[original[@"shadowRadius"] floatValue];
                label.layer.shadowOffset=[original[@"shadowOffset"] CGSizeValue];
                objc_setAssociatedObject(label,&kFABLEOriginalClockStyleKey,nil,OBJC_ASSOCIATION_RETAIN_NONATOMIC);
            }
        }
        FABLERestoreClockLabels(child);
    }
}

static void FABLEStyleClockLabels(UIView *view, CGFloat size, CGFloat width, CGFloat height, CGFloat hue, NSInteger style) {
    for (UIView *child in view.subviews) {
        if ([child isKindOfClass:UILabel.class]) {
            UILabel *label = (UILabel *)child;
            if ([label.text containsString:@":"]) {
                if (!objc_getAssociatedObject(label,&kFABLEOriginalClockStyleKey)) {
                    NSDictionary *original=@{
                        @"font":label.font,
                        @"color":label.textColor,
                        @"transform":[NSValue valueWithCGAffineTransform:label.transform],
                        @"shadowColor":label.layer.shadowColor?[UIColor colorWithCGColor:label.layer.shadowColor]:UIColor.clearColor,
                        @"shadowOpacity":@(label.layer.shadowOpacity),
                        @"shadowRadius":@(label.layer.shadowRadius),
                        @"shadowOffset":[NSValue valueWithCGSize:label.layer.shadowOffset]
                    };
                    objc_setAssociatedObject(label,&kFABLEOriginalClockStyleKey,original,OBJC_ASSOCIATION_RETAIN_NONATOMIC);
                }
                label.font = [UIFont systemFontOfSize:MIN(100.0, MAX(42.0, size)) weight:(style == 2 ? UIFontWeightSemibold : UIFontWeightLight)];
                label.textColor = [UIColor colorWithHue:hue saturation:0.25 brightness:1 alpha:1];
                label.layer.shadowColor = UIColor.blackColor.CGColor;
                label.layer.shadowOpacity = style == 1 ? 0.42 : 0.0;
                label.layer.shadowRadius = style == 1 ? 12.0 : 0.0;
                label.layer.shadowOffset = CGSizeMake(0, 2);
                label.transform = CGAffineTransformMake(width, 0, 0, height, 0, 0);
            }
        }
        FABLEStyleClockLabels(child, size, width, height, hue, style);
    }
}

%group FABLESpringBoard
%hook SBFLockScreenDateView
- (void)layoutSubviews {
    %orig;
    UIWindow *lockWindow=((UIView *)self).window;
    if (lockWindow) [[FABLELockPullSheetController shared] installInWindow:lockWindow];
    UIView *lockDateView = (UIView *)self;
    if (!objc_getAssociatedObject(lockDateView, &kFABLELockGestureTargetKey)) {
        FABLELockScreenGestureTarget *target = [FABLELockScreenGestureTarget new];
        UILongPressGestureRecognizer *longPress = [[UILongPressGestureRecognizer alloc] initWithTarget:target action:@selector(openStudio:)];
        longPress.minimumPressDuration = 0.65;
        longPress.cancelsTouchesInView = NO;
        [lockDateView addGestureRecognizer:longPress];
        objc_setAssociatedObject(lockDateView, &kFABLELockGestureTargetKey, target, OBJC_ASSOCIATION_RETAIN_NONATOMIC);
    }
    NSUserDefaults *prefs = [[NSUserDefaults alloc] initWithSuiteName:@"com.fable.ios27"];
    BOOL enabled = ![prefs objectForKey:@"Enabled"] || [prefs boolForKey:@"Enabled"];
    if (!enabled) { FABLERestoreClockLabels((UIView *)self); return; }
    CGFloat size = [prefs objectForKey:@"LockClockSize"] ? [prefs floatForKey:@"LockClockSize"] : 76.0;
    CGFloat width = [prefs objectForKey:@"LockClockWidth"] ? [prefs floatForKey:@"LockClockWidth"] : 1.0;
    CGFloat height = [prefs objectForKey:@"LockClockHeight"] ? [prefs floatForKey:@"LockClockHeight"] : 1.0;
    CGFloat hue = [prefs objectForKey:@"LockClockHue"] ? [prefs floatForKey:@"LockClockHue"] : 0.58;
    NSInteger style = [prefs objectForKey:@"LockClockStyle"] ? [prefs integerForKey:@"LockClockStyle"] : 0;
    FABLEStyleClockLabels((UIView *)self, size, width, height, hue, style);
}
%end

%hook SBIconView
- (void)layoutSubviews {
    %orig;
    FABLEApplyIconPreferences((UIView *)self);
}
%end

%hook SBIconLabelView
- (void)layoutSubviews {
    %orig;
    NSUserDefaults *prefs = [[NSUserDefaults alloc] initWithSuiteName:@"com.fable.ios27"];
    BOOL enabled = ![prefs objectForKey:@"Enabled"] || [prefs boolForKey:@"Enabled"];
    ((UIView *)self).alpha = (enabled && [prefs boolForKey:@"HomeHideLabels"]) ? 0.0 : 1.0;
}
%end

%hook SBWallpaperEffectView
- (void)layoutSubviews {
    %orig;
    UIView *wallpaperView = (UIView *)self;
    NSUserDefaults *prefs = [[NSUserDefaults alloc] initWithSuiteName:@"com.fable.ios27"];
    BOOL enabled = ![prefs objectForKey:@"Enabled"] || [prefs boolForKey:@"Enabled"];
    CGFloat dim = 0.0;
    if (enabled) {
        if ([prefs boolForKey:@"HomeDimWallpaper"]) dim = [prefs floatForKey:@"HomeDimAmount"];
        else dim = [prefs floatForKey:@"WallpaperDim"];
    }
    dim = MIN(0.70, MAX(0.0, dim));
    UIView *overlay = [wallpaperView viewWithTag:0xFAB129];
    if (dim > 0.01) {
        if (!overlay) {
            overlay = [[UIView alloc] initWithFrame:wallpaperView.bounds];
            overlay.tag = 0xFAB129;
            overlay.backgroundColor = UIColor.blackColor;
            overlay.userInteractionEnabled = NO;
            overlay.autoresizingMask = UIViewAutoresizingFlexibleWidth | UIViewAutoresizingFlexibleHeight;
            [wallpaperView addSubview:overlay];
        }
        overlay.alpha = dim;
    } else if (overlay) {
        [overlay removeFromSuperview];
    }
}
%end

%hook CCUIContentModuleContentContainerView
- (void)layoutSubviews {
    %orig;
    NSUserDefaults *prefs = [[NSUserDefaults alloc] initWithSuiteName:@"com.fable.ios27"];
    BOOL enabled = ![prefs objectForKey:@"Enabled"] || [prefs boolForKey:@"Enabled"];
    BOOL glass = ![prefs objectForKey:@"LiquidGlassEnabled"] || [prefs boolForKey:@"LiquidGlassEnabled"];
    if ([prefs objectForKey:@"ControlCentreGlassEnabled"]) glass = [prefs boolForKey:@"ControlCentreGlassEnabled"];
    UIView *container = (UIView *)self;
    UIView *material = [container viewWithTag:kFABLECCGlassTag];

    if (!enabled || !glass) {
        NSDictionary *original = objc_getAssociatedObject(container, &kFABLECCOriginalStyleKey);
        if (original) {
            container.backgroundColor = original[@"background"] == NSNull.null ? nil : original[@"background"];
            container.layer.cornerRadius = [original[@"radius"] doubleValue];
            container.layer.borderWidth = [original[@"borderWidth"] doubleValue];
            id border = original[@"borderColor"];
            container.layer.borderColor = border == NSNull.null ? nil : [border CGColor];
            container.clipsToBounds = [original[@"clips"] boolValue];
            objc_setAssociatedObject(container, &kFABLECCOriginalStyleKey, nil, OBJC_ASSOCIATION_RETAIN_NONATOMIC);
        }
        [material removeFromSuperview];
        return;
    }

    if (!objc_getAssociatedObject(container, &kFABLECCOriginalStyleKey)) {
        NSDictionary *original = @{
            @"background": container.backgroundColor ?: (id)NSNull.null,
            @"radius": @(container.layer.cornerRadius),
            @"borderWidth": @(container.layer.borderWidth),
            @"borderColor": container.layer.borderColor ? [UIColor colorWithCGColor:container.layer.borderColor] : (id)NSNull.null,
            @"clips": @(container.clipsToBounds)
        };
        objc_setAssociatedObject(container, &kFABLECCOriginalStyleKey, original, OBJC_ASSOCIATION_RETAIN_NONATOMIC);
    }

    if (!material) {
        UIVisualEffectView *blur = [[UIVisualEffectView alloc] initWithEffect:[UIBlurEffect effectWithStyle:UIBlurEffectStyleSystemThinMaterial]];
        blur.tag = kFABLECCGlassTag;
        blur.userInteractionEnabled = NO;
        blur.frame = container.bounds;
        blur.autoresizingMask = UIViewAutoresizingFlexibleWidth | UIViewAutoresizingFlexibleHeight;
        blur.layer.cornerRadius = 22.0;
        blur.clipsToBounds = YES;
        blur.contentView.backgroundColor = [UIColor colorWithWhite:1 alpha:0.10];
        [container insertSubview:blur atIndex:0];
        material = blur;
    }
    material.frame = container.bounds;
    container.backgroundColor = UIColor.clearColor;
    container.layer.cornerRadius = 22.0;
    container.layer.borderWidth = 0.65;
    container.layer.borderColor = [UIColor colorWithWhite:1 alpha:0.25].CGColor;
    container.clipsToBounds = YES;
}
%end

%hook SBDockView
- (void)layoutSubviews {
    %orig;
    NSUserDefaults *prefs = [[NSUserDefaults alloc] initWithSuiteName:@"com.fable.ios27"];
    NSInteger tag = 0xFAB128;
    UIView *dockView = (UIView *)self;
    FABLEGlassSurface *surface = (FABLEGlassSurface *)[dockView viewWithTag:tag];
    BOOL enabled = ![prefs objectForKey:@"Enabled"] || [prefs boolForKey:@"Enabled"];
    if (enabled && [prefs boolForKey:@"LiquidGlassEnabled"] && ([prefs objectForKey:@"HomeGlassDock"] ? [prefs boolForKey:@"HomeGlassDock"] : YES)) {
        if (!surface) {
            surface = [[FABLEGlassSurface alloc] initWithFrame:dockView.bounds];
            surface.tag = tag;
            surface.cornerRadius = 22.0;
            surface.tintColor = [UIColor colorWithWhite:1 alpha:0.16];
            surface.highlightOpacity = 0.30;
            surface.userInteractionEnabled = NO;
            surface.autoresizingMask = UIViewAutoresizingFlexibleWidth | UIViewAutoresizingFlexibleHeight;
            [dockView insertSubview:surface atIndex:0];
        }
        [surface applyMaterial];
    } else if (surface) {
        [surface removeFromSuperview];
    }
}
%end

%hook SpringBoard
- (void)applicationDidFinishLaunching:(id)application {
    %orig;
    [[NSNotificationCenter defaultCenter] addObserverForName:@"com.fable.ios27.preferencesChanged" object:nil queue:NSOperationQueue.mainQueue usingBlock:^(NSNotification *note) {
        for (UIScene *scene in UIApplication.sharedApplication.connectedScenes) {
            if (![scene isKindOfClass:UIWindowScene.class]) continue;
            for (UIWindow *window in ((UIWindowScene *)scene).windows) {
                FABLERefreshIconTree(window);
                FABLEInstallGestureNavigation(window);
            }
        }
    }];
    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(1.0 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
        [[FABLEDIslandController shared] installIfNeeded];
        for (UIScene *scene in UIApplication.sharedApplication.connectedScenes) {
            if (![scene isKindOfClass:UIWindowScene.class]) continue;
            for (UIWindow *window in ((UIWindowScene *)scene).windows) FABLEInstallGestureNavigation(window);
        }
    });
}
%end
%end

%ctor {
    @autoreleasepool {
        if ([NSBundle.mainBundle.bundleIdentifier isEqualToString:@"com.apple.springboard"]) {
            %init(FABLESpringBoard);
        }
    }
}
