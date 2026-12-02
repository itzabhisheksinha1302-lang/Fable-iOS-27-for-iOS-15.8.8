#import "FABLELockPullSheetController.h"
#import "FABLEGlassSurface.h"
#import <objc/runtime.h>

static char kFABLEPullSheetControllerKey;

@interface FABLELockPullSheetController ()
@property(nonatomic,weak) UIWindow *window;
@property(nonatomic,strong) FABLEGlassSurface *sheet;
@property(nonatomic,strong) UIView *grabber;
@property(nonatomic,strong) UILabel *titleLabel;
@property(nonatomic,strong) UILabel *subtitleLabel;
@property(nonatomic,strong) UILabel *batteryDetailLabel;
@property(nonatomic,strong) UIImageView *batterySymbolView;
@property(nonatomic,assign) BOOL isOpen;
@end

@implementation FABLELockPullSheetController
- (void)dealloc { [[NSNotificationCenter defaultCenter] removeObserver:self]; }
- (void)preferencesChanged {
    NSUserDefaults *prefs=[[NSUserDefaults alloc] initWithSuiteName:@"com.fable.ios27"];
    BOOL enabled=(![prefs objectForKey:@"Enabled"] || [prefs boolForKey:@"Enabled"]) && (![prefs objectForKey:@"LockPullSheetEnabled"] || [prefs boolForKey:@"LockPullSheetEnabled"]);
    if (!enabled && self.isOpen) [self setOpen:NO];
}

+ (instancetype)shared {
    static FABLELockPullSheetController *controller;
    static dispatch_once_t once;
    dispatch_once(&once, ^{ controller=[FABLELockPullSheetController new]; });
    return controller;
}

