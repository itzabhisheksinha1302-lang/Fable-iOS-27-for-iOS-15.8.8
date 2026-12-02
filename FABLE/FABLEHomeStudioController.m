#import "FABLEHomeStudioController.h"
#import "FABLEGlassSurface.h"
@interface FABLEHomeStudioController ()
@property(nonatomic,strong)FABLEGlassSurface *panel;
@property(nonatomic,strong)UIView *preview;
@property(nonatomic,strong)UIView *wallpaperDimOverlay;
@property(nonatomic,strong)UIView *dock;
@property(nonatomic,strong)UISegmentedControl *icons;
@property(nonatomic,strong)UISwitch *labels;
@property(nonatomic,strong)UISwitch *largeIcons;
@property(nonatomic,strong)UISwitch *dimWallpaper;
@property(nonatomic,strong)UISwitch *glassWidgets;
@property(nonatomic,strong)UISwitch *glassLibrary;
@property(nonatomic,strong)UISwitch *glassDock;
@property(nonatomic,strong)UISlider *dimAmount;
@property(nonatomic,weak)UIWindow *host;
@end
@implementation FABLEHomeStudioController
+ (instancetype)shared {static id x;static dispatch_once_t once;dispatch_once(&once,^{x=[self new];});return x;}
- (void)loadView {
 self.view=[[UIView alloc]initWithFrame:UIScreen.mainScreen.bounds];self.view.overrideUserInterfaceStyle=UIUserInterfaceStyleDark;self.view.backgroundColor=[UIColor colorWithWhite:0 alpha:0.48];
 CGFloat w=MIN(350,self.view.bounds.size.width-24),h=MIN(620,self.view.bounds.size.height-24);
 self.panel=[[FABLEGlassSurface alloc]initWithFrame:CGRectMake((self.view.bounds.size.width-w)/2,(self.view.bounds.size.height-h)/2,w,h)];self.panel.cornerRadius=26;self.panel.tintColor=[UIColor colorWithWhite:0.08 alpha:0.78];self.panel.highlightOpacity=0.13;[self.panel applyMaterial];[self.view addSubview:self.panel];
 UILabel *title=[[UILabel alloc]initWithFrame:CGRectMake(18,14,w-60,28)];title.text=@"Home Screen Studio";title.font=[UIFont systemFontOfSize:20 weight:UIFontWeightBold];title.textColor=UIColor.labelColor;[self.panel addSubview:title];
 UIButton *close=[UIButton buttonWithType:UIButtonTypeSystem];close.frame=CGRectMake(w-48,12,32,32);[close setImage:[UIImage systemImageNamed:@"xmark.circle.fill"] forState:UIControlStateNormal];[close addTarget:self action:@selector(close) forControlEvents:UIControlEventTouchUpInside];[self.panel addSubview:close];
 self.preview=[[UIView alloc]initWithFrame:CGRectMake(18,54,w-36,190)];self.preview.layer.cornerRadius=20;self.preview.clipsToBounds=YES;self.preview.backgroundColor=[UIColor colorWithRed:0.27 green:0.40 blue:0.62 alpha:1];[self.panel addSubview:self.preview];
 CAGradientLayer *bg=[CAGradientLayer layer];bg.frame=self.preview.bounds;bg.colors=@[(id)[UIColor colorWithRed:0.075 green:0.105 blue:0.16 alpha:1].CGColor,(id)[UIColor colorWithRed:0.19 green:0.22 blue:0.31 alpha:1].CGColor,(id)[UIColor colorWithRed:0.25 green:0.20 blue:0.30 alpha:1].CGColor];bg.locations=@[@0.0,@0.58,@1.0];[self.preview.layer insertSublayer:bg atIndex:0];
 self.wallpaperDimOverlay=[[UIView alloc]initWithFrame:self.preview.bounds];self.wallpaperDimOverlay.backgroundColor=UIColor.blackColor;self.wallpaperDimOverlay.alpha=0;self.wallpaperDimOverlay.userInteractionEnabled=NO;self.wallpaperDimOverlay.autoresizingMask=UIViewAutoresizingFlexibleWidth|UIViewAutoresizingFlexibleHeight;[self.preview addSubview:self.wallpaperDimOverlay];
 NSArray *symbols=@[@"message.fill",@"calendar",@"photo.fill",@"camera.fill",@"music.note",@"gearshape.fill",@"map.fill",@"cloud.fill"];
 for(int i=0;i<8;i++){CGFloat x=24+(i%4)*65,y=22+(i/4)*72;UIView *icon=[[UIView alloc]initWithFrame:CGRectMake(x,y,46,46)];icon.backgroundColor=[UIColor colorWithWhite:1 alpha:0.92];icon.layer.cornerRadius=12;icon.tag=800+i;UIImageView *iv=[[UIImageView alloc]initWithImage:[UIImage systemImageNamed:symbols[i]]];iv.frame=CGRectMake(10,10,26,26);iv.tintColor=[UIColor systemBlueColor];iv.tag=900+i;[icon addSubview:iv];[self.preview addSubview:icon];UILabel *name=[[UILabel alloc]initWithFrame:CGRectMake(x-5,y+47,56,13)];name.text=@[@"Messages",@"Calendar",@"Photos",@"Camera",@"Music",@"Settings",@"Maps",@"Weather"][i];name.font=[UIFont systemFontOfSize:8];name.textAlignment=NSTextAlignmentCenter;name.textColor=UIColor.whiteColor;name.tag=910;[self.preview addSubview:name];}
 self.dock=[[UIView alloc]initWithFrame:CGRectMake(12,156,w-60,26)];self.dock.backgroundColor=[UIColor colorWithWhite:1 alpha:0.22];self.dock.layer.cornerRadius=15;[self.preview addSubview:self.dock];
 CGFloat y=260;
 self.icons=[[UISegmentedControl alloc]initWithItems:@[@"Normal",@"Tinted",@"Glass",@"Dark"]];self.icons.frame=CGRectMake(18,y,w-36,32);[self.icons addTarget:self action:@selector(updatePreview) forControlEvents:UIControlEventValueChanged];[self.panel addSubview:self.icons];y+=42;
 self.largeIcons=[self addSwitch:@"Large icons" y:&y width:w];
 self.labels=[self addSwitch:@"Hide icon labels" y:&y width:w];
 self.dimWallpaper=[self addSwitch:@"Dim wallpaper" y:&y width:w];
 self.glassWidgets=[self addSwitch:@"Liquid Glass widgets" y:&y width:w];
 self.glassLibrary=[self addSwitch:@"Liquid Glass App Library" y:&y width:w];
 self.glassDock=[self addSwitch:@"Liquid Glass dock" y:&y width:w];
 UILabel *dim=[[UILabel alloc]initWithFrame:CGRectMake(18,y,w-36,16)];dim.text=@"Wallpaper dim level";dim.font=[UIFont systemFontOfSize:11];dim.textColor=UIColor.labelColor;[self.panel addSubview:dim];y+=18;
 self.dimAmount=[[UISlider alloc]initWithFrame:CGRectMake(14,y,w-28,26)];self.dimAmount.minimumValue=0;self.dimAmount.maximumValue=0.7;self.dimAmount.value=0.18;[self.dimAmount addTarget:self action:@selector(updatePreview) forControlEvents:UIControlEventValueChanged];[self.panel addSubview:self.dimAmount];y+=38;
 UIButton *save=[UIButton buttonWithType:UIButtonTypeSystem];save.frame=CGRectMake(18,h-48,w-36,36);save.backgroundColor=[UIColor colorWithRed:0.12 green:0.48 blue:0.98 alpha:1];save.layer.cornerRadius=14;[save setTitle:@"Save Home Screen settings" forState:UIControlStateNormal];[save setTitleColor:UIColor.whiteColor forState:UIControlStateNormal];[save addTarget:self action:@selector(save) forControlEvents:UIControlEventTouchUpInside];[self.panel addSubview:save];
 [self loadSaved];[self updatePreview];
}
- (UISwitch *)addSwitch:(NSString *)title y:(CGFloat *)y width:(CGFloat)w {
 UILabel *label=[[UILabel alloc]initWithFrame:CGRectMake(20,*y,w-90,28)];label.text=title;label.font=[UIFont systemFontOfSize:12 weight:UIFontWeightMedium];label.textColor=UIColor.labelColor;[self.panel addSubview:label];
 UISwitch *toggle=[[UISwitch alloc]initWithFrame:CGRectMake(w-76,*y-2,48,30)];[toggle addTarget:self action:@selector(updatePreview) forControlEvents:UIControlEventValueChanged];[self.panel addSubview:toggle];*y+=34;return toggle;
}
- (void)loadSaved {NSUserDefaults *d=[[NSUserDefaults alloc]initWithSuiteName:@"com.fable.ios27"];self.icons.selectedSegmentIndex=[d objectForKey:@"HomeIconStyle"]?[d integerForKey:@"HomeIconStyle"]:2;self.largeIcons.on=[d boolForKey:@"HomeLargeIcons"];self.labels.on=[d boolForKey:@"HomeHideLabels"];self.dimWallpaper.on=[d boolForKey:@"HomeDimWallpaper"];self.glassWidgets.on=[d boolForKey:@"HomeGlassWidgets"];self.glassLibrary.on=[d boolForKey:@"HomeGlassLibrary"];self.glassDock.on=[d objectForKey:@"HomeGlassDock"]?[d boolForKey:@"HomeGlassDock"]:YES;self.dimAmount.value=[d objectForKey:@"HomeDimAmount"]?[d floatForKey:@"HomeDimAmount"]:0.18;}
- (void)updatePreview {
 CGFloat dim=self.dimWallpaper.on?self.dimAmount.value:0;self.preview.alpha=1.0;self.wallpaperDimOverlay.alpha=dim;
 CGFloat scale=self.largeIcons.on?1.12:1.0;
 for(UIView *v in self.preview.subviews){
  if(v.tag==910)v.hidden=self.labels.on;
  if(v.tag>=800 && v.tag<808){
   v.transform=CGAffineTransformMakeScale(scale,scale);
   UIImageView *iv=(UIImageView *)[v viewWithTag:900+(v.tag-800)];
   NSInteger style=self.icons.selectedSegmentIndex;
   v.layer.borderWidth=style==2?0.45:(style==3?0.35:0);
   v.layer.borderColor=[UIColor colorWithWhite:1 alpha:0.24].CGColor;
   v.backgroundColor=style==0?[UIColor colorWithWhite:1 alpha:0.82]:(style==1?[UIColor colorWithRed:0.22 green:0.46 blue:0.82 alpha:0.30]:(style==2?[UIColor colorWithWhite:1 alpha:0.075]:[UIColor colorWithWhite:0.015 alpha:0.68]));
   iv.tintColor=(style==1||style==3)?UIColor.whiteColor:UIColor.systemBlueColor;
  }
 }
 self.dock.backgroundColor=[UIColor colorWithWhite:1 alpha:self.glassDock.on?0.22:0.10];self.dock.layer.borderWidth=self.glassDock.on?0.55:0;self.dock.layer.borderColor=[UIColor colorWithWhite:1 alpha:0.20].CGColor;
}
- (void)save {NSUserDefaults *d=[[NSUserDefaults alloc]initWithSuiteName:@"com.fable.ios27"];[d setInteger:self.icons.selectedSegmentIndex forKey:@"HomeIconStyle"];[d setBool:self.largeIcons.on forKey:@"HomeLargeIcons"];[d setBool:self.labels.on forKey:@"HomeHideLabels"];[d setBool:self.dimWallpaper.on forKey:@"HomeDimWallpaper"];[d setBool:self.glassWidgets.on forKey:@"HomeGlassWidgets"];[d setBool:self.glassLibrary.on forKey:@"HomeGlassLibrary"];[d setBool:self.glassDock.on forKey:@"HomeGlassDock"];[d setFloat:self.dimAmount.value forKey:@"HomeDimAmount"];[d synchronize];[[NSNotificationCenter defaultCenter] postNotificationName:@"com.fable.ios27.preferencesChanged" object:nil];[self close];}
- (void)presentFromWindow:(UIWindow *)window {self.host=window;self.view.frame=window.bounds;[window addSubview:self.view];self.view.alpha=0;[UIView animateWithDuration:0.3 animations:^{self.view.alpha=1;}];}
- (void)close {[UIView animateWithDuration:0.2 animations:^{self.view.alpha=0;} completion:^(BOOL f){[self.view removeFromSuperview];}];}
@end
