#import "FABLELockStudioController.h"
#import "FABLEGlassSurface.h"

@interface FABLEDraggablePreviewItem : UILabel
@end
@implementation FABLEDraggablePreviewItem
- (instancetype)initWithFrame:(CGRect)frame {
    if ((self=[super initWithFrame:frame])) {
        self.userInteractionEnabled=YES;
        UIPanGestureRecognizer *pan=[[UIPanGestureRecognizer alloc] initWithTarget:self action:@selector(drag:)];
        [self addGestureRecognizer:pan];
    }
    return self;
}
- (void)drag:(UIPanGestureRecognizer *)g {
    UIView *parent=self.superview;
    CGPoint delta=[g translationInView:parent];
    self.center=CGPointMake(self.center.x+delta.x,self.center.y+delta.y);
    [g setTranslation:CGPointZero inView:parent];
}
@end

@interface FABLELockStudioController ()
@property(nonatomic,strong) FABLEGlassSurface *card;
@property(nonatomic,strong) UIView *wallpaper;
@property(nonatomic,strong) FABLEDraggablePreviewItem *clock;
@property(nonatomic,strong) FABLEDraggablePreviewItem *date;
@property(nonatomic,strong) FABLEDraggablePreviewItem *widget;
@property(nonatomic,strong) UISlider *sizeSlider;
@property(nonatomic,strong) UISlider *hueSlider;
@property(nonatomic,strong) UISlider *widthSlider;
@property(nonatomic,strong) UISlider *heightSlider;
@property(nonatomic,strong) UISegmentedControl *style;
@property(nonatomic,weak) UIWindow *host;
@end
@implementation FABLELockStudioController
+ (instancetype)shared { static id x; static dispatch_once_t once; dispatch_once(&once,^{x=[self new];}); return x; }
- (void)loadView {
    self.view=[[UIView alloc] initWithFrame:UIScreen.mainScreen.bounds];
    self.view.backgroundColor=[UIColor colorWithWhite:0 alpha:0.55];
    CGFloat w=MIN(350,self.view.bounds.size.width-24), h=MIN(630,self.view.bounds.size.height-24);
    self.card=[[FABLEGlassSurface alloc] initWithFrame:CGRectMake((self.view.bounds.size.width-w)/2,(self.view.bounds.size.height-h)/2,w,h)];
    self.card.cornerRadius=30; self.card.tintColor=[UIColor colorWithWhite:0.9 alpha:0.2]; [self.card applyMaterial]; [self.view addSubview:self.card];
    UILabel *head=[[UILabel alloc] initWithFrame:CGRectMake(18,14,w-36,28)];
    head.text=@"Lock Screen Studio"; head.font=[UIFont systemFontOfSize:20 weight:UIFontWeightBold]; head.textColor=UIColor.labelColor; [self.card addSubview:head];
    UIButton *close=[UIButton buttonWithType:UIButtonTypeSystem]; close.frame=CGRectMake(w-48,12,32,32); [close setImage:[UIImage systemImageNamed:@"xmark.circle.fill"] forState:UIControlStateNormal]; [close addTarget:self action:@selector(close) forControlEvents:UIControlEventTouchUpInside]; [self.card addSubview:close];
    self.wallpaper=[[UIView alloc] initWithFrame:CGRectMake(18,54,w-36,340)];
    self.wallpaper.backgroundColor=[UIColor colorWithDynamicProvider:^UIColor *(UITraitCollection *t){return t.userInterfaceStyle==UIUserInterfaceStyleDark?[UIColor colorWithRed:0.12 green:0.18 blue:0.30 alpha:1]:[UIColor colorWithRed:0.36 green:0.53 blue:0.70 alpha:1];}];
    self.wallpaper.layer.cornerRadius=24; self.wallpaper.clipsToBounds=YES; [self.card addSubview:self.wallpaper];
    CAGradientLayer *g=[CAGradientLayer layer]; g.frame=self.wallpaper.bounds; g.colors=@[(id)[UIColor colorWithRed:0.2 green:0.34 blue:0.56 alpha:1].CGColor,(id)[UIColor colorWithRed:0.72 green:0.62 blue:0.72 alpha:1].CGColor]; [self.wallpaper.layer insertSublayer:g atIndex:0];
    self.date=[[FABLEDraggablePreviewItem alloc] initWithFrame:CGRectMake(24,24,w-84,22)]; self.date.text=@"Wednesday, December 2"; self.date.textAlignment=NSTextAlignmentCenter; self.date.font=[UIFont systemFontOfSize:12 weight:UIFontWeightMedium]; self.date.textColor=UIColor.whiteColor; [self.wallpaper addSubview:self.date];
    self.clock=[[FABLEDraggablePreviewItem alloc] initWithFrame:CGRectMake(12,54,w-60,105)]; self.clock.text=@"9:41"; self.clock.textAlignment=NSTextAlignmentCenter; self.clock.font=[UIFont systemFontOfSize:76 weight:UIFontWeightLight]; self.clock.textColor=UIColor.whiteColor; [self.wallpaper addSubview:self.clock];
    self.widget=[[FABLEDraggablePreviewItem alloc] initWithFrame:CGRectMake(24,255,w-84,58)]; self.widget.text=@"＋  Add widgets"; self.widget.textAlignment=NSTextAlignmentCenter; self.widget.font=[UIFont systemFontOfSize:14 weight:UIFontWeightSemibold]; self.widget.textColor=UIColor.whiteColor; self.widget.backgroundColor=[UIColor colorWithWhite:1 alpha:0.15]; self.widget.layer.cornerRadius=18; self.widget.clipsToBounds=YES; [self.wallpaper addSubview:self.widget];
    CGFloat y=408;
    UILabel *hint=[[UILabel alloc] initWithFrame:CGRectMake(18,y,w-36,18)]; hint.text=@"Drag the clock, date and widget preview to reposition."; hint.font=[UIFont systemFontOfSize:10]; hint.textColor=UIColor.secondaryLabelColor; [self.card addSubview:hint]; y+=26;
    self.sizeSlider=[self slider:@"Clock size" min:48 max:92 val:76 y:y width:w]; y+=46;
    self.widthSlider=[self slider:@"Clock width" min:0.65 max:1.35 val:1 y:y width:w]; y+=46;
    self.heightSlider=[self slider:@"Clock height" min:0.65 max:1.35 val:1 y:y width:w]; y+=46;
    self.hueSlider=[self slider:@"Clock colour" min:0 max:1 val:0.58 y:y width:w]; y+=46;
    self.style=[[UISegmentedControl alloc] initWithItems:@[@"Classic",@"Glass",@"Bold"]]; self.style.frame=CGRectMake(18,y,w-36,30); [self.card addSubview:self.style]; [self.style addTarget:self action:@selector(updatePreview) forControlEvents:UIControlEventValueChanged]; y+=42;
    UIButton *save=[UIButton buttonWithType:UIButtonTypeSystem]; save.frame=CGRectMake(18,h-48,w-36,36); save.backgroundColor=[UIColor colorWithRed:0.12 green:0.48 blue:0.98 alpha:1]; save.layer.cornerRadius=14; [save setTitle:@"Save layout" forState:UIControlStateNormal]; [save setTitleColor:UIColor.whiteColor forState:UIControlStateNormal]; [save addTarget:self action:@selector(save) forControlEvents:UIControlEventTouchUpInside]; [self.card addSubview:save];
}
- (UISlider *)slider:(NSString *)name min:(float)min max:(float)max val:(float)val y:(CGFloat)y width:(CGFloat)w {
    UILabel *l=[[UILabel alloc] initWithFrame:CGRectMake(18,y,w-36,15)]; l.text=name; l.font=[UIFont systemFontOfSize:11 weight:UIFontWeightMedium]; l.textColor=UIColor.labelColor; [self.card addSubview:l];
    UISlider *s=[[UISlider alloc] initWithFrame:CGRectMake(14,y+14,w-28,25)]; s.minimumValue=min;s.maximumValue=max;s.value=val;[s addTarget:self action:@selector(updatePreview) forControlEvents:UIControlEventValueChanged];[self.card addSubview:s]; return s;
}
- (void)updatePreview {
    self.clock.font=[UIFont systemFontOfSize:self.sizeSlider.value weight:self.style.selectedSegmentIndex==2?UIFontWeightSemibold:UIFontWeightLight];
    self.clock.transform=CGAffineTransformMake(self.widthSlider.value,0,0,self.heightSlider.value,0,0);
    self.clock.textColor=[UIColor colorWithHue:self.hueSlider.value saturation:0.25 brightness:1 alpha:1];
    self.clock.layer.shadowColor=UIColor.blackColor.CGColor; self.clock.layer.shadowOpacity=self.style.selectedSegmentIndex==1?0.5:0; self.clock.layer.shadowRadius=12;
}
- (void)save {
    NSUserDefaults *d=[[NSUserDefaults alloc] initWithSuiteName:@"com.fable.ios27"];
    [d setFloat:self.sizeSlider.value forKey:@"LockClockSize"];[d setFloat:self.widthSlider.value forKey:@"LockClockWidth"];[d setFloat:self.heightSlider.value forKey:@"LockClockHeight"];[d setFloat:self.hueSlider.value forKey:@"LockClockHue"];[d setInteger:self.style.selectedSegmentIndex forKey:@"LockClockStyle"];[d synchronize];[self close];
}
- (void)presentFromWindow:(UIWindow *)window { self.host=window; self.view.frame=window.bounds;[window addSubview:self.view];self.view.alpha=0;[UIView animateWithDuration:0.3 animations:^{self.view.alpha=1;}]; }
- (void)close {[UIView animateWithDuration:0.2 animations:^{self.view.alpha=0;} completion:^(BOOL f){[self.view removeFromSuperview];}];}
@end