- (void)installInWindow:(UIWindow *)window {
    if (!window) return;
    FABLELockPullSheetController *existing=objc_getAssociatedObject(window,&kFABLEPullSheetControllerKey);
    if (existing) return;
    self.window=window;
    [[NSNotificationCenter defaultCenter] addObserver:self selector:@selector(preferencesChanged) name:@"com.fable.ios27.preferencesChanged" object:nil];
    CGFloat width=MIN(window.bounds.size.width-16.0,420.0);
    CGFloat height=224.0;
    self.sheet=[[FABLEGlassSurface alloc] initWithFrame:CGRectMake((window.bounds.size.width-width)/2.0,window.bounds.size.height+18.0,width,height)];
    self.sheet.overrideUserInterfaceStyle=UIUserInterfaceStyleDark;
    self.sheet.cornerRadius=28.0;
    self.sheet.tintColor=[UIColor colorWithWhite:0.10 alpha:0.72];
    self.sheet.highlightOpacity=0.14;
    self.sheet.layer.cornerRadius=28.0;
    self.sheet.layer.maskedCorners=kCALayerMinXMinYCorner|kCALayerMaxXMinYCorner|kCALayerMinXMaxYCorner|kCALayerMaxXMaxYCorner;
    self.sheet.layer.borderWidth=0.55;
    self.sheet.layer.borderColor=[UIColor colorWithWhite:1.0 alpha:0.20].CGColor;
    self.sheet.clipsToBounds=YES;
    [self.sheet applyMaterial];
    self.sheet.userInteractionEnabled=YES;
    self.sheet.autoresizingMask=UIViewAutoresizingFlexibleWidth|UIViewAutoresizingFlexibleTopMargin;
    [window addSubview:self.sheet];

    self.grabber=[[UIView alloc] initWithFrame:CGRectMake((width-30.0)/2.0,10.0,30.0,4.0)];
    self.grabber.backgroundColor=[UIColor colorWithWhite:1.0 alpha:0.48];
    self.grabber.layer.cornerRadius=2.0;
    [self.sheet addSubview:self.grabber];

    self.titleLabel=[[UILabel alloc] initWithFrame:CGRectMake(22.0,30.0,width-44.0,27.0)];
    self.titleLabel.text=@"Quick glance";
    self.titleLabel.font=[UIFont systemFontOfSize:18.0 weight:UIFontWeightSemibold];
    self.titleLabel.textColor=UIColor.labelColor;
    [self.sheet addSubview:self.titleLabel];

    self.subtitleLabel=[[UILabel alloc] initWithFrame:CGRectMake(22.0,57.0,width-44.0,18.0)];
    self.subtitleLabel.text=@"Your day, at a glance";
    self.subtitleLabel.font=[UIFont systemFontOfSize:11.0 weight:UIFontWeightRegular];
    self.subtitleLabel.textColor=UIColor.secondaryLabelColor;
    [self.sheet addSubview:self.subtitleLabel];

    NSArray *symbols=@[@"cloud.sun.fill",@"calendar",@"battery.100percent"];
    NSArray *titles=@[@"Weather",@"Calendar",@"Battery"];
    NSArray *details=@[@"Local preview",@"Upcoming",@"Device level"];
    CGFloat gap=9.0;
    CGFloat cardWidth=(width-40.0-gap*2.0)/3.0;
    for (NSInteger i=0;i<3;i++) {
        CGFloat x=20.0+i*(cardWidth+gap);
        FABLEGlassSurface *tile=[[FABLEGlassSurface alloc] initWithFrame:CGRectMake(x,84.0,cardWidth,94.0)];
        tile.cornerRadius=17.0;
        tile.tintColor=[UIColor colorWithWhite:0.12 alpha:0.55];
        tile.highlightOpacity=0.12;
        tile.layer.borderWidth=0.5;
        tile.layer.borderColor=[UIColor colorWithWhite:1.0 alpha:0.15].CGColor;
        [tile applyMaterial];
        [self.sheet addSubview:tile];

        UIImageView *symbol=[[UIImageView alloc] initWithImage:[UIImage systemImageNamed:symbols[i]]];
        symbol.frame=CGRectMake(10.0,10.0,21.0,21.0);
        symbol.contentMode=UIViewContentModeScaleAspectFit;
        symbol.tintColor=[UIColor colorWithWhite:1.0 alpha:0.78];
        [tile addSubview:symbol];

        UILabel *name=[[UILabel alloc] initWithFrame:CGRectMake(10.0,42.0,cardWidth-20.0,16.0)];
        name.text=titles[i];
        name.font=[UIFont systemFontOfSize:10.5 weight:UIFontWeightSemibold];
        name.textColor=UIColor.labelColor;
        [tile addSubview:name];

        UILabel *detail=[[UILabel alloc] initWithFrame:CGRectMake(10.0,60.0,cardWidth-20.0,25.0)];
        detail.text=details[i];
        detail.font=[UIFont systemFontOfSize:8.5];
        detail.textColor=UIColor.secondaryLabelColor;
        detail.numberOfLines=2;
        [tile addSubview:detail];
        UIButton *action=[UIButton buttonWithType:UIButtonTypeCustom];
        action.frame=tile.bounds;
        action.autoresizingMask=UIViewAutoresizingFlexibleWidth|UIViewAutoresizingFlexibleHeight;
        action.backgroundColor=UIColor.clearColor;
        action.tag=i;
        [action addTarget:self action:@selector(handleQuickCard:) forControlEvents:UIControlEventTouchUpInside];
        [tile addSubview:action];
        if (i==2) { self.batteryDetailLabel=detail; self.batterySymbolView=symbol; }
    }

    [self updateBatteryCard];

    UILabel *footer=[[UILabel alloc] initWithFrame:CGRectMake(22.0,190.0,width-44.0,18.0)];
    footer.text=@"Swipe down to dismiss";
    footer.textAlignment=NSTextAlignmentCenter;
    footer.font=[UIFont systemFontOfSize:10.0 weight:UIFontWeightMedium];
    footer.textColor=UIColor.secondaryLabelColor;
    [self.sheet addSubview:footer];

    UIPanGestureRecognizer *pan=[[UIPanGestureRecognizer alloc] initWithTarget:self action:@selector(handlePull:)];
    pan.delegate=self;
    pan.cancelsTouchesInView=NO;
    [window addGestureRecognizer:pan];
    objc_setAssociatedObject(window,&kFABLEPullSheetControllerKey,self,OBJC_ASSOCIATION_RETAIN_NONATOMIC);
}

