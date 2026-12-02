#import "FABLECustomizerController.h"
#import "FABLEGlassSurface.h"
#import "FABLELockStudioController.h"
#import "FABLEControlCentreController.h"
#import "FABLEIntelligenceController.h"
#import "FABLEHomeStudioController.h"
#import "FABLEDIslandController.h"

static NSString * const kFABLEPrefs = @"com.fable.ios27";

@interface FABLECustomizerController ()
@property (nonatomic, strong) FABLEGlassSurface *panel;
@property (nonatomic, strong) UIScrollView *scroll;
@property (nonatomic, strong) UILabel *previewClock;
@property (nonatomic, strong) UISlider *clockWidth;
@property (nonatomic, strong) UISlider *clockHeight;
@property (nonatomic, strong) UISlider *clockHue;
@property (nonatomic, strong) UISlider *wallpaperDim;
@property (nonatomic, strong) UISlider *glassTint;
@property (nonatomic, strong) UISegmentedControl *iconStyle;
@property (nonatomic, strong) UISegmentedControl *layoutStyle;
@property (nonatomic, strong) UISwitch *masterEnabled;
@property (nonatomic, strong) UISwitch *glassEnabled;
@property (nonatomic, strong) UISwitch *gestureEnabled;
@property (nonatomic, strong) UISwitch *dynamicIslandEnabled;
@property (nonatomic, strong) UISwitch *pullSheetEnabled;
@property (nonatomic, strong) UISwitch *largeIconsEnabled;
@property (nonatomic, strong) UISwitch *hideLabelsEnabled;
@property (nonatomic, strong) UISwitch *glassDockEnabled;
@property (nonatomic, strong) UISwitch *appTabBarEnabled;
@property (nonatomic, strong) UISwitch *appAlertsEnabled;
@property (nonatomic, strong) UISwitch *keyboardGlassEnabled;
@property (nonatomic, strong) UISwitch *controlCentreGlassEnabled;
@property (nonatomic, weak) UIWindow *hostWindow;
@end

