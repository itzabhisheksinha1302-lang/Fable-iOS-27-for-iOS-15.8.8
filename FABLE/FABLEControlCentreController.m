#import "FABLEControlCentreController.h"
#import "FABLEGlassSurface.h"
#import <AVFoundation/AVFoundation.h>
#import <MediaPlayer/MediaPlayer.h>
#import "FABLEDIslandController.h"
@interface FABLEControlCentreController ()
@property(nonatomic,strong)FABLEGlassSurface *panel;
@property(nonatomic,strong)UIScrollView *pages;
@property(nonatomic,strong)UIPageControl *pageControl;
@property(nonatomic,weak)UIWindow *host;
@property(nonatomic)NSInteger pageCount;
@end
@implementation FABLEControlCentreController
+ (instancetype)shared {static id x;static dispatch_once_t once;dispatch_once(&once,^{x=[self new];});return x;}
- (void)loadView {
 self.view=[[UIView alloc]initWithFrame:UIScreen.mainScreen.bounds];self.view.backgroundColor=[UIColor colorWithWhite:0 alpha:0.42];
 CGFloat w=MIN(350,self.view.bounds.size.width-24),h=MIN(570,self.view.bounds.size.height-50);
 self.panel=[[FABLEGlassSurface alloc]initWithFrame:CGRectMake((self.view.bounds.size.width-w)/2,(self.view.bounds.size.height-h)/2,w,h)];self.panel.cornerRadius=30;self.panel.tintColor=[UIColor colorWithWhite:0.94 alpha:0.22];[self.panel applyMaterial];[self.view addSubview:self.panel];
 UILabel *title=[[UILabel alloc]initWithFrame:CGRectMake(20,16,w-40,28)];title.text=@"Control Centre";title.font=[UIFont systemFontOfSize:21 weight:UIFontWeightBold];title.textColor=UIColor.labelColor;[self.panel addSubview:title];
 self.pages=[[UIScrollView alloc]initWithFrame:CGRectMake(12,56,w-24,h-128)];self.pages.pagingEnabled=YES;self.pages.showsHorizontalScrollIndicator=NO;[self.panel addSubview:self.pages];
 NSUserDefaults *pagePrefs=[[NSUserDefaults alloc]initWithSuiteName:@"com.fable.ios27"];NSInteger savedPageCount=[pagePrefs integerForKey:@"ControlCentrePageCount"];if(savedPageCount<2)savedPageCount=2;if(savedPageCount>5)savedPageCount=5;
 NSArray *symbols=@[@"wifi",@"antenna.radiowaves.left.and.right",@"airplane",@"bluetooth",@"flashlight.on.fill",@"timer",@"moon.fill",@"camera.fill",@"screen.mirroring",@"bell.slash.fill",@"sun.max.fill",@"speaker.wave.2.fill"];
 NSArray *names=@[@"Wi-Fi",@"Cellular",@"Airplane",@"Bluetooth",@"Torch",@"Timer",@"Focus",@"Camera",@"Mirror",@"Silent",@"Brightness",@"Volume"];
 for(int page=0;page<2;page++){
  UIView *p=[[UIView alloc]initWithFrame:CGRectMake(page*(w-24),0,w-24,h-128)];[self.pages addSubview:p];
  for(int j=0;j<6;j++){int idx=page*6+j;CGFloat bw=(w-48)/2.0,bh=76,x=8+(j%2)*(bw+8),y=8+(j/2)*84;
   FABLEGlassSurface *tile=[[FABLEGlassSurface alloc]initWithFrame:CGRectMake(x,y,bw,bh)];tile.cornerRadius=20;tile.tintColor=[UIColor colorWithWhite:1 alpha:0.16];[tile applyMaterial];[p addSubview:tile]; tile.tag=1200+idx;
   UIImageView *iv=[[UIImageView alloc]initWithImage:[UIImage systemImageNamed:symbols[idx]]];iv.frame=CGRectMake(14,12,22,22);iv.tintColor=[UIColor systemBlueColor];iv.tag=1300+idx;[tile addSubview:iv];
   UILabel *l=[[UILabel alloc]initWithFrame:CGRectMake(14,40,bw-22,18)];l.text=names[idx];l.font=[UIFont systemFontOfSize:12 weight:UIFontWeightSemibold];l.textColor=UIColor.labelColor;[tile addSubview:l];
   if (idx == 10) {
    UISlider *slider=[[UISlider alloc]initWithFrame:CGRectMake(12,59,bw-24,14)];slider.minimumValue=0;slider.maximumValue=1;slider.value=UIScreen.mainScreen.brightness;slider.tag=idx;[slider addTarget:self action:@selector(changeBrightness:) forControlEvents:UIControlEventValueChanged];[tile addSubview:slider];
   } else if (idx == 11) {
    MPVolumeView *volume=[[MPVolumeView alloc]initWithFrame:CGRectMake(8,57,bw-16,20)];[tile addSubview:volume];
   } else {
    UIButton *tap=[UIButton buttonWithType:UIButtonTypeCustom]; tap.frame=tile.bounds; tap.tag=idx; tap.backgroundColor=UIColor.clearColor; [tap addTarget:self action:@selector(togglePreviewTile:) forControlEvents:UIControlEventTouchUpInside]; [tile addSubview:tap];
   }
   NSUserDefaults *prefs=[[NSUserDefaults alloc] initWithSuiteName:@"com.fable.ios27"]; BOOL active=[prefs boolForKey:[NSString stringWithFormat:@"ControlTile_%d",idx]]; if(active){tile.tintColor=[UIColor colorWithRed:0.15 green:0.45 blue:0.95 alpha:0.28];[tile applyMaterial];iv.tintColor=UIColor.systemBlueColor;}
  }
 }
 for(NSInteger page=2;page<savedPageCount;page++){UIView *extra=[[UIView alloc]initWithFrame:CGRectMake(page*(w-24),0,w-24,h-128)];[self.pages addSubview:extra];UILabel *hint=[[UILabel alloc]initWithFrame:CGRectMake(12,30,w-48,60)];hint.text=@"Your extra control page";hint.textAlignment=NSTextAlignmentCenter;hint.textColor=UIColor.secondaryLabelColor;[extra addSubview:hint];}
 self.pages.contentSize=CGSizeMake((w-24)*savedPageCount,h-128);self.pageCount=savedPageCount;
 self.pageControl=[[UIPageControl alloc]initWithFrame:CGRectMake(70,h-72,w-140,22)];self.pageControl.numberOfPages=savedPageCount;[self.panel addSubview:self.pageControl];[self.pages addObserver:self forKeyPath:@"contentOffset" options:NSKeyValueObservingOptionNew context:nil];
 UIButton *add=[UIButton buttonWithType:UIButtonTypeSystem];add.frame=CGRectMake(16,h-44,w/2-22,32);[add setTitle:@"＋ Add page" forState:UIControlStateNormal];[add addTarget:self action:@selector(addPage) forControlEvents:UIControlEventTouchUpInside];[self.panel addSubview:add];
 UIButton *close=[UIButton buttonWithType:UIButtonTypeSystem];close.frame=CGRectMake(w/2,h-44,w/2-18,32);[close setTitle:@"Done" forState:UIControlStateNormal];[close addTarget:self action:@selector(close) forControlEvents:UIControlEventTouchUpInside];[self.panel addSubview:close];
}
- (void)changeBrightness:(UISlider *)sender { UIScreen.mainScreen.brightness = sender.value; }
- (void)presentTimerSetup {
    UIAlertController *alert=[UIAlertController alertControllerWithTitle:@"FABLE Timer" message:@"Enter a countdown in seconds (up to 24 hours)." preferredStyle:UIAlertControllerStyleAlert];
    [alert addTextFieldWithConfigurationHandler:^(UITextField *field){field.placeholder=@"300 seconds";field.text=@"300";field.keyboardType=UIKeyboardTypeNumberPad;}];
    [alert addAction:[UIAlertAction actionWithTitle:@"Cancel" style:UIAlertActionStyleCancel handler:nil]];
    [alert addAction:[UIAlertAction actionWithTitle:@"Cancel Active Timer" style:UIAlertActionStyleDestructive handler:^(UIAlertAction *action){[[FABLEDIslandController shared] cancelCountdown];}]];
    [alert addAction:[UIAlertAction actionWithTitle:@"Start" style:UIAlertActionStyleDefault handler:^(UIAlertAction *action){NSInteger seconds=[alert.textFields.firstObject.text integerValue];if(seconds>0)[[FABLEDIslandController shared] startCountdownForSeconds:MIN(seconds,86400)];}]];
    [self.host.rootViewController presentViewController:alert animated:YES completion:nil];
}
- (void)togglePreviewTile:(UIButton *)sender {
    NSInteger index=sender.tag;
    if(index==5){[self presentTimerSetup];return;}
    NSUserDefaults *prefs=[[NSUserDefaults alloc] initWithSuiteName:@"com.fable.ios27"];
    NSString *key=[NSString stringWithFormat:@"ControlTile_%ld",(long)index];
    BOOL active=![prefs boolForKey:key];
    if (index == 4) {
        AVCaptureDevice *device = [AVCaptureDevice defaultDeviceWithMediaType:AVMediaTypeVideo];
        if (!device.hasTorch) return;
        NSError *torchError = nil;
        if ([device lockForConfiguration:&torchError]) {
            device.torchMode = active ? AVCaptureTorchModeOn : AVCaptureTorchModeOff;
            [device unlockForConfiguration];
            active = device.torchActive;
        } else { return; }
    }
    [prefs setBool:active forKey:key]; [prefs synchronize];
    FABLEGlassSurface *tile=(FABLEGlassSurface *)[self.pages viewWithTag:1200+index];
    if(tile){tile.tintColor=active?[UIColor colorWithRed:0.15 green:0.45 blue:0.95 alpha:0.28]:[UIColor colorWithWhite:1 alpha:0.16];[tile applyMaterial];UIImageView *icon=(UIImageView *)[tile viewWithTag:1300+index];icon.tintColor=active?UIColor.systemBlueColor:UIColor.secondaryLabelColor;}
}
- (void)observeValueForKeyPath:(NSString *)keyPath ofObject:(id)object change:(NSDictionary *)change context:(void *)context {if(object==self.pages){CGFloat page=self.pages.contentOffset.x/MAX(1,self.pages.bounds.size.width);self.pageControl.currentPage=(NSInteger)round(page);}}
- (void)addPage {if(self.pageCount>=5)return;CGFloat w=self.pages.bounds.size.width;UIView *p=[[UIView alloc]initWithFrame:CGRectMake(self.pageCount*w,0,w,self.pages.bounds.size.height)];[self.pages addSubview:p];UILabel *hint=[[UILabel alloc]initWithFrame:CGRectMake(12,30,w-24,60)];hint.text=@"New control page\nAdd your preferred controls here.";hint.textAlignment=NSTextAlignmentCenter;hint.numberOfLines=2;hint.textColor=UIColor.secondaryLabelColor;[p addSubview:hint];self.pageCount++;[[[NSUserDefaults alloc]initWithSuiteName:@"com.fable.ios27"] setInteger:self.pageCount forKey:@"ControlCentrePageCount"];self.pages.contentSize=CGSizeMake(w*self.pageCount,self.pages.bounds.size.height);self.pageControl.numberOfPages=self.pageCount;[self.pages setContentOffset:CGPointMake((self.pageCount-1)*w,0) animated:YES];}
- (void)presentFromWindow:(UIWindow *)window {self.host=window;self.view.frame=window.bounds;[window addSubview:self.view];self.view.alpha=0;[UIView animateWithDuration:0.28 animations:^{self.view.alpha=1;}];}
- (void)close {[UIView animateWithDuration:0.2 animations:^{self.view.alpha=0;} completion:^(BOOL f){[self.view removeFromSuperview];}];}
- (void)dealloc { @try{[self.pages removeObserver:self forKeyPath:@"contentOffset"];}@catch(NSException *e){} }
@end
