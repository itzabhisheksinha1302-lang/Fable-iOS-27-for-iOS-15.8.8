#import <UIKit/UIKit.h>
#import <objc/runtime.h>

%group FABLENativeAppUI
%hook UITabBar
- (void)layoutSubviews {
    %orig;
    NSUserDefaults *prefs = [[NSUserDefaults alloc] initWithSuiteName:@"com.fable.ios27"];
    if ([prefs objectForKey:@"Enabled"] && ![prefs boolForKey:@"Enabled"]) return;
    if ([prefs objectForKey:@"LiquidGlassEnabled"] && ![prefs boolForKey:@"LiquidGlassEnabled"]) return;
    if (@available(iOS 13.0, *)) {
        UITabBarAppearance *appearance = [self.standardAppearance copy];
        [appearance configureWithDefaultBackground];
        appearance.backgroundEffect = [UIBlurEffect effectWithStyle:UIBlurEffectStyleSystemThinMaterial];
        appearance.backgroundColor = [UIColor colorWithWhite:1 alpha:0.12];
        appearance.shadowColor = [UIColor colorWithWhite:1 alpha:0.18];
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

%hook UIAlertController
- (void)viewDidLayoutSubviews {
    %orig;
    NSUserDefaults *prefs = [[NSUserDefaults alloc] initWithSuiteName:@"com.fable.ios27"];
    if ([prefs objectForKey:@"Enabled"] && ![prefs boolForKey:@"Enabled"]) return;
    if ([prefs objectForKey:@"LiquidGlassEnabled"] && ![prefs boolForKey:@"LiquidGlassEnabled"]) return;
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

%ctor {
    @autoreleasepool {
        NSString *bundle = NSBundle.mainBundle.bundleIdentifier ?: @"";
        NSArray *targets = @[@"com.apple.Preferences",@"com.apple.mobileslideshow",@"com.apple.Music",@"com.apple.mobilesafari",@"com.apple.mobilephone",@"com.apple.MobileSMS"];
        if ([targets containsObject:bundle]) %init(FABLENativeAppUI);
    }
}