@implementation FABLECustomizerController
+ (instancetype)shared {
    static FABLECustomizerController *vc;
    static dispatch_once_t once;
    dispatch_once(&once, ^{ vc = [FABLECustomizerController new]; });
    return vc;
}
- (void)loadView {
    self.view = [[UIView alloc] initWithFrame:UIScreen.mainScreen.bounds];
    self.view.overrideUserInterfaceStyle = UIUserInterfaceStyleDark;
    self.view.backgroundColor = [UIColor colorWithWhite:0 alpha:0.42];
    UIBlurEffect *backdrop = [UIBlurEffect effectWithStyle:UIBlurEffectStyleSystemThinMaterialDark];
    UIVisualEffectView *blur = [[UIVisualEffectView alloc] initWithEffect:backdrop];
    blur.frame = self.view.bounds;
    blur.autoresizingMask = UIViewAutoresizingFlexibleWidth | UIViewAutoresizingFlexibleHeight;
    [self.view addSubview:blur];

    CGFloat width = MIN(350.0, self.view.bounds.size.width - 28.0);
    CGFloat height = MIN(570.0, self.view.bounds.size.height - 44.0);
    self.panel = [[FABLEGlassSurface alloc] initWithFrame:CGRectMake((self.view.bounds.size.width-width)/2.0, (self.view.bounds.size.height-height)/2.0, width, height)];
    self.panel.cornerRadius = 26;
    self.panel.tintColor = [UIColor colorWithWhite:0.055 alpha:0.88];
    self.panel.highlightOpacity = 0.12;
    [self.panel applyMaterial];
    [self.view addSubview:self.panel];

    UILabel *heading = [[UILabel alloc] initWithFrame:CGRectMake(22, 18, width-76, 28)];
    heading.text = @"FABLE Customise";
    heading.textColor = UIColor.labelColor;
    heading.font = [UIFont systemFontOfSize:20 weight:UIFontWeightSemibold];
    [self.panel addSubview:heading];

    UIButton *close = [UIButton buttonWithType:UIButtonTypeSystem];
    close.frame = CGRectMake(width-52, 15, 34, 34);
    [close setImage:[UIImage systemImageNamed:@"xmark.circle.fill"] forState:UIControlStateNormal];
    close.tintColor = [UIColor secondaryLabelColor];
    [close addTarget:self action:@selector(closePanel) forControlEvents:UIControlEventTouchUpInside];
    [self.panel addSubview:close];

    self.scroll = [[UIScrollView alloc] initWithFrame:CGRectMake(0, 60, width, height-120)];
    self.scroll.alwaysBounceVertical = YES;
    [self.panel addSubview:self.scroll];
    CGFloat y = 12;
    y = [self addSection:@"SYSTEM" y:y];
    self.masterEnabled = [self addSwitch:@"Enable FABLE system effects" y:y];
    [self.masterEnabled addTarget:self action:@selector(saveSettings) forControlEvents:UIControlEventValueChanged];
    y += 38;
    self.glassEnabled = [self addSwitch:@"Liquid Glass appearance" y:y];
    [self.glassEnabled addTarget:self action:@selector(saveSettings) forControlEvents:UIControlEventValueChanged];
    y += 44;
    self.gestureEnabled = [self addSwitch:@"iPhone X gesture navigation" y:y];
    [self.gestureEnabled addTarget:self action:@selector(saveSettings) forControlEvents:UIControlEventValueChanged];
    y += 44;
    self.dynamicIslandEnabled = [self addSwitch:@"FABLE Dynamic Island" y:y];
    [self.dynamicIslandEnabled addTarget:self action:@selector(saveSettings) forControlEvents:UIControlEventValueChanged];
    y += 44;
    self.pullSheetEnabled = [self addSwitch:@"Lock Screen glass pull sheet" y:y];
    [self.pullSheetEnabled addTarget:self action:@selector(saveSettings) forControlEvents:UIControlEventValueChanged];
    y += 44;
    self.controlCentreGlassEnabled = [self addSwitch:@"Control Centre glass" y:y];
    [self.controlCentreGlassEnabled addTarget:self action:@selector(saveSettings) forControlEvents:UIControlEventValueChanged];
    y += 44;
    y = [self addSection:@"LOCK SCREEN" y:y];
    self.previewClock = [[UILabel alloc] initWithFrame:CGRectMake(20,y,width-40,76)];
    self.previewClock.text = @"9:41";
    self.previewClock.textAlignment = NSTextAlignmentCenter;
    self.previewClock.textColor = UIColor.labelColor;
    self.previewClock.font = [UIFont systemFontOfSize:62 weight:UIFontWeightLight];
    [self.scroll addSubview:self.previewClock];
    y += 86;
    self.clockWidth = [self addSlider:@"Clock width" min:0.65 max:1.35 value:1 y:y];
    y += 54;
    self.clockHeight = [self addSlider:@"Clock height" min:0.65 max:1.35 value:1 y:y];
    y += 62;
    self.clockHue = [self addSlider:@"Clock colour" min:0 max:1 value:0.58 y:y];
    y += 62;
    self.layoutStyle = [[UISegmentedControl alloc] initWithItems:@[@"Long", @"Compact", @"Glass"]];
    self.layoutStyle.frame = CGRectMake(18,y,width-36,34);
    self.layoutStyle.selectedSegmentIndex = 0;
    [self.layoutStyle addTarget:self action:@selector(updatePreview) forControlEvents:UIControlEventValueChanged];
    [self.scroll addSubview:self.layoutStyle];
    y += 52;
    y = [self addSection:@"HOME SCREEN" y:y];
    self.largeIconsEnabled = [self addSwitch:@"Large Home Screen icons" y:y];
    [self.largeIconsEnabled addTarget:self action:@selector(saveSettings) forControlEvents:UIControlEventValueChanged];
    y += 42;
    self.hideLabelsEnabled = [self addSwitch:@"Hide icon labels" y:y];
    [self.hideLabelsEnabled addTarget:self action:@selector(saveSettings) forControlEvents:UIControlEventValueChanged];
    y += 42;
    self.glassDockEnabled = [self addSwitch:@"Liquid Glass dock" y:y];
    [self.glassDockEnabled addTarget:self action:@selector(saveSettings) forControlEvents:UIControlEventValueChanged];
    y += 44;
    self.iconStyle = [[UISegmentedControl alloc] initWithItems:@[@"Normal", @"Tinted", @"Glass", @"Dark"]];
    self.iconStyle.frame = CGRectMake(18,y,width-36,34);
    self.iconStyle.selectedSegmentIndex = 2;
    [self.iconStyle addTarget:self action:@selector(saveSettings) forControlEvents:UIControlEventValueChanged];
    [self.scroll addSubview:self.iconStyle];
    y += 48;
    self.wallpaperDim = [self addSlider:@"Dim wallpaper" min:0 max:0.7 value:0.18 y:y];
    y += 62;
    y = [self addSection:@"LIQUID GLASS" y:y];
    self.glassTint = [self addSlider:@"Glass intensity" min:0.05 max:0.45 value:0.18 y:y];
    y += 62;
    y = [self addSection:@"APP APPEARANCE" y:y];
    self.appTabBarEnabled = [self addSwitch:@"Liquid Glass app tab bars" y:y];
    [self.appTabBarEnabled addTarget:self action:@selector(saveSettings) forControlEvents:UIControlEventValueChanged];
    y += 44;
    self.appAlertsEnabled = [self addSwitch:@"Rounded app alert surfaces" y:y];
    [self.appAlertsEnabled addTarget:self action:@selector(saveSettings) forControlEvents:UIControlEventValueChanged];
    y += 42;
    self.keyboardGlassEnabled = [self addSwitch:@"iPhone X Liquid Glass keyboard" y:y];
    [self.keyboardGlassEnabled addTarget:self action:@selector(saveSettings) forControlEvents:UIControlEventValueChanged];
    y += 48;
    UILabel *note = [[UILabel alloc] initWithFrame:CGRectMake(20,y,width-40,38)];
    note.text = @"Changes are stored as FABLE preferences. System-wide visual hooks are enabled progressively as each module is implemented.";
    note.numberOfLines = 2;
    note.font = [UIFont systemFontOfSize:10];
    note.textColor = UIColor.secondaryLabelColor;
    [self.scroll addSubview:note];
    y += 48;
    UIButton *lockStudio = [UIButton buttonWithType:UIButtonTypeSystem];
    lockStudio.frame = CGRectMake(18,y,width-36,34);
    [lockStudio setTitle:@"Open Lock Screen Studio" forState:UIControlStateNormal];
    [lockStudio setTitleColor:UIColor.systemBlueColor forState:UIControlStateNormal];
    [lockStudio addTarget:self action:@selector(openLockStudio) forControlEvents:UIControlEventTouchUpInside];
    [self.scroll addSubview:lockStudio];
    y += 40;
    UIButton *controlCentre = [UIButton buttonWithType:UIButtonTypeSystem];
    controlCentre.frame = CGRectMake(18,y,width-36,34);
    [controlCentre setTitle:@"Open Control Centre Studio" forState:UIControlStateNormal];
    [controlCentre setTitleColor:UIColor.systemBlueColor forState:UIControlStateNormal];
    [controlCentre addTarget:self action:@selector(openControlCentre) forControlEvents:UIControlEventTouchUpInside];
    [self.scroll addSubview:controlCentre];
    y += 40;
    UIButton *homeStudio = [UIButton buttonWithType:UIButtonTypeSystem];
    homeStudio.frame = CGRectMake(18,y,width-36,34);
    [homeStudio setTitle:@"Open Home Screen Studio" forState:UIControlStateNormal];
    [homeStudio setTitleColor:UIColor.systemBlueColor forState:UIControlStateNormal];
    [homeStudio addTarget:self action:@selector(openHomeStudio) forControlEvents:UIControlEventTouchUpInside];
    [self.scroll addSubview:homeStudio];
    y += 40;
    UIButton *intelligence = [UIButton buttonWithType:UIButtonTypeSystem];
    intelligence.frame = CGRectMake(18,y,width-36,34);
    [intelligence setTitle:@"Apple Intelligence & Siri" forState:UIControlStateNormal];
    [intelligence setTitleColor:UIColor.systemBlueColor forState:UIControlStateNormal];
    [intelligence addTarget:self action:@selector(openIntelligence) forControlEvents:UIControlEventTouchUpInside];
    [self.scroll addSubview:intelligence];
    y += 44;
    self.scroll.contentSize = CGSizeMake(width,y+10);

    UIButton *save = [UIButton buttonWithType:UIButtonTypeSystem];
    save.frame = CGRectMake(18,height-52,width-36,40);
    save.backgroundColor = [UIColor colorWithRed:0.12 green:0.48 blue:0.98 alpha:0.94];
    save.layer.cornerRadius = 15;
    [save setTitle:@"Save Customisation" forState:UIControlStateNormal];
    [save setTitleColor:UIColor.whiteColor forState:UIControlStateNormal];
    save.titleLabel.font = [UIFont systemFontOfSize:15 weight:UIFontWeightSemibold];
    [save addTarget:self action:@selector(saveAndClose) forControlEvents:UIControlEventTouchUpInside];
    [self.panel addSubview:save];
    [self loadSavedValues];
}
- (CGFloat)addSection:(NSString *)title y:(CGFloat)y {
    UILabel *label = [[UILabel alloc] initWithFrame:CGRectMake(20,y,300,18)];
    label.text = title;
    label.font = [UIFont systemFontOfSize:10 weight:UIFontWeightBold];
    label.textColor = [UIColor secondaryLabelColor];
    [self.scroll addSubview:label];
    return y+26;
}
- (UISwitch *)addSwitch:(NSString *)title y:(CGFloat)y {
    UILabel *label = [[UILabel alloc] initWithFrame:CGRectMake(20,y, self.panel.bounds.size.width-90,30)];
    label.text = title; label.font = [UIFont systemFontOfSize:12 weight:UIFontWeightMedium]; label.textColor = UIColor.labelColor; [self.scroll addSubview:label];
    UISwitch *toggle = [[UISwitch alloc] initWithFrame:CGRectMake(self.panel.bounds.size.width-68,y,48,30)]; [self.scroll addSubview:toggle];
    return toggle;
}
- (UISlider *)addSlider:(NSString *)title min:(float)min max:(float)max value:(float)value y:(CGFloat)y {
    UILabel *label = [[UILabel alloc] initWithFrame:CGRectMake(20,y, self.panel.bounds.size.width-40,18)];
    label.text = title;
    label.font = [UIFont systemFontOfSize:12 weight:UIFontWeightMedium];
    label.textColor = UIColor.labelColor;
    [self.scroll addSubview:label];
    UISlider *slider = [[UISlider alloc] initWithFrame:CGRectMake(18,y+20,self.panel.bounds.size.width-36,25)];
    slider.minimumValue=min; slider.maximumValue=max; slider.value=value;
    [slider addTarget:self action:@selector(updatePreview) forControlEvents:UIControlEventValueChanged];
    [self.scroll addSubview:slider];
    return slider;
}
- (void)loadSavedValues {
    NSUserDefaults *d = [[NSUserDefaults alloc] initWithSuiteName:kFABLEPrefs];
    self.clockWidth.value = [d objectForKey:@"ClockWidth"] ? [d floatForKey:@"ClockWidth"] : ([d objectForKey:@"LockClockWidth"] ? [d floatForKey:@"LockClockWidth"] : 1);
    self.clockHeight.value = [d objectForKey:@"ClockHeight"] ? [d floatForKey:@"ClockHeight"] : ([d objectForKey:@"LockClockHeight"] ? [d floatForKey:@"LockClockHeight"] : 1);
    self.clockHue.value = [d objectForKey:@"ClockHue"] ? [d floatForKey:@"ClockHue"] : ([d objectForKey:@"LockClockHue"] ? [d floatForKey:@"LockClockHue"] : 0.58);
    self.wallpaperDim.value = [d objectForKey:@"WallpaperDim"] ? [d floatForKey:@"WallpaperDim"] : 0.18;
    self.glassTint.value = [d objectForKey:@"GlassIntensity"] ? [d floatForKey:@"GlassIntensity"] : 0.18;
    self.iconStyle.selectedSegmentIndex = [d objectForKey:@"HomeIconStyle"] ? [d integerForKey:@"HomeIconStyle"] : ([d objectForKey:@"IconStyle"] ? [d integerForKey:@"IconStyle"] : 2);
    self.masterEnabled.on = [d objectForKey:@"Enabled"] ? [d boolForKey:@"Enabled"] : YES;
    self.glassEnabled.on = [d objectForKey:@"LiquidGlassEnabled"] ? [d boolForKey:@"LiquidGlassEnabled"] : YES;
    self.gestureEnabled.on = [d objectForKey:@"GestureNavigationEnabled"] ? [d boolForKey:@"GestureNavigationEnabled"] : YES;
    self.dynamicIslandEnabled.on = [d objectForKey:@"DynamicIslandEnabled"] ? [d boolForKey:@"DynamicIslandEnabled"] : YES;
    self.pullSheetEnabled.on = [d objectForKey:@"LockPullSheetEnabled"] ? [d boolForKey:@"LockPullSheetEnabled"] : YES;
    self.controlCentreGlassEnabled.on = [d objectForKey:@"ControlCentreGlassEnabled"] ? [d boolForKey:@"ControlCentreGlassEnabled"] : YES;
    self.largeIconsEnabled.on = [d boolForKey:@"HomeLargeIcons"];
    self.hideLabelsEnabled.on = [d boolForKey:@"HomeHideLabels"];
    self.glassDockEnabled.on = [d objectForKey:@"HomeGlassDock"] ? [d boolForKey:@"HomeGlassDock"] : YES;
    self.appTabBarEnabled.on = [d objectForKey:@"AppTabBarGlassEnabled"] ? [d boolForKey:@"AppTabBarGlassEnabled"] : YES;
    self.appAlertsEnabled.on = [d objectForKey:@"AppAlertGlassEnabled"] ? [d boolForKey:@"AppAlertGlassEnabled"] : YES;
    self.keyboardGlassEnabled.on = [d objectForKey:@"KeyboardGlassEnabled"] ? [d boolForKey:@"KeyboardGlassEnabled"] : YES;
    [self updatePreview];
}
- (void)updatePreview {
    CGFloat scale = self.clockWidth.value;
    self.previewClock.transform = CGAffineTransformMake(scale,0,0,self.clockHeight.value,0,0);
    self.previewClock.alpha = 1.0 - self.wallpaperDim.value * 0.35;
    self.previewClock.textColor = [UIColor colorWithHue:self.clockHue.value saturation:0.34 brightness:0.98 alpha:1.0];
    self.panel.tintColor = [UIColor colorWithWhite:0.92 alpha:self.glassTint.value];
    [self.panel applyMaterial];

    // Persist slider changes as they move so the system preview tracks the editor.
    NSUserDefaults *d = [[NSUserDefaults alloc] initWithSuiteName:kFABLEPrefs];
    [d setFloat:self.clockWidth.value forKey:@"ClockWidth"];
    [d setFloat:self.clockHeight.value forKey:@"ClockHeight"];
    [d setFloat:self.clockHue.value forKey:@"ClockHue"];
    [d setFloat:self.clockWidth.value forKey:@"LockClockWidth"];
    [d setFloat:self.clockHeight.value forKey:@"LockClockHeight"];
    [d setFloat:self.clockHue.value forKey:@"LockClockHue"];
    [d setFloat:self.wallpaperDim.value forKey:@"WallpaperDim"];
    [d setFloat:self.glassTint.value forKey:@"GlassIntensity"];
    [d setInteger:self.layoutStyle.selectedSegmentIndex forKey:@"ClockLayout"];
    [d synchronize];
    [[NSNotificationCenter defaultCenter] postNotificationName:@"com.fable.ios27.preferencesChanged" object:nil];
}
- (void)openHomeStudio { [[FABLEHomeStudioController shared] presentFromWindow:self.hostWindow]; }
- (void)openLockStudio { [[FABLELockStudioController shared] presentFromWindow:self.hostWindow]; }
- (void)openControlCentre { [[FABLEControlCentreController shared] presentFromWindow:self.hostWindow]; }
- (void)openIntelligence { [[FABLEIntelligenceController shared] presentFromWindow:self.hostWindow]; }
- (void)saveSettings {
    NSUserDefaults *d = [[NSUserDefaults alloc] initWithSuiteName:kFABLEPrefs];
    [d setInteger:self.iconStyle.selectedSegmentIndex forKey:@"IconStyle"];
    [d setInteger:self.iconStyle.selectedSegmentIndex forKey:@"HomeIconStyle"];
    [d setBool:self.masterEnabled.on forKey:@"Enabled"];
    [d setBool:self.glassEnabled.on forKey:@"LiquidGlassEnabled"];
    [d setBool:self.gestureEnabled.on forKey:@"GestureNavigationEnabled"];
    [d setBool:self.dynamicIslandEnabled.on forKey:@"DynamicIslandEnabled"];
    [d setBool:self.pullSheetEnabled.on forKey:@"LockPullSheetEnabled"];
    [d setBool:self.controlCentreGlassEnabled.on forKey:@"ControlCentreGlassEnabled"];
    [d setBool:self.largeIconsEnabled.on forKey:@"HomeLargeIcons"];
    [d setBool:self.hideLabelsEnabled.on forKey:@"HomeHideLabels"];
    [d setBool:self.glassDockEnabled.on forKey:@"HomeGlassDock"];
    [d setBool:self.appTabBarEnabled.on forKey:@"AppTabBarGlassEnabled"];
    [d setBool:self.appAlertsEnabled.on forKey:@"AppAlertGlassEnabled"];
    [d setBool:self.keyboardGlassEnabled.on forKey:@"KeyboardGlassEnabled"];
    [d synchronize];
    [[NSNotificationCenter defaultCenter] postNotificationName:@"com.fable.ios27.preferencesChanged" object:nil];
    [[FABLEDIslandController shared] refresh];
}
- (void)saveAndClose {
    NSUserDefaults *d = [[NSUserDefaults alloc] initWithSuiteName:kFABLEPrefs];
    [d setFloat:self.clockWidth.value forKey:@"ClockWidth"];
    [d setFloat:self.clockHeight.value forKey:@"ClockHeight"];
    [d setFloat:self.clockHue.value forKey:@"ClockHue"];
    [d setFloat:self.clockWidth.value forKey:@"LockClockWidth"];
    [d setFloat:self.clockHeight.value forKey:@"LockClockHeight"];
    [d setFloat:self.clockHue.value forKey:@"LockClockHue"];
    [d setFloat:self.wallpaperDim.value forKey:@"WallpaperDim"];
    [d setFloat:self.glassTint.value forKey:@"GlassIntensity"];
    [d setInteger:self.iconStyle.selectedSegmentIndex forKey:@"IconStyle"];
    [d setInteger:self.iconStyle.selectedSegmentIndex forKey:@"HomeIconStyle"];
    [d setBool:self.masterEnabled.on forKey:@"Enabled"];
    [d setBool:self.glassEnabled.on forKey:@"LiquidGlassEnabled"];
    [d setBool:self.gestureEnabled.on forKey:@"GestureNavigationEnabled"];
    [d setBool:self.dynamicIslandEnabled.on forKey:@"DynamicIslandEnabled"];
    [d setBool:self.pullSheetEnabled.on forKey:@"LockPullSheetEnabled"];
    [d setBool:self.controlCentreGlassEnabled.on forKey:@"ControlCentreGlassEnabled"];
    [d setBool:self.largeIconsEnabled.on forKey:@"HomeLargeIcons"];
    [d setBool:self.hideLabelsEnabled.on forKey:@"HomeHideLabels"];
    [d setBool:self.glassDockEnabled.on forKey:@"HomeGlassDock"];
    [d setBool:self.appTabBarEnabled.on forKey:@"AppTabBarGlassEnabled"];
    [d setBool:self.appAlertsEnabled.on forKey:@"AppAlertGlassEnabled"];
    [d setInteger:self.layoutStyle.selectedSegmentIndex forKey:@"ClockLayout"];
    [d synchronize];
    [[NSNotificationCenter defaultCenter] postNotificationName:@"com.fable.ios27.preferencesChanged" object:nil];
    [[FABLEDIslandController shared] refresh];
    [self closePanel];
}
- (void)presentFromWindow:(UIWindow *)window {
    self.hostWindow = window;
    if (self.view.superview) return;
    self.view.frame = window.bounds;
    [window addSubview:self.view];
    self.view.alpha = 0;
    self.panel.transform = CGAffineTransformMakeScale(0.94,0.94);
    [UIView animateWithDuration:0.32 delay:0 usingSpringWithDamping:0.82 initialSpringVelocity:0.3 options:UIViewAnimationOptionCurveEaseOut animations:^{
        self.view.alpha = 1;
        self.panel.transform = CGAffineTransformIdentity;
    } completion:nil];
}
- (void)closePanel {
    [UIView animateWithDuration:0.2 animations:^{ self.view.alpha=0; } completion:^(BOOL finished) {
        [self.view removeFromSuperview];
    }];
}
@end
