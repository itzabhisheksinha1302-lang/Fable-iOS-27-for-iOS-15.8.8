#import <UIKit/UIKit.h>
#import <objc/runtime.h>

static char kFABLEOriginalTabBarAppearanceKey;
static char kFABLEOriginalAlertAppearanceKey;

static void FABLERestoreTabBarAppearance(UITabBar *tabBar) {
    NSDictionary *original=objc_getAssociatedObject(tabBar,&kFABLEOriginalTabBarAppearanceKey);
    if (!original) return;
    if (@available(iOS 13.0, *)) {
        tabBar.standardAppearance=original[@"standardAppearance"];
        if (@available(iOS 15.0, *)) tabBar.scrollEdgeAppearance=original[@"scrollEdgeAppearance"]==NSNull.null?nil:original[@"scrollEdgeAppearance"];
    }
    tabBar.tintColor=original[@"tintColor"]==NSNull.null?nil:original[@"tintColor"];
    tabBar.unselectedItemTintColor=original[@"unselectedTintColor"]==NSNull.null?nil:original[@"unselectedTintColor"];
    tabBar.layer.cornerRadius=[original[@"cornerRadius"] doubleValue];
    tabBar.layer.masksToBounds=[original[@"masksToBounds"] boolValue];
    tabBar.layer.borderWidth=[original[@"borderWidth"] doubleValue];
    id border=original[@"borderColor"];
    tabBar.layer.borderColor=border==NSNull.null?nil:[border CGColor];
    objc_setAssociatedObject(tabBar,&kFABLEOriginalTabBarAppearanceKey,nil,OBJC_ASSOCIATION_RETAIN_NONATOMIC);
}

static NSInteger const kFABLEKeyboardKeyGlassTag = 0xFAB132;

static void FABLEStyleKeyboardTree(UIView *view, BOOL enabled) {
    NSString *className=NSStringFromClass(view.class);
    if ([className containsString:@"UIKBKeyView"]) {
        UIView *glass=[view viewWithTag:kFABLEKeyboardKeyGlassTag];
        if (enabled) {
            if (!glass) {
                glass=[[UIView alloc] initWithFrame:view.bounds];
                glass.tag=kFABLEKeyboardKeyGlassTag;
                glass.userInteractionEnabled=NO;
                glass.autoresizingMask=UIViewAutoresizingFlexibleWidth|UIViewAutoresizingFlexibleHeight;
                glass.backgroundColor=[UIColor colorWithWhite:1 alpha:0.075];
                glass.layer.borderWidth=0.5;
                glass.layer.borderColor=[UIColor colorWithWhite:1 alpha:0.20].CGColor;
                glass.layer.cornerRadius=MAX(6.0,MIN(view.bounds.size.width,view.bounds.size.height)*0.17);
                [view insertSubview:glass atIndex:0];
            } else {
                glass.frame=view.bounds;
                glass.layer.cornerRadius=MAX(6.0,MIN(view.bounds.size.width,view.bounds.size.height)*0.17);
            }
        } else {
            [glass removeFromSuperview];
        }
    }
    for (UIView *child in view.subviews) FABLEStyleKeyboardTree(child,enabled);
}

static void FABLEApplyKeyboardGlass(UIWindow *window) {
    NSString *windowClass=NSStringFromClass(window.class);
    if (![windowClass containsString:@"TextEffects"] && ![windowClass containsString:@"Keyboard"]) return;
    NSUserDefaults *prefs=[[NSUserDefaults alloc] initWithSuiteName:@"com.fable.ios27"];
    BOOL enabled=(![prefs objectForKey:@"Enabled"] || [prefs boolForKey:@"Enabled"]) &&
                 (! [prefs objectForKey:@"LiquidGlassEnabled"] || [prefs boolForKey:@"LiquidGlassEnabled"]) &&
                 (![prefs objectForKey:@"KeyboardGlassEnabled"] || [prefs boolForKey:@"KeyboardGlassEnabled"]);
    FABLEStyleKeyboardTree(window,enabled);
}

%group FABLENativeAppUI
%hook UIWindow
- (void)layoutSubviews {
    %orig;
    FABLEApplyKeyboardGlass(self);
}
%end