- (void)updateBatteryCard {
    UIDevice *device=UIDevice.currentDevice;
    device.batteryMonitoringEnabled=YES;
    if (!self.batteryDetailLabel) return;
    float level=device.batteryLevel;
    if (level < 0.0) {
        self.batteryDetailLabel.text=@"Level unavailable";
        self.batterySymbolView.image=[UIImage systemImageNamed:@"battery.0percent"];
        return;
    }
    NSInteger percent=(NSInteger)roundf(level*100.0f);
    self.batteryDetailLabel.text=[NSString stringWithFormat:@"%ld%%%@",(long)percent,(device.batteryState==UIDeviceBatteryStateCharging?@" · Charging":@"")];
    NSString *symbol=percent>=90?@"battery.100percent":(percent>=60?@"battery.75percent":(percent>=35?@"battery.50percent":(percent>=15?@"battery.25percent":@"battery.0percent")));
    if (device.batteryState==UIDeviceBatteryStateCharging) symbol=[symbol stringByAppendingString:@".bolt"];
    self.batterySymbolView.image=[UIImage systemImageNamed:symbol];
}
- (void)handleQuickCard:(UIButton *)sender {
    if (sender.tag==2) { [self updateBatteryCard]; return; }
    NSURL *url=[NSURL URLWithString:(sender.tag==0?@"weather://":@"calshow://")];
    if (url) [UIApplication.sharedApplication openURL:url options:@{} completionHandler:nil];
}
- (BOOL)claimsBottomGestureAtPoint:(CGPoint)point inWindow:(UIWindow *)window {
    if (!window || self.window!=window || !self.sheet) return NO;
    NSUserDefaults *prefs=[[NSUserDefaults alloc] initWithSuiteName:@"com.fable.ios27"];
    if (([prefs objectForKey:@"Enabled"] && ![prefs boolForKey:@"Enabled"]) || ([prefs objectForKey:@"LockPullSheetEnabled"] && ![prefs boolForKey:@"LockPullSheetEnabled"])) return NO;
    if (self.isOpen) return CGRectContainsPoint(self.sheet.frame,point);
    return point.y>=window.bounds.size.height-42.0;
}
- (BOOL)gestureRecognizer:(UIGestureRecognizer *)gestureRecognizer shouldReceiveTouch:(UITouch *)touch {
    if (!self.window) return NO;
    NSUserDefaults *prefs=[[NSUserDefaults alloc] initWithSuiteName:@"com.fable.ios27"];
    if (([prefs objectForKey:@"Enabled"] && ![prefs boolForKey:@"Enabled"]) || ([prefs objectForKey:@"LockPullSheetEnabled"] && ![prefs boolForKey:@"LockPullSheetEnabled"])) return NO;
    CGPoint point=[touch locationInView:self.window];
    if (self.isOpen) return CGRectContainsPoint(self.sheet.frame,point);
    return point.y>=self.window.bounds.size.height-42.0;
}

- (void)handlePull:(UIPanGestureRecognizer *)gesture {
    if (gesture.state!=UIGestureRecognizerStateEnded) return;
    NSUserDefaults *prefs=[[NSUserDefaults alloc] initWithSuiteName:@"com.fable.ios27"];
    if (([prefs objectForKey:@"Enabled"] && ![prefs boolForKey:@"Enabled"]) || ([prefs objectForKey:@"LockPullSheetEnabled"] && ![prefs boolForKey:@"LockPullSheetEnabled"])) return;
    CGPoint translation=[gesture translationInView:self.window];
    CGPoint velocity=[gesture velocityInView:self.window];
    if (!self.isOpen && (translation.y < -48.0 || velocity.y < -520.0)) {
        [self setOpen:YES];
    } else if (self.isOpen && (translation.y > 58.0 || velocity.y > 520.0)) {
        [self setOpen:NO];
    }
}

- (void)setOpen:(BOOL)open {
    if (!self.window || self.isOpen==open) return;
    self.isOpen=open;
    CGFloat width=MIN(self.window.bounds.size.width-16.0,420.0);
    CGFloat height=224.0;
    CGFloat x=(self.window.bounds.size.width-width)/2.0;
    CGFloat y=open ? self.window.bounds.size.height-height-8.0 : self.window.bounds.size.height+18.0;
    [UIView animateWithDuration:0.48 delay:0.0 usingSpringWithDamping:0.86 initialSpringVelocity:0.25 options:UIViewAnimationOptionBeginFromCurrentState|UIViewAnimationOptionAllowUserInteraction animations:^{
        self.sheet.frame=CGRectMake(x,y,width,height);
    } completion:nil];
}

@end
