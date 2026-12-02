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
- (void)configureCustomPage:(UIView *)page pageIndex:(NSInteger)pageIndex;
- (void)buildCustomControl:(NSInteger)type shape:(NSInteger)shape slot:(NSInteger)slot page:(UIView *)page;
- (void)addCustomControlFromButton:(UIButton *)sender;
- (void)manageCustomControls:(UIButton *)sender;
- (void)performCustomControl:(UIButton *)sender;
- (void)presentTimerSetup;
@end
@implementation FABLEControlCentreController
+ (instancetype)shared {static id x;static dispatch_once_t once;dispatch_once(&once,^{x=[self new];});return x;}
- (void)loadView {
 self.view=[[UIView alloc]initWithFrame:UIScreen.mainScreen.bounds];self.view.overrideUserInterfaceStyle=UIUserInterfaceStyleDark;self.view.backgroundColor=[UIColor colorWithWhite:0 alpha:0.48];
 CGFloat w=MIN(350,self.view.bounds.size.width-24),h=MIN(570,self.view.bounds.size.height-50);
 self.panel=[[FABLEGlassSurface alloc]initWithFrame:CGRectMake((self.view.bounds.size.width-w)/2,(self.view.bounds.size.height-h)/2,w,h)];self.panel.cornerRadius=26;self.panel.tintColor=[UIColor colorWithWhite:0.055 alpha:0.88];self.panel.highlightOpacity=0.12;[self.panel applyMaterial];[self.view addSubview:self.panel];
 UILabel *title=[[UILabel alloc]initWithFrame:CGRectMake(20,16,w-40,28)];title.text=@"Control Centre";title.font=[UIFont systemFontOfSize:20 weight:UIFontWeightSemibold];title.textColor=UIColor.labelColor;[self.panel addSubview:title];
 self.pages=[[UIScrollView alloc]initWithFrame:CGRectMake(12,56,w-24,h-128)];self.pages.pagingEnabled=YES;self.pages.showsHorizontalScrollIndicator=NO;[self.panel addSubview:self.pages];
 NSUserDefaults *pagePrefs=[[NSUserDefaults alloc]initWithSuiteName:@"com.fable.ios27"];NSInteger savedPageCount=[pagePrefs integerForKey:@"ControlCentrePageCount"];if(savedPageCount<2)savedPageCount=2;if(savedPageCount>5)savedPageCount=5;
 NSArray *symbols=@[@"wifi",@"antenna.radiowaves.left.and.right",@"airplane",@"bluetooth",@"flashlight.on.fill",@"timer",@"moon.fill",@"camera.fill",@"screen.mirroring",@"bell.slash.fill",@"sun.max.fill",@"speaker.wave.2.fill"];
 NSArray *names=@[@"Wi-Fi",@"Cellular",@"Airplane",@"Bluetooth",@"Torch",@"Timer",@"Focus",@"Camera",@"Mirror",@"Silent",@"Brightness",@"Volume"];
 for(int page=0;page<2;page++){
  UIView *p=[[UIView alloc]initWithFrame:CGRectMake(page*(w-24),0,w-24,h-128)];[self.pages addSubview:p];
  for(int j=0;j<6;j++){int idx=page*6+j;CGFloat bw=(w-48)/2.0,bh=76,x=8+(j%2)*(bw+8),y=8+(j/2)*84;
   FABLEGlassSurface *tile=[[FABLEGlassSurface alloc]initWithFrame:CGRectMake(x,y,bw,bh)];tile.cornerRadius=18;tile.tintColor=[UIColor colorWithWhite:0.09 alpha:0.78];tile.highlightOpacity=0.12;tile.layer.borderWidth=0.5;tile.layer.borderColor=[UIColor colorWithWhite:1 alpha:0.14].CGColor;[tile applyMaterial];[p addSubview:tile]; tile.tag=1200+idx;
   UIImageView *iv=[[UIImageView alloc]initWithImage:[UIImage systemImageNamed:symbols[idx]]];iv.frame=CGRectMake(14,12,22,22);iv.tintColor=[UIColor colorWithWhite:1 alpha:0.72];iv.tag=1300+idx;[tile addSubview:iv];
   UILabel *l=[[UILabel alloc]initWithFrame:CGRectMake(14,40,bw-22,18)];l.text=names[idx];l.font=[UIFont systemFontOfSize:12 weight:UIFontWeightSemibold];l.textColor=UIColor.labelColor;[tile addSubview:l];
   if (idx==0 || idx==1 || idx==2 || idx==3 || idx==6 || idx==7 || idx==8 || idx==9) {
    UILabel *hint=[[UILabel alloc]initWithFrame:CGRectMake(14,58,bw-22,12)];
    hint.text=(idx==7?@"Open Camera":@"Open system control");
    hint.font=[UIFont systemFontOfSize:8.5 weight:UIFontWeightMedium];
    hint.textColor=UIColor.secondaryLabelColor;
    [tile addSubview:hint];
   }
   if (idx == 10) {
    UISlider *slider=[[UISlider alloc]initWithFrame:CGRectMake(12,59,bw-24,14)];slider.minimumValue=0;slider.maximumValue=1;slider.value=UIScreen.mainScreen.brightness;slider.tag=idx;[slider addTarget:self action:@selector(changeBrightness:) forControlEvents:UIControlEventValueChanged];[tile addSubview:slider];
   } else if (idx == 11) {
    MPVolumeView *volume=[[MPVolumeView alloc]initWithFrame:CGRectMake(8,57,bw-16,20)];[tile addSubview:volume];
   } else {
    UIButton *tap=[UIButton buttonWithType:UIButtonTypeCustom]; tap.frame=tile.bounds; tap.tag=idx; tap.backgroundColor=UIColor.clearColor; [tap addTarget:self action:@selector(togglePreviewTile:) forControlEvents:UIControlEventTouchUpInside]; [tile addSubview:tap];
   }
   BOOL active=NO;
   if (idx==4) { AVCaptureDevice *torch=[AVCaptureDevice defaultDeviceWithMediaType:AVMediaTypeVideo]; active=torch.hasTorch && torch.torchActive; }
   if(active){tile.tintColor=[UIColor colorWithRed:0.16 green:0.38 blue:0.78 alpha:0.20];[tile applyMaterial];iv.tintColor=UIColor.systemBlueColor;}
  }
 }
 for(NSInteger page=2;page<savedPageCount;page++){UIView *extra=[[UIView alloc]initWithFrame:CGRectMake(page*(w-24),0,w-24,h-128)];[self.pages addSubview:extra];[self configureCustomPage:extra pageIndex:page];}
 self.pages.contentSize=CGSizeMake((w-24)*savedPageCount,h-128);self.pageCount=savedPageCount;
 self.pageControl=[[UIPageControl alloc]initWithFrame:CGRectMake(70,h-72,w-140,22)];self.pageControl.numberOfPages=savedPageCount;[self.panel addSubview:self.pageControl];[self.pages addObserver:self forKeyPath:@"contentOffset" options:NSKeyValueObservingOptionNew context:nil];
 UIButton *add=[UIButton buttonWithType:UIButtonTypeSystem];add.frame=CGRectMake(16,h-44,w/2-22,32);[add setTitle:@"＋ Add page" forState:UIControlStateNormal];[add addTarget:self action:@selector(addPage) forControlEvents:UIControlEventTouchUpInside];[self.panel addSubview:add];
 UIButton *close=[UIButton buttonWithType:UIButtonTypeSystem];close.frame=CGRectMake(w/2,h-44,w/2-18,32);[close setTitle:@"Done" forState:UIControlStateNormal];[close addTarget:self action:@selector(close) forControlEvents:UIControlEventTouchUpInside];[self.panel addSubview:close];
}