%hook UITabBar
- (void)layoutSubviews {
    %orig;
    NSUserDefaults *prefs = [[NSUserDefaults alloc] initWithSuiteName:@"com.fable.ios27"];
    BOOL enabled=(![prefs objectForKey:@"Enabled"] || [prefs boolForKey:@"Enabled"]);
    BOOL glassEnabled=(![prefs objectForKey:@"LiquidGlassEnabled"] || [prefs boolForKey:@"LiquidGlassEnabled"]);
    BOOL appTabBarEnabled=(![prefs objectForKey:@"AppTabBarGlassEnabled"] || [prefs boolForKey:@"AppTabBarGlassEnabled"]);
    if (!enabled || !glassEnabled || !appTabBarEnabled) { FABLERestoreTabBarAppearance(self); return; }
    if (!objc_getAssociatedObject(self,&kFABLEOriginalTabBarAppearanceKey)) {
        id scrollAppearance=NSNull.null;
        if (@available(iOS 15.0, *)) scrollAppearance=self.scrollEdgeAppearance ?: (id)NSNull.null;
        NSDictionary *original=@{
            @"standardAppearance":[self.standardAppearance copy],
            @"scrollEdgeAppearance":scrollAppearance,
            @"tintColor":self.tintColor ?: (id)NSNull.null,
            @"unselectedTintColor":self.unselectedItemTintColor ?: (id)NSNull.null,
            @"cornerRadius":@(self.layer.cornerRadius),
            @"masksToBounds":@(self.layer.masksToBounds),
            @"borderWidth":@(self.layer.borderWidth),
            @"borderColor":self.layer.borderColor?[UIColor colorWithCGColor:self.layer.borderColor]:(id)NSNull.null
        };
        objc_setAssociatedObject(self,&kFABLEOriginalTabBarAppearanceKey,original,OBJC_ASSOCIATION_RETAIN_NONATOMIC);
    }
    if (@available(iOS 13.0, *)) {
        UITabBarAppearance *appearance = [self.standardAppearance copy];
        [appearance configureWithDefaultBackground];
        appearance.backgroundEffect = [UIBlurEffect effectWithStyle:UIBlurEffectStyleSystemThinMaterial];
        appearance.backgroundColor = [UIColor colorWithWhite:1 alpha:0.045];
        appearance.shadowColor = [UIColor colorWithWhite:1 alpha:0.08];
        self.standardAppearance = appearance;
        if (@available(iOS 15.0, *)) self.scrollEdgeAppearance = appearance;
    }
    self.tintColor = [UIColor colorWithRed:0.20 green:0.48 blue:0.98 alpha:1];
    self.unselectedItemTintColor = [UIColor secondaryLabelColor];
    self.layer.cornerRadius = 19.0;
    self.layer.masksToBounds = NO;
    self.layer.borderWidth = 0.5;
    self.layer.borderColor = [UIColor colorWithWhite:1 alpha:0.18].CGColor;
}
%end

%hook UITabBarButton
- (void)touchesEnded:(NSSet<UITouch *> *)touches withEvent:(UIEvent *)event {
    %orig;
    NSUserDefaults *prefs = [[NSUserDefaults alloc] initWithSuiteName:@"com.fable.ios27"];
    BOOL enabled=(![prefs objectForKey:@"Enabled"] || [prefs boolForKey:@"Enabled"]);
    BOOL glassEnabled=(![prefs objectForKey:@"LiquidGlassEnabled"] || [prefs boolForKey:@"LiquidGlassEnabled"]);
    BOOL appTabBarEnabled=(![prefs objectForKey:@"AppTabBarGlassEnabled"] || [prefs boolForKey:@"AppTabBarGlassEnabled"]);
    if (!enabled || !glassEnabled || !appTabBarEnabled) return;

    UIView *button=(UIView *)self;
    [UIView animateWithDuration:0.12 delay:0 options:UIViewAnimationOptionBeginFromCurrentState|UIViewAnimationOptionAllowUserInteraction animations:^{
        button.transform=CGAffineTransformMakeScale(0.93,0.93);
    } completion:^(BOOL finished) {
        [UIView animateWithDuration:0.38 delay:0 usingSpringWithDamping:0.48 initialSpringVelocity:0.65 options:UIViewAnimationOptionBeginFromCurrentState|UIViewAnimationOptionAllowUserInteraction animations:^{
            button.transform=CGAffineTransformIdentity;
        } completion:nil];
    }];

    NSInteger lensTag=0xFAB130;
    UIView *lens=[button viewWithTag:lensTag];
    [lens removeFromSuperview];
    CGFloat lensWidth=MIN(46.0,MAX(34.0,button.bounds.size.width-4.0));
    CGFloat lensHeight=MIN(30.0,MAX(24.0,button.bounds.size.height-4.0));
    lens=[[UIView alloc] initWithFrame:CGRectMake((button.bounds.size.width-lensWidth)/2.0,(button.bounds.size.height-lensHeight)/2.0,lensWidth,lensHeight)];
    lens.tag=lensTag;
    lens.userInteractionEnabled=NO;
    lens.backgroundColor=[UIColor colorWithWhite:1 alpha:0.10];
    lens.layer.cornerRadius=lensHeight/2.0;
    lens.layer.borderWidth=0.45;
    lens.layer.borderColor=[UIColor colorWithWhite:1 alpha:0.20].CGColor;
    [button addSubview:lens];
    lens.alpha=0.75;
    lens.transform=CGAffineTransformMakeScale(0.94,0.94);
    [UIView animateWithDuration:0.34 delay:0 options:UIViewAnimationOptionCurveEaseOut animations:^{
        lens.alpha=0.0;
        lens.transform=CGAffineTransformMakeScale(1.10,1.10);
    } completion:^(BOOL finished) {
        [lens removeFromSuperview];
    }];
}
%end

