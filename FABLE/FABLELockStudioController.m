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
    CGPoint next=CGPointMake(self.center.x+delta.x,self.center.y+delta.y);
    CGFloat halfW=self.bounds.size.width*self.transform.a/2.0;
    CGFloat halfH=self.bounds.size.height*self.transform.d/2.0;
    next.x=MIN(parent.bounds.size.width-halfW,MAX(halfW,next.x));
    next.y=MIN(parent.bounds.size.height-halfH,MAX(halfH,next.y));
    self.center=next;
    [g setTranslation:CGPointZero inView:parent];
}
@end

@interface FABLELockStudioController () <UIGestureRecognizerDelegate>
@property(nonatomic,strong) FABLEGlassSurface *card;
@property(nonatomic,strong) UIView *wallpaper;
@property(nonatomic,strong) FABLEDraggablePreviewItem *clock;
@property(nonatomic,strong) FABLEDraggablePreviewItem *date;
@property(nonatomic,strong) FABLEDraggablePreviewItem *widget;
@property(nonatomic,strong) FABLEGlassSurface *notificationStack;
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
    self.view.overrideUserInterfaceStyle=UIUserInterfaceStyleDark;
    self.view.backgroundColor=[UIColor colorWithWhite:0 alpha:0.55];
    CGFloat w=MIN(350,self.view.bounds.size.width-24), h=MIN(630,self.view.bounds.size.height-24);
    self.card=[[FABLEGlassSurface alloc] initWithFrame:CGRectMake((self.view.bounds.size.width-w)/2,(self.view.bounds.size.height-h)/2,w,h)];
    self.card.cornerRadius=26; self.card.tintColor=[UIColor colorWithWhite:0.07 alpha:0.78]; self.card.highlightOpacity=0.13; [self.card applyMaterial]; [self.view addSubview:self.card];
    UILabel *head=[[UILabel alloc] initWithFrame:CGRectMake(18,14,w-36,28)];
    head.text=@"Lock Screen Studio"; head.font=[UIFont systemFontOfSize:20 weight:UIFontWeightBold]; head.textColor=UIColor.labelColor; [self.card addSubview:head];
    UIButton *close=[UIButton buttonWithType:UIButtonTypeSystem]; close.frame=CGRectMake(w-48,12,32,32); [close setImage:[UIImage systemImageNamed:@"xmark.circle.fill"] forState:UIControlStateNormal]; [close addTarget:self action:@selector(close) forControlEvents:UIControlEventTouchUpInside]; [self.card addSubview:close];
    self.wallpaper=[[UIView alloc] initWithFrame:CGRectMake(18,54,w-36,285)];
    self.wallpaper.backgroundColor=[UIColor colorWithDynamicProvider:^UIColor *(UITraitCollection *t){return t.userInterfaceStyle==UIUserInterfaceStyleDark?[UIColor colorWithRed:0.12 green:0.18 blue:0.30 alpha:1]:[UIColor colorWithRed:0.36 green:0.53 blue:0.70 alpha:1];}];
    self.wallpaper.layer.cornerRadius=20; self.wallpaper.clipsToBounds=YES; [self.card addSubview:self.wallpaper];
    CAGradientLayer *g=[CAGradientLayer layer]; g.frame=self.wallpaper.bounds; g.colors=@[(id)[UIColor colorWithRed:0.055 green:0.075 blue:0.12 alpha:1].CGColor,(id)[UIColor colorWithRed:0.16 green:0.19 blue:0.27 alpha:1].CGColor,(id)[UIColor colorWithRed:0.28 green:0.22 blue:0.29 alpha:1].CGColor]; g.locations=@[@0.0,@0.56,@1.0]; [self.wallpaper.layer insertSublayer:g atIndex:0];
    self.date=[[FABLEDraggablePreviewItem alloc] initWithFrame:CGRectMake(24,24,w-84,22)]; NSDateFormatter *dateFormatter=[NSDateFormatter new]; dateFormatter.dateFormat=@"EEEE, MMMM d"; self.date.text=[dateFormatter stringFromDate:NSDate.date]; self.date.textAlignment=NSTextAlignmentCenter; self.date.font=[UIFont systemFontOfSize:12 weight:UIFontWeightMedium]; self.date.textColor=UIColor.whiteColor; [self.wallpaper addSubview:self.date];
    self.clock=[[FABLEDraggablePreviewItem alloc] initWithFrame:CGRectMake(12,54,w-60,105)]; NSDateFormatter *timeFormatter=[NSDateFormatter new]; timeFormatter.dateFormat=@"h:mm"; self.clock.text=[timeFormatter stringFromDate:NSDate.date]; self.clock.textAlignment=NSTextAlignmentCenter; self.clock.font=[UIFont systemFontOfSize:76 weight:UIFontWeightLight]; self.clock.textColor=UIColor.whiteColor; [self.wallpaper addSubview:self.clock];
    self.widget=[[FABLEDraggablePreviewItem alloc] initWithFrame:CGRectMake(24,154,w-84,34)]; self.widget.text=@"＋  Weather     Calendar     Battery"; self.widget.textAlignment=NSTextAlignmentCenter; self.widget.font=[UIFont systemFontOfSize:10 weight:UIFontWeightSemibold]; self.widget.textColor=UIColor.whiteColor; self.widget.backgroundColor=[UIColor colorWithWhite:1 alpha:0.15]; self.widget.layer.cornerRadius=14; self.widget.clipsToBounds=YES; [self.wallpaper addSubview:self.widget];
    self.notificationStack=[[FABLEGlassSurface alloc] initWithFrame:CGRectMake(18,196,w-72,78)]; self.notificationStack.cornerRadius=16; self.notificationStack.tintColor=[UIColor colorWithWhite:0.08 alpha:0.68]; self.notificationStack.highlightOpacity=0.10; [self.notificationStack applyMaterial]; [self.wallpaper addSubview:self.notificationStack];
    UIPanGestureRecognizer *notificationPan = [[UIPanGestureRecognizer alloc] initWithTarget:self action:@selector(dragNotificationStack:)];
    notificationPan.delegate=self;
    [self.notificationStack addGestureRecognizer:notificationPan];
    UIPinchGestureRecognizer *notificationPinch=[[UIPinchGestureRecognizer alloc]initWithTarget:self action:@selector(resizeNotificationStack:)];
    notificationPinch.delegate=self;
    [self.notificationStack addGestureRecognizer:notificationPinch];
    NSArray *noticeTitles=@[@"Messages",@"Calendar",@"FABLE Preview"];
    NSArray *noticeBodies=@[@"A new message notification",@"Your next event is coming up",@"Liquid Glass notification stack"];
    for (NSInteger i=0;i<3;i++) { UIView *row=[[UIView alloc] initWithFrame:CGRectMake(8,i*25+2,self.notificationStack.bounds.size.width-16,23)]; row.tag=600+i; UILabel *app=[[UILabel alloc] initWithFrame:CGRectMake(4,1,90,11)]; app.tag=1; app.text=noticeTitles[i]; app.font=[UIFont systemFontOfSize:8 weight:UIFontWeightBold]; app.textColor=UIColor.labelColor; [row addSubview:app]; UILabel *body=[[UILabel alloc] initWithFrame:CGRectMake(4,11,row.bounds.size.width-8,11)]; body.tag=2; body.text=noticeBodies[i]; body.font=[UIFont systemFontOfSize:8]; body.textColor=UIColor.secondaryLabelColor; [row addSubview:body]; [self.notificationStack addSubview:row]; }
    CGFloat y=354;
    UILabel *hint=[[UILabel alloc] initWithFrame:CGRectMake(18,y,w-36,18)]; hint.text=@"Drag clock, date and widgets. Pinch the notification stack to resize."; hint.font=[UIFont systemFontOfSize:10]; hint.textColor=UIColor.secondaryLabelColor; [self.card addSubview:hint]; y+=26;
    self.sizeSlider=[self slider:@"Clock size" min:48 max:92 val:76 y:y width:w]; y+=40;
    self.widthSlider=[self slider:@"Clock width" min:0.65 max:1.35 val:1 y:y width:w]; y+=46;
    self.heightSlider=[self slider:@"Clock height" min:0.65 max:1.35 val:1 y:y width:w]; y+=46;
    self.hueSlider=[self slider:@"Clock colour" min:0 max:1 val:0.58 y:y width:w]; y+=46;
    self.style=[[UISegmentedControl alloc] initWithItems:@[@"Classic",@"Glass",@"Bold"]]; self.style.frame=CGRectMake(18,y,w-36,30); [self.card addSubview:self.style]; [self.style addTarget:self action:@selector(updatePreview) forControlEvents:UIControlEventValueChanged]; y+=42;
    [self loadSavedValues];
    UIButton *save=[UIButton buttonWithType:UIButtonTypeSystem]; save.frame=CGRectMake(18,h-42,w-36,34); save.backgroundColor=[UIColor colorWithRed:0.12 green:0.48 blue:0.98 alpha:1]; save.layer.cornerRadius=14; [save setTitle:@"Save layout" forState:UIControlStateNormal]; [save setTitleColor:UIColor.whiteColor forState:UIControlStateNormal]; [save addTarget:self action:@selector(save) forControlEvents:UIControlEventTouchUpInside]; [self.card addSubview:save];
}
- (UISlider *)slider:(NSString *)name min:(float)min max:(float)max val:(float)val y:(CGFloat)y width:(CGFloat)w {
    UILabel *l=[[UILabel alloc] initWithFrame:CGRectMake(18,y,w-36,15)]; l.text=name; l.font=[UIFont systemFontOfSize:11 weight:UIFontWeightMedium]; l.textColor=UIColor.labelColor; [self.card addSubview:l];
    UISlider *s=[[UISlider alloc] initWithFrame:CGRectMake(14,y+14,w-28,25)]; s.minimumValue=min;s.maximumValue=max;s.value=val;[s addTarget:self action:@selector(updatePreview) forControlEvents:UIControlEventValueChanged];[self.card addSubview:s]; return s;
}
- (void)loadSavedValues {
    NSUserDefaults *d=[[NSUserDefaults alloc] initWithSuiteName:@"com.fable.ios27"];
    if ([d objectForKey:@"LockClockSize"]) self.sizeSlider.value=[d floatForKey:@"LockClockSize"];
    if ([d objectForKey:@"LockClockWidth"]) self.widthSlider.value=[d floatForKey:@"LockClockWidth"];
    if ([d objectForKey:@"LockClockHeight"]) self.heightSlider.value=[d floatForKey:@"LockClockHeight"];
    if ([d objectForKey:@"LockClockHue"]) self.hueSlider.value=[d floatForKey:@"LockClockHue"];
    if ([d objectForKey:@"LockClockStyle"]) self.style.selectedSegmentIndex=[d integerForKey:@"LockClockStyle"];
    NSArray *keys=@[@"LockDateFrame",@"LockClockFrame",@"LockWidgetFrame"];
    NSArray *items=@[self.date,self.clock,self.widget];
    for (NSInteger i=0;i<keys.count;i++) {
        NSString *value=[d stringForKey:keys[i]];
        FABLEDraggablePreviewItem *item=(FABLEDraggablePreviewItem *)items[i];
        if (value.length) {
            CGRect savedFrame=CGRectFromString(value);
            if (!CGRectIsEmpty(savedFrame) && !CGRectIsNull(savedFrame)) {
                CGFloat parentWidth=self.wallpaper.bounds.size.width;
                CGFloat parentHeight=self.wallpaper.bounds.size.height;
                savedFrame.size.width=MIN(parentWidth,MAX(MIN(80.0,parentWidth),savedFrame.size.width));
                savedFrame.size.height=MIN(parentHeight,MAX(MIN(20.0,parentHeight),savedFrame.size.height));
                savedFrame.origin.x=MIN(parentWidth-savedFrame.size.width,MAX(0.0,savedFrame.origin.x));
                savedFrame.origin.y=MIN(parentHeight-savedFrame.size.height,MAX(0.0,savedFrame.origin.y));
                item.frame=savedFrame;
            }
        }
    }
    NSString *notificationFrame=[d stringForKey:@"LockNotificationStackFrame"];
    if (notificationFrame.length) {
        CGRect saved=CGRectFromString(notificationFrame);
        if (!CGRectIsEmpty(saved) && !CGRectIsNull(saved)) {
            saved.size.width=MIN(self.wallpaper.bounds.size.width-12,MAX(132,saved.size.width));
            saved.size.height=MIN(self.wallpaper.bounds.size.height-12,MAX(58,saved.size.height));
            saved.origin.x=MIN(self.wallpaper.bounds.size.width-saved.size.width,MAX(0,saved.origin.x));
            saved.origin.y=MIN(self.wallpaper.bounds.size.height-saved.size.height,MAX(0,saved.origin.y));
            self.notificationStack.frame=saved;
        }
    }
    [self layoutNotificationRows];
    [self updatePreview];
}
- (void)layoutNotificationRows {
    CGFloat width=self.notificationStack.bounds.size.width;
    CGFloat height=self.notificationStack.bounds.size.height;
    CGFloat rowHeight=(height-4)/3.0;
    for(NSInteger i=0;i<3;i++){
        UIView *row=[self.notificationStack viewWithTag:600+i];
        if(!row) continue;
        row.frame=CGRectMake(8,2+i*rowHeight,width-16,rowHeight);
        UILabel *app=(UILabel *)[row viewWithTag:1];
        UILabel *body=(UILabel *)[row viewWithTag:2];
        app.frame=CGRectMake(4,1,row.bounds.size.width-8,MAX(9,rowHeight*0.42));
        body.frame=CGRectMake(4,rowHeight*0.43,row.bounds.size.width-8,MAX(9,rowHeight*0.48));
    }
}
- (BOOL)gestureRecognizer:(UIGestureRecognizer *)gestureRecognizer shouldRecognizeSimultaneouslyWithGestureRecognizer:(UIGestureRecognizer *)otherGestureRecognizer {
    BOOL stackGesture=(gestureRecognizer.view==self.notificationStack && (otherGestureRecognizer.view==self.notificationStack));
    return stackGesture && (([gestureRecognizer isKindOfClass:UIPanGestureRecognizer.class] && [otherGestureRecognizer isKindOfClass:UIPinchGestureRecognizer.class]) || ([gestureRecognizer isKindOfClass:UIPinchGestureRecognizer.class] && [otherGestureRecognizer isKindOfClass:UIPanGestureRecognizer.class]));
}
- (void)dragNotificationStack:(UIPanGestureRecognizer *)gesture {
    CGPoint delta=[gesture translationInView:self.wallpaper];
    CGPoint center=self.notificationStack.center;
    center.x=MIN(self.wallpaper.bounds.size.width-self.notificationStack.bounds.size.width/2,MAX(self.notificationStack.bounds.size.width/2,center.x+delta.x));
    center.y=MIN(self.wallpaper.bounds.size.height-self.notificationStack.bounds.size.height/2,MAX(self.notificationStack.bounds.size.height/2,center.y+delta.y));
    self.notificationStack.center=center;
    [gesture setTranslation:CGPointZero inView:self.wallpaper];
}
- (void)resizeNotificationStack:(UIPinchGestureRecognizer *)gesture {
    if (gesture.state!=UIGestureRecognizerStateBegan && gesture.state!=UIGestureRecognizerStateChanged) return;
    CGSize old=self.notificationStack.bounds.size;
    CGFloat width=MIN(self.wallpaper.bounds.size.width-12,MAX(132,old.width*gesture.scale));
    CGFloat height=MIN(self.wallpaper.bounds.size.height-12,MAX(58,old.height*gesture.scale));
    CGPoint center=self.notificationStack.center;
    self.notificationStack.bounds=CGRectMake(0,0,width,height);
    center.x=MIN(self.wallpaper.bounds.size.width-width/2,MAX(width/2,center.x));
    center.y=MIN(self.wallpaper.bounds.size.height-height/2,MAX(height/2,center.y));
    self.notificationStack.center=center;
    [self layoutNotificationRows];
    gesture.scale=1.0;
}
- (void)updatePreview {
    self.clock.font=[UIFont systemFontOfSize:self.sizeSlider.value weight:self.style.selectedSegmentIndex==2?UIFontWeightSemibold:UIFontWeightLight];
    self.clock.transform=CGAffineTransformMake(self.widthSlider.value,0,0,self.heightSlider.value,0,0);
    self.clock.textColor=[UIColor colorWithHue:self.hueSlider.value saturation:0.25 brightness:1 alpha:1];
    self.clock.layer.shadowColor=UIColor.blackColor.CGColor; self.clock.layer.shadowOpacity=self.style.selectedSegmentIndex==1?0.5:0; self.clock.layer.shadowRadius=12;
}
- (void)save {
    NSUserDefaults *d=[[NSUserDefaults alloc] initWithSuiteName:@"com.fable.ios27"];
    [d setFloat:self.sizeSlider.value forKey:@"LockClockSize"];[d setFloat:self.widthSlider.value forKey:@"LockClockWidth"];[d setFloat:self.heightSlider.value forKey:@"LockClockHeight"];[d setFloat:self.hueSlider.value forKey:@"LockClockHue"];[d setInteger:self.style.selectedSegmentIndex forKey:@"LockClockStyle"];[d setObject:NSStringFromCGRect(self.date.frame) forKey:@"LockDateFrame"];[d setObject:NSStringFromCGRect(self.clock.frame) forKey:@"LockClockFrame"];[d setObject:NSStringFromCGRect(self.widget.frame) forKey:@"LockWidgetFrame"];[d setObject:NSStringFromCGRect(self.notificationStack.frame) forKey:@"LockNotificationStackFrame"];[d synchronize];[[NSNotificationCenter defaultCenter] postNotificationName:@"com.fable.ios27.preferencesChanged" object:nil];[self close];
}
- (void)presentFromWindow:(UIWindow *)window { self.host=window; self.view.frame=window.bounds;[window addSubview:self.view];self.view.alpha=0;[UIView animateWithDuration:0.3 animations:^{self.view.alpha=1;}]; }
- (void)close {[UIView animateWithDuration:0.2 animations:^{self.view.alpha=0;} completion:^(BOOL f){[self.view removeFromSuperview];}];}
@end