- (void)configureCustomPage:(UIView *)page pageIndex:(NSInteger)pageIndex {
    page.tag=2000+pageIndex;
    NSString *key=[NSString stringWithFormat:@"CustomControls_%ld",(long)pageIndex];
    NSArray *saved=[[[NSUserDefaults alloc]initWithSuiteName:@"com.fable.ios27"] arrayForKey:key] ?: @[];
    // Pack controls by rows so a full-width tile never overlaps a small tile.
    NSInteger gridSlot=0;
    for(id item in saved){
        NSInteger type=[item isKindOfClass:NSDictionary.class]?[item[@"type"] integerValue]:[item integerValue];
        NSInteger shape=[item isKindOfClass:NSDictionary.class]?[item[@"shape"] integerValue]:0;
        BOOL fullWidth=(shape==0 || type>=2);
        if(fullWidth && gridSlot%2!=0) gridSlot++;
        [self buildCustomControl:type shape:shape slot:gridSlot page:page];
        gridSlot += fullWidth?2:1;
    }
    UIButton *add=[UIButton buttonWithType:UIButtonTypeSystem];
    add.frame=CGRectMake(12,page.bounds.size.height-48,(page.bounds.size.width-36)/2.0,36);
    [add setTitle:@"＋ Add control" forState:UIControlStateNormal];
    add.tag=pageIndex;
    [add addTarget:self action:@selector(addCustomControlFromButton:) forControlEvents:UIControlEventTouchUpInside];
    [page addSubview:add];

    UIButton *manage=[UIButton buttonWithType:UIButtonTypeSystem];
    manage.frame=CGRectMake(page.bounds.size.width/2.0+6,page.bounds.size.height-48,(page.bounds.size.width-36)/2.0,36);
    [manage setTitle:@"Manage" forState:UIControlStateNormal];
    manage.tag=pageIndex;
    [manage addTarget:self action:@selector(manageCustomControls:) forControlEvents:UIControlEventTouchUpInside];
    [page addSubview:manage];
}
- (void)manageCustomControls:(UIButton *)sender {
    NSInteger pageIndex=sender.tag;
    NSString *key=[NSString stringWithFormat:@"CustomControls_%ld",(long)pageIndex];
    NSUserDefaults *prefs=[[NSUserDefaults alloc]initWithSuiteName:@"com.fable.ios27"];
    NSMutableArray *saved=[[prefs arrayForKey:key] mutableCopy] ?: [NSMutableArray array];
    if(saved.count==0) {
        UIAlertController *empty=[UIAlertController alertControllerWithTitle:@"No custom controls" message:@"Add Torch, Timer, Brightness or Volume to this page first." preferredStyle:UIAlertControllerStyleAlert];
        [empty addAction:[UIAlertAction actionWithTitle:@"OK" style:UIAlertActionStyleDefault handler:nil]];
        [self.host.rootViewController presentViewController:empty animated:YES completion:nil];
        return;
    }
    UIAlertController *manager=[UIAlertController alertControllerWithTitle:@"Manage controls" message:@"Choose a control to remove from this page." preferredStyle:UIAlertControllerStyleActionSheet];
    NSArray *names=@[@"Torch",@"Timer",@"Brightness",@"Volume"];
    for(NSUInteger index=0;index<saved.count;index++) {
        id item=saved[index];
        NSInteger type=[item isKindOfClass:NSDictionary.class]?[item[@"type"] integerValue]:[item integerValue];
        NSInteger shape=[item isKindOfClass:NSDictionary.class]?[item[@"shape"] integerValue]:0;
        NSString *shapeName=shape==1?@"Circle":(shape==2?@"Square":@"Rectangle");
        NSString *name=[NSString stringWithFormat:@"Remove %@ · %@",names[MIN(MAX(type,0),3)],shapeName];
        [manager addAction:[UIAlertAction actionWithTitle:name style:UIAlertActionStyleDestructive handler:^(UIAlertAction *action) {
            [saved removeObjectAtIndex:index];
            [prefs setObject:saved forKey:key];
            UIView *page=[self.pages viewWithTag:2000+pageIndex];
            [page.subviews makeObjectsPerformSelector:@selector(removeFromSuperview)];
            [self configureCustomPage:page pageIndex:pageIndex];
        }]];
    }
    [manager addAction:[UIAlertAction actionWithTitle:@"Done" style:UIAlertActionStyleCancel handler:nil]];
    manager.popoverPresentationController.sourceView=sender;
    manager.popoverPresentationController.sourceRect=sender.bounds;
    [self.host.rootViewController presentViewController:manager animated:YES completion:nil];
}
- (void)buildCustomControl:(NSInteger)type shape:(NSInteger)shape slot:(NSInteger)slot page:(UIView *)page {
    if(slot>=6 || type<0 || type>3) return;
    if(type>=2) shape=0;
    NSArray *symbols=@[@"flashlight.on.fill",@"timer",@"sun.max.fill",@"speaker.wave.2.fill"];
    NSArray *names=@[@"Torch",@"Timer",@"Brightness",@"Volume"];
    CGFloat bw=(page.bounds.size.width-24)/2.0;
    CGFloat tileWidth=shape==0?page.bounds.size.width-16:72;
    CGFloat tileHeight=shape==1?72:76;
    CGFloat x=shape==0?8:8+(slot%2)*(bw+8),y=8+(slot/2)*84;
    FABLEGlassSurface *tile=[[FABLEGlassSurface alloc]initWithFrame:CGRectMake(x,y,tileWidth,tileHeight)];
    tile.cornerRadius=shape==1?36:(shape==2?17:18);tile.tintColor=[UIColor colorWithWhite:0.09 alpha:0.78];tile.highlightOpacity=0.12;tile.layer.borderWidth=0.5;tile.layer.borderColor=[UIColor colorWithWhite:1 alpha:0.14].CGColor;[tile applyMaterial];[page addSubview:tile];
    UIImageView *icon=[[UIImageView alloc]initWithImage:[UIImage systemImageNamed:symbols[type]]];
    icon.frame=CGRectMake(shape==0?14:tileWidth/2-11,shape==0?12:7,22,22);icon.tintColor=[UIColor colorWithWhite:1 alpha:0.78];[tile addSubview:icon];
    UILabel *label=[[UILabel alloc]initWithFrame:CGRectMake(shape==0?14:3,shape==0?40:38,tileWidth-(shape==0?22:6),18)];
    label.text=names[type];label.font=[UIFont systemFontOfSize:shape==0?12:9 weight:UIFontWeightSemibold];label.textColor=UIColor.labelColor;label.textAlignment=shape==0?NSTextAlignmentLeft:NSTextAlignmentCenter;[tile addSubview:label];
    if(type==2){
        UISlider *slider=[[UISlider alloc]initWithFrame:CGRectMake(12,59,tileWidth-24,14)];
        slider.minimumValue=0;slider.maximumValue=1;slider.value=UIScreen.mainScreen.brightness;
        [slider addTarget:self action:@selector(changeBrightness:) forControlEvents:UIControlEventValueChanged];[tile addSubview:slider];
    } else if(type==3) {
        MPVolumeView *volume=[[MPVolumeView alloc]initWithFrame:CGRectMake(8,57,tileWidth-16,20)];[tile addSubview:volume];
    } else {
        UIButton *tap=[UIButton buttonWithType:UIButtonTypeCustom];tap.frame=tile.bounds;tap.tag=type;tap.backgroundColor=UIColor.clearColor;
        [tap addTarget:self action:@selector(performCustomControl:) forControlEvents:UIControlEventTouchUpInside];[tile addSubview:tap];
    }
}
- (void)addCustomControlFromButton:(UIButton *)sender {
    NSInteger pageIndex=sender.tag;
    NSString *key=[NSString stringWithFormat:@"CustomControls_%ld",(long)pageIndex];
    NSUserDefaults *prefs=[[NSUserDefaults alloc]initWithSuiteName:@"com.fable.ios27"];
    NSMutableArray *saved=[[prefs arrayForKey:key] mutableCopy] ?: [NSMutableArray array];
    if(saved.count>=6) return;
    UIAlertController *picker=[UIAlertController alertControllerWithTitle:@"Add a control" message:@"Choose a working FABLE control." preferredStyle:UIAlertControllerStyleAlert];
    NSArray *names=@[@"Torch",@"Timer",@"Brightness",@"Volume"];
    for(NSInteger type=0;type<names.count;type++){
        [picker addAction:[UIAlertAction actionWithTitle:names[type] style:UIAlertActionStyleDefault handler:^(UIAlertAction *action){
            UIAlertController *shapePicker=[UIAlertController alertControllerWithTitle:@"Control shape" message:(type>=2?@"Brightness and Volume use a wide tile for their sliders.":@"Choose the tile shape.") preferredStyle:UIAlertControllerStyleActionSheet];
            NSArray *shapeNames=type>=2?@[@"Large rectangle"]:@[@"Large rectangle",@"Small circle",@"Small square"];
            [shapeNames enumerateObjectsUsingBlock:^(NSString *shapeName, NSUInteger shapeIndex, BOOL *stop){
                [shapePicker addAction:[UIAlertAction actionWithTitle:shapeName style:UIAlertActionStyleDefault handler:^(UIAlertAction *shapeAction){
                    NSInteger shape=type>=2?0:(NSInteger)shapeIndex;
                    NSInteger occupiedSlots=0;
                    for(id savedItem in saved){
                        NSInteger savedType=[savedItem isKindOfClass:NSDictionary.class]?[savedItem[@"type"] integerValue]:[savedItem integerValue];
                        NSInteger savedShape=[savedItem isKindOfClass:NSDictionary.class]?[savedItem[@"shape"] integerValue]:0;
                        occupiedSlots += (savedShape==0 || savedType>=2)?2:1;
                    }
                    NSInteger requiredSlots=(shape==0 || type>=2)?2:1;
                    if(occupiedSlots+requiredSlots>6){
                        UIAlertController *full=[UIAlertController alertControllerWithTitle:@"Page is full" message:@"Remove a control or choose a smaller shape to make room." preferredStyle:UIAlertControllerStyleAlert];
                        [full addAction:[UIAlertAction actionWithTitle:@"OK" style:UIAlertActionStyleDefault handler:nil]];
                        [self.host.rootViewController presentViewController:full animated:YES completion:nil];
                        return;
                    }
                    [saved addObject:@{@"type":@(type),@"shape":@(shape)}];[prefs setObject:saved forKey:key];
                    UIView *page=[self.pages viewWithTag:2000+pageIndex];
                    [page.subviews makeObjectsPerformSelector:@selector(removeFromSuperview)];
                    [self configureCustomPage:page pageIndex:pageIndex];
                }]];
            }];
            [shapePicker addAction:[UIAlertAction actionWithTitle:@"Cancel" style:UIAlertActionStyleCancel handler:nil]];
            shapePicker.popoverPresentationController.sourceView=sender;
            shapePicker.popoverPresentationController.sourceRect=sender.bounds;
            [self.host.rootViewController presentViewController:shapePicker animated:YES completion:nil];
        }]];
    }
    [picker addAction:[UIAlertAction actionWithTitle:@"Cancel" style:UIAlertActionStyleCancel handler:nil]];
    [self.host.rootViewController presentViewController:picker animated:YES completion:nil];
}
- (void)performCustomControl:(UIButton *)sender {
    if(sender.tag==1){[self presentTimerSetup];return;}
    if(sender.tag==0){
        AVCaptureDevice *device=[AVCaptureDevice defaultDeviceWithMediaType:AVMediaTypeVideo];
        if(!device.hasTorch)return;
        BOOL turnOn=!device.torchActive;NSError *error=nil;
        if([device lockForConfiguration:&error]){
            device.torchMode=turnOn?AVCaptureTorchModeOn:AVCaptureTorchModeOff;[device unlockForConfiguration];
            FABLEGlassSurface *tile=(FABLEGlassSurface *)sender.superview;
            tile.tintColor=device.torchActive?[UIColor colorWithRed:0.16 green:0.38 blue:0.78 alpha:0.20]:[UIColor colorWithWhite:0.09 alpha:0.78];
            [tile applyMaterial];
        }
    }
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

    // iOS does not expose public APIs for toggling Wi-Fi, cellular, Airplane Mode,
    // Bluetooth, Focus, silent mode or screen mirroring from a third-party tweak.
    // These tiles therefore open the corresponding system destination instead
    // of displaying a fake on/off state.
    NSDictionary *settingsURLs=@{
        @0:@"App-Prefs:root=WIFI",
        @1:@"App-Prefs:root=MOBILE_DATA_SETTINGS_ID",
        @2:@"App-Prefs:",
        @3:@"App-Prefs:root=Bluetooth",
        @6:@"App-Prefs:root=DO_NOT_DISTURB",
        @8:@"App-Prefs:",
        @9:@"App-Prefs:root=Sounds"
    };
    if (index==7) {
        NSURL *cameraURL=[NSURL URLWithString:@"camera://"];
        if (cameraURL) [UIApplication.sharedApplication openURL:cameraURL options:@{} completionHandler:nil];
        return;
    }
    NSString *destination=settingsURLs[@(index)];
    if (destination) {
        NSURL *url=[NSURL URLWithString:destination];
        if (url) [UIApplication.sharedApplication openURL:url options:@{} completionHandler:nil];
        return;
    }
    NSUserDefaults *prefs=[[NSUserDefaults alloc] initWithSuiteName:@"com.fable.ios27"];
    NSString *key=[NSString stringWithFormat:@"ControlTile_%ld",(long)index];
    BOOL active=![prefs boolForKey:key];
    if (index == 4) {
        AVCaptureDevice *device = [AVCaptureDevice defaultDeviceWithMediaType:AVMediaTypeVideo];
        if (!device.hasTorch) return;
        active=!device.torchActive;
        NSError *torchError = nil;
        if ([device lockForConfiguration:&torchError]) {
            device.torchMode = active ? AVCaptureTorchModeOn : AVCaptureTorchModeOff;
            [device unlockForConfiguration];
            active = device.torchActive;
        } else { return; }
    }
    [prefs setBool:active forKey:key]; [prefs synchronize];
    FABLEGlassSurface *tile=(FABLEGlassSurface *)[self.pages viewWithTag:1200+index];
    if(tile){tile.tintColor=active?[UIColor colorWithRed:0.16 green:0.38 blue:0.78 alpha:0.20]:[UIColor colorWithWhite:0.09 alpha:0.78];[tile applyMaterial];UIImageView *icon=(UIImageView *)[tile viewWithTag:1300+index];icon.tintColor=active?UIColor.systemBlueColor:UIColor.secondaryLabelColor;}
}
- (void)observeValueForKeyPath:(NSString *)keyPath ofObject:(id)object change:(NSDictionary *)change context:(void *)context {if(object==self.pages){CGFloat page=self.pages.contentOffset.x/MAX(1,self.pages.bounds.size.width);self.pageControl.currentPage=(NSInteger)round(page);}}
- (void)addPage {if(self.pageCount>=5)return;CGFloat w=self.pages.bounds.size.width;UIView *p=[[UIView alloc]initWithFrame:CGRectMake(self.pageCount*w,0,w,self.pages.bounds.size.height)];[self.pages addSubview:p];[self configureCustomPage:p pageIndex:self.pageCount];self.pageCount++;[[[NSUserDefaults alloc]initWithSuiteName:@"com.fable.ios27"] setInteger:self.pageCount forKey:@"ControlCentrePageCount"];self.pages.contentSize=CGSizeMake(w*self.pageCount,self.pages.bounds.size.height);self.pageControl.numberOfPages=self.pageCount;[self.pages setContentOffset:CGPointMake((self.pageCount-1)*w,0) animated:YES];}
- (void)presentFromWindow:(UIWindow *)window {self.host=window;self.view.frame=window.bounds;[window addSubview:self.view];self.view.alpha=0;[UIView animateWithDuration:0.28 animations:^{self.view.alpha=1;}];}
- (void)close {[UIView animateWithDuration:0.2 animations:^{self.view.alpha=0;} completion:^(BOOL f){[self.view removeFromSuperview];}];}
- (void)dealloc { @try{[self.pages removeObserver:self forKeyPath:@"contentOffset"];}@catch(NSException *e){} }
@end