static void FABLERestoreAlertAppearance(UIView *view) {
    NSDictionary *original=objc_getAssociatedObject(view,&kFABLEOriginalAlertAppearanceKey);
    if (!original) return;
    view.layer.cornerRadius=[original[@"cornerRadius"] doubleValue];
    if (@available(iOS 13.0, *)) view.layer.cornerCurve=original[@"cornerCurve"]==NSNull.null? kCACornerCurveCircular : original[@"cornerCurve"];
    view.layer.borderWidth=[original[@"borderWidth"] doubleValue];
    id border=original[@"borderColor"];
    view.layer.borderColor=border==NSNull.null?nil:[border CGColor];
    view.clipsToBounds=[original[@"clipsToBounds"] boolValue];
    objc_setAssociatedObject(view,&kFABLEOriginalAlertAppearanceKey,nil,OBJC_ASSOCIATION_RETAIN_NONATOMIC);
}

%hook UIAlertController
- (void)viewDidLayoutSubviews {
    %orig;
    NSUserDefaults *prefs = [[NSUserDefaults alloc] initWithSuiteName:@"com.fable.ios27"];
    BOOL enabled=(![prefs objectForKey:@"Enabled"] || [prefs boolForKey:@"Enabled"]);
    BOOL glassEnabled=(![prefs objectForKey:@"LiquidGlassEnabled"] || [prefs boolForKey:@"LiquidGlassEnabled"]);
    BOOL appAlertsEnabled=(![prefs objectForKey:@"AppAlertGlassEnabled"] || [prefs boolForKey:@"AppAlertGlassEnabled"]);
    if (!enabled || !glassEnabled || !appAlertsEnabled) { FABLERestoreAlertAppearance(self.view); return; }
    if (!objc_getAssociatedObject(self.view,&kFABLEOriginalAlertAppearanceKey)) {
        id curve=(id)kCACornerCurveCircular;
        if (@available(iOS 13.0, *)) curve=self.view.layer.cornerCurve ?: (id)kCACornerCurveCircular;
        NSDictionary *original=@{
            @"cornerRadius":@(self.view.layer.cornerRadius),
            @"cornerCurve":curve,
            @"borderWidth":@(self.view.layer.borderWidth),
            @"borderColor":self.view.layer.borderColor?[UIColor colorWithCGColor:self.view.layer.borderColor]:(id)NSNull.null,
            @"clipsToBounds":@(self.view.clipsToBounds)
        };
        objc_setAssociatedObject(self.view,&kFABLEOriginalAlertAppearanceKey,original,OBJC_ASSOCIATION_RETAIN_NONATOMIC);
    }
    if (@available(iOS 13.0, *)) {
        self.view.layer.cornerRadius = 25.0;
        self.view.layer.cornerCurve = kCACornerCurveContinuous;
        self.view.layer.borderWidth = 0.6;
        self.view.layer.borderColor = [UIColor colorWithWhite:1 alpha:0.22].CGColor;
        self.view.clipsToBounds = YES;
    }
}
%end
%end

// The iOS keyboard is hosted by SpringBoard on iOS 15. Keep this hook in
// SpringBoard as well as the selected app processes so the keyboard window
// can actually receive the per-key glass treatment.
%group FABLESpringBoardKeyboard
%hook UIWindow
- (void)layoutSubviews {
    %orig;
    FABLEApplyKeyboardGlass(self);
}
%end
%end

%ctor {
    @autoreleasepool {
        if ([NSBundle.mainBundle.bundleIdentifier isEqualToString:@"com.apple.springboard"]) {
            %init(FABLESpringBoardKeyboard);
        }
    }
}

%ctor {
    @autoreleasepool {
        NSString *bundle = NSBundle.mainBundle.bundleIdentifier ?: @"";
        NSArray *targets = @[@"com.apple.Preferences",@"com.apple.mobileslideshow",@"com.apple.Music",@"com.apple.mobilesafari",@"com.apple.mobilephone",@"com.apple.MobileSMS"];
        if ([targets containsObject:bundle]) %init(FABLENativeAppUI);
    }
}
