#import "FABLEDIslandController.h"
#import "FABLEGlassSurface.h"
#import "FABLEPreferences.h"
#import "FABLECustomizerController.h"
#import "FABLEIntelligenceController.h"
#import <MediaPlayer/MediaPlayer.h>
#import <AVFoundation/AVFoundation.h>
#import <math.h>

@interface FABLEPassthroughWindow : UIWindow
@property(nonatomic,weak) UIView *interactiveView;
@property(nonatomic,weak) UIView *secondaryInteractiveView;
@end
@implementation FABLEPassthroughWindow
- (UIView *)hitTest:(CGPoint)point withEvent:(UIEvent *)event {
    UIView *hit=[super hitTest:point withEvent:event];
    if (!hit || hit==self.rootViewController.view) return nil;
    if (self.interactiveView && (hit==self.interactiveView || [hit isDescendantOfView:self.interactiveView])) return hit;
    if (self.secondaryInteractiveView && hit!=self.secondaryInteractiveView && [hit isDescendantOfView:self.secondaryInteractiveView]) return hit;
    return nil;
}
@end

@interface FABLEDIslandController () <UIGestureRecognizerDelegate>
@property (nonatomic, strong) UIWindow *window;
@property (nonatomic, strong) FABLEGlassSurface *pill;
@property (nonatomic, strong) UILabel *titleLabel;
@property (nonatomic, strong) UILabel *subtitleLabel;
@property (nonatomic, strong) UIImageView *symbolView;
@property (nonatomic, strong) UIButton *playPauseButton;
@property (nonatomic, strong) UIButton *previousButton;
@property (nonatomic, strong) UIButton *nextButton;
@property (nonatomic, strong) UIView *assistantOrb;
@property (nonatomic, strong) UIButton *assistantOrbButton;
@property (nonatomic, strong) NSTimer *countdownTimer;
@property (nonatomic, strong) NSDate *countdownEndDate;
@property (nonatomic) BOOL countdownUIActive;
@property (nonatomic, copy) dispatch_block_t dismissBlock;
@property (nonatomic) BOOL expanded;
@property (nonatomic) BOOL userCollapsed;
@end

@implementation FABLEDIslandController
- (void)showCurrentMedia {
    NSDictionary *info = MPNowPlayingInfoCenter.defaultCenter.nowPlayingInfo;
    NSString *title = info[MPMediaItemPropertyTitle];
    NSString *artist = info[MPMediaItemPropertyArtist];
    MPMediaItemArtwork *artwork = info[MPMediaItemPropertyArtwork];
    UIImage *cover = [artwork imageWithSize:CGSizeMake(56, 56)];
    if (title.length) {
        [self showMusicTitle:title subtitle:artist ?: @"Now Playing"];
        self.symbolView.image = cover ?: [UIImage systemImageNamed:@"music.note"];
        self.symbolView.layer.cornerRadius = cover ? 8.0 : 0.0;
        self.symbolView.clipsToBounds = (cover != nil);
        return;
    }
    AVCaptureDevice *camera = [AVCaptureDevice defaultDeviceWithMediaType:AVMediaTypeVideo];
    if (camera.hasTorch && camera.torchActive) { [self showStatus:@"Torch is on" symbol:@"flashlight.on.fill" duration:4.0]; return; }
    UIDevice.currentDevice.batteryMonitoringEnabled = YES;
    if (UIDevice.currentDevice.batteryState == UIDeviceBatteryStateCharging || UIDevice.currentDevice.batteryState == UIDeviceBatteryStateFull) {
        float level = UIDevice.currentDevice.batteryLevel;
        NSString *chargingText = level >= 0 ? [NSString stringWithFormat:@"Charging · %d%%", (int)roundf(level * 100)] : @"Charging";
        [self showStatus:chargingText symbol:@"battery.100percent.bolt" duration:3.0];
        return;
    }
    [self showStatus:@"FABLE" symbol:@"sparkles" duration:2.5];
}
- (void)mediaPlaybackDidChange:(NSNotification *)notification {
    MPMusicPlayerController *player = (MPMusicPlayerController *)notification.object;
    NSDictionary *info = MPNowPlayingInfoCenter.defaultCenter.nowPlayingInfo;
    NSString *trackTitle = info[MPMediaItemPropertyTitle];
    BOOL hasCurrentTrack = [trackTitle isKindOfClass:NSString.class] && trackTitle.length > 0;
    if (self.userCollapsed) return;
    if (player.playbackState == MPMusicPlaybackStatePlaying || hasCurrentTrack) {
        [self showCurrentMedia];
        [self updatePlaybackButton];
    } else {
        [self dismiss];
    }
}
- (void)togglePlayback {
    MPMusicPlayerController *player = [MPMusicPlayerController systemMusicPlayer];
    if (player.playbackState == MPMusicPlaybackStatePlaying) [player pause];
    else [player play];
    [self updatePlaybackButton];
}
- (void)startCountdownForSeconds:(NSTimeInterval)seconds {
    [self installIfNeeded];
    [self.countdownTimer invalidate];
    self.countdownEndDate = [NSDate dateWithTimeIntervalSinceNow:MAX(1, MIN(seconds, 86400))];
    self.countdownUIActive = NO;
    [[[NSUserDefaults alloc] initWithSuiteName:@"com.fable.ios27"] setObject:self.countdownEndDate forKey:@"FABLECountdownEndDate"];
    [self updateCountdownDisplay];
    self.countdownTimer = [NSTimer scheduledTimerWithTimeInterval:1.0 target:self selector:@selector(updateCountdownDisplay) userInfo:nil repeats:YES];
}
- (void)cancelCountdown {
    [self.countdownTimer invalidate]; self.countdownTimer = nil; self.countdownEndDate = nil; self.countdownUIActive = NO;
    [[[NSUserDefaults alloc] initWithSuiteName:@"com.fable.ios27"] removeObjectForKey:@"FABLECountdownEndDate"];
    [self dismiss];
}
- (void)updateCountdownDisplay {
    if (!self.countdownEndDate) return;
    NSInteger remaining = MAX(0, (NSInteger)ceil([self.countdownEndDate timeIntervalSinceNow]));
    if (remaining <= 0) {
        [self.countdownTimer invalidate]; self.countdownTimer = nil; self.countdownEndDate = nil; self.countdownUIActive = NO;
        [[[NSUserDefaults alloc] initWithSuiteName:@"com.fable.ios27"] removeObjectForKey:@"FABLECountdownEndDate"];
        [self showStatus:@"Timer finished" symbol:@"timer" duration:5.0];
        return;
    }
    NSString *text = [NSString stringWithFormat:@"Timer %02ld:%02ld", (long)(remaining/60), (long)(remaining%60)];
    if (!self.countdownUIActive) { self.countdownUIActive = YES; [self showStatus:text symbol:@"timer" duration:0]; }
    else { self.titleLabel.text = text; self.subtitleLabel.text = @"Countdown"; self.symbolView.image = [UIImage systemImageNamed:@"timer"]; self.symbolView.layer.cornerRadius = 0; self.symbolView.clipsToBounds = NO; }
}
- (void)skipPrevious { [[MPMusicPlayerController systemMusicPlayer] skipToPreviousItem]; }
- (void)skipNext { [[MPMusicPlayerController systemMusicPlayer] skipToNextItem]; }
- (void)updatePlaybackButton {
    MPMusicPlayerController *player = [MPMusicPlayerController systemMusicPlayer];
    NSString *symbol = player.playbackState == MPMusicPlaybackStatePlaying ? @"pause.fill" : @"play.fill";
    [self.playPauseButton setImage:[UIImage systemImageNamed:symbol] forState:UIControlStateNormal];
}
- (void)openIntelligence {
    [self installIfNeeded];
    if (!self.window) return;
    FABLEIntelligenceController *assistant=[FABLEIntelligenceController shared];
    [assistant presentFromWindow:self.window];
    ((FABLEPassthroughWindow *)self.window).secondaryInteractiveView=assistant.view;
}
- (void)setAssistantInteractiveView:(UIView *)view {
    if ([self.window isKindOfClass:FABLEPassthroughWindow.class]) ((FABLEPassthroughWindow *)self.window).secondaryInteractiveView=view;
}
- (BOOL)gestureRecognizer:(UIGestureRecognizer *)gestureRecognizer shouldReceiveTouch:(UITouch *)touch {
    UIView *v=touch.view;
    NSArray *controls=@[self.assistantOrbButton ?: [UIView new],self.playPauseButton ?: [UIView new],self.previousButton ?: [UIView new],self.nextButton ?: [UIView new]];
    for (UIView *control in controls) {
        if (v==control || [v isDescendantOfView:control]) return NO;
    }
    return YES;
}
- (void)handlePillTap {
    if (self.expanded) {
        self.userCollapsed = YES;
        [self dismiss];
    } else {
        self.userCollapsed = NO;
        [self showCurrentMedia];
    }
}
- (void)openCustomizer:(UILongPressGestureRecognizer *)gesture {
    if (gesture.state == UIGestureRecognizerStateBegan) [[FABLECustomizerController shared] presentFromWindow:self.window];
}
+ (instancetype)shared {
    static FABLEDIslandController *controller;
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{ controller = [FABLEDIslandController new]; });
    return controller;
}
- (void)installIfNeeded {
    if (![FABLEPreferences shared].enabled || ![FABLEPreferences shared].islandEnabled) { self.window.hidden = YES; return; }
    if (self.window) { self.window.hidden = NO; return; }
    UIWindowScene *scene = nil;
    for (UIScene *candidate in UIApplication.sharedApplication.connectedScenes) {
        if ([candidate isKindOfClass:UIWindowScene.class]) { scene = (UIWindowScene *)candidate; break; }
    }
    if (!scene) return;
    self.window = (UIWindow *)[[FABLEPassthroughWindow alloc] initWithWindowScene:scene];
    self.window.frame = scene.coordinateSpace.bounds;
    self.window.windowLevel = UIWindowLevelStatusBar + 1;
    self.window.backgroundColor = UIColor.clearColor;
    self.window.rootViewController = [UIViewController new];
    self.window.rootViewController.view.backgroundColor = UIColor.clearColor;
    self.window.overrideUserInterfaceStyle = UIUserInterfaceStyleDark;
    CGFloat width = MIN(126.0, self.window.bounds.size.width - 40.0);
    self.pill = [[FABLEGlassSurface alloc] initWithFrame:CGRectMake((self.window.bounds.size.width-width)/2.0, 7.0, width, 30.0)];
    self.pill.cornerRadius = 16.0;
    self.pill.tintColor = [UIColor colorWithWhite:0.08 alpha:0.78];
    self.pill.highlightOpacity = 0.10;
    [self.pill applyMaterial];
    self.pill.clipsToBounds=NO; // Let the Siri orb glow beyond the capsule edge.
    [self.window.rootViewController.view addSubview:self.pill];
    UITapGestureRecognizer *tap = [[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(handlePillTap)];
    tap.cancelsTouchesInView = NO;
    tap.delegate=self;
    [self.pill addGestureRecognizer:tap];
    UILongPressGestureRecognizer *customizePress = [[UILongPressGestureRecognizer alloc] initWithTarget:self action:@selector(openCustomizer:)];
    customizePress.minimumPressDuration = 0.55;
    [self.pill addGestureRecognizer:customizePress];
    self.assistantOrb=[[UIView alloc]initWithFrame:CGRectMake((width-38.0)/2.0,-4.0,38.0,38.0)];
    self.assistantOrb.backgroundColor=[UIColor colorWithWhite:0.035 alpha:0.98];
    self.assistantOrb.layer.cornerRadius=19.0;
    self.assistantOrb.layer.borderWidth=0.65;
    self.assistantOrb.layer.borderColor=[UIColor colorWithWhite:1 alpha:0.30].CGColor;
    self.assistantOrb.layer.shadowColor=UIColor.blackColor.CGColor;
    self.assistantOrb.layer.shadowOpacity=0.34;
    self.assistantOrb.layer.shadowRadius=9.0;
    self.assistantOrb.layer.shadowOffset=CGSizeMake(0,2);
    CAGradientLayer *assistantGlow=[CAGradientLayer layer];
    assistantGlow.frame=self.assistantOrb.bounds;
    assistantGlow.cornerRadius=19.0;
    assistantGlow.colors=@[(id)[UIColor colorWithRed:0.055 green:0.070 blue:0.105 alpha:1].CGColor,(id)[UIColor colorWithRed:0.105 green:0.135 blue:0.185 alpha:1].CGColor,(id)[UIColor colorWithRed:0.075 green:0.125 blue:0.145 alpha:1].CGColor];
    assistantGlow.startPoint=CGPointMake(0.08,0.05);assistantGlow.endPoint=CGPointMake(0.92,0.95);
    [self.assistantOrb.layer addSublayer:assistantGlow];
    [self.pill addSubview:self.assistantOrb];
    self.assistantOrbButton=[UIButton buttonWithType:UIButtonTypeCustom];
    self.assistantOrbButton.frame=CGRectMake((width-30.0)/2.0,0.0,30.0,30.0);
    self.assistantOrbButton.accessibilityLabel=@"Open FABLE Intelligence";
    [self.assistantOrbButton addTarget:self action:@selector(openIntelligence) forControlEvents:UIControlEventTouchUpInside];
    [self.pill addSubview:self.assistantOrbButton];
    self.titleLabel = [UILabel new];
    self.titleLabel.textColor = UIColor.whiteColor;
    self.titleLabel.font = [UIFont systemFontOfSize:11 weight:UIFontWeightSemibold];
    self.titleLabel.alpha = 0;
    [self.pill addSubview:self.titleLabel];
    self.subtitleLabel = [UILabel new];
    self.subtitleLabel.textColor = [UIColor colorWithWhite:1 alpha:0.72];
    self.subtitleLabel.font = [UIFont systemFontOfSize:9 weight:UIFontWeightRegular];
    self.subtitleLabel.alpha = 0;
    [self.pill addSubview:self.subtitleLabel];
    self.symbolView = [UIImageView new];
    self.symbolView.tintColor = UIColor.whiteColor;
    self.symbolView.contentMode = UIViewContentModeScaleAspectFit;
    self.symbolView.alpha = 0;
    [self.pill addSubview:self.symbolView];
    self.playPauseButton = [UIButton buttonWithType:UIButtonTypeSystem];
    self.playPauseButton.tintColor = UIColor.whiteColor;
    self.playPauseButton.backgroundColor = [UIColor colorWithWhite:1 alpha:0.12];
    self.playPauseButton.layer.cornerRadius = 15;
    self.playPauseButton.accessibilityLabel = @"Play or pause";
    self.playPauseButton.alpha = 0;
    [self.playPauseButton addTarget:self action:@selector(togglePlayback) forControlEvents:UIControlEventTouchUpInside];
    [self.pill addSubview:self.playPauseButton];
    self.previousButton = [UIButton buttonWithType:UIButtonTypeSystem];
    self.previousButton.tintColor = UIColor.whiteColor;
    self.previousButton.accessibilityLabel = @"Previous track";
    [self.previousButton setImage:[UIImage systemImageNamed:@"backward.fill"] forState:UIControlStateNormal];
    [self.previousButton addTarget:self action:@selector(skipPrevious) forControlEvents:UIControlEventTouchUpInside];
    self.previousButton.alpha = 0;
    [self.pill addSubview:self.previousButton];
    self.nextButton = [UIButton buttonWithType:UIButtonTypeSystem];
    self.nextButton.tintColor = UIColor.whiteColor;
    self.nextButton.accessibilityLabel = @"Next track";
    [self.nextButton setImage:[UIImage systemImageNamed:@"forward.fill"] forState:UIControlStateNormal];
    [self.nextButton addTarget:self action:@selector(skipNext) forControlEvents:UIControlEventTouchUpInside];
    self.nextButton.alpha = 0;
    [self.pill addSubview:self.nextButton];
    ((FABLEPassthroughWindow *)self.window).interactiveView = self.pill;
    MPMusicPlayerController *player = [MPMusicPlayerController systemMusicPlayer];
    [[NSNotificationCenter defaultCenter] addObserver:self selector:@selector(mediaPlaybackDidChange:) name:MPMusicPlayerControllerPlaybackStateDidChangeNotification object:player];
    [[NSNotificationCenter defaultCenter] addObserver:self selector:@selector(mediaPlaybackDidChange:) name:MPMusicPlayerControllerNowPlayingItemDidChangeNotification object:player];
    [player beginGeneratingPlaybackNotifications];
    self.window.hidden = NO;
    NSDate *savedEnd = [[[NSUserDefaults alloc] initWithSuiteName:@"com.fable.ios27"] objectForKey:@"FABLECountdownEndDate"];
    if ([savedEnd isKindOfClass:NSDate.class] && !self.countdownTimer) {
        self.countdownEndDate = savedEnd;
        if (savedEnd.timeIntervalSinceNow > 0) {
            [self updateCountdownDisplay];
            self.countdownTimer = [NSTimer scheduledTimerWithTimeInterval:1.0 target:self selector:@selector(updateCountdownDisplay) userInfo:nil repeats:YES];
        } else {
            [[[NSUserDefaults alloc] initWithSuiteName:@"com.fable.ios27"] removeObjectForKey:@"FABLECountdownEndDate"];
            self.countdownEndDate = nil;
            [self showStatus:@"Timer finished" symbol:@"timer" duration:5.0];
        }
    }
}
- (void)refresh {
    [[FABLEPreferences shared] reload];
    if (![FABLEPreferences shared].enabled || ![FABLEPreferences shared].islandEnabled) {
        if (self.dismissBlock) { dispatch_block_cancel(self.dismissBlock); self.dismissBlock = nil; }
        self.expanded = NO;
        self.userCollapsed = NO;
        self.window.hidden = YES;
        return;
    }
    [self installIfNeeded];
    if (self.pill) [self dismiss];
}
- (void)layoutExpandedContent {
    self.titleLabel.frame = CGRectMake(48, 9, self.pill.bounds.size.width-150, 17);
    self.subtitleLabel.frame = CGRectMake(48, 28, self.pill.bounds.size.width-150, 14);
    self.symbolView.frame = CGRectMake(14, 16, 25, 25);
    self.previousButton.frame = CGRectMake(self.pill.bounds.size.width-104, 15, 25, 28);
    self.playPauseButton.frame = CGRectMake(self.pill.bounds.size.width-72, 14, 30, 30);
    self.nextButton.frame = CGRectMake(self.pill.bounds.size.width-38, 15, 25, 28);
}
- (void)showMusicTitle:(NSString *)title subtitle:(NSString *)subtitle {
    if (self.dismissBlock) { dispatch_block_cancel(self.dismissBlock); self.dismissBlock = nil; }
    [self installIfNeeded];
    if (!self.pill || self.window.hidden) return;
    self.expanded = YES;
    CGFloat width = MIN(300.0, self.window.bounds.size.width - 28.0);
    self.titleLabel.text = title;
    self.subtitleLabel.text = subtitle;
    self.symbolView.image = [UIImage systemImageNamed:@"music.note"];
    BOOL showPlayback = subtitle.length > 0;
    self.playPauseButton.hidden = !showPlayback;
    [self updatePlaybackButton];
    [UIView animateWithDuration:0.38 delay:0 usingSpringWithDamping:0.78 initialSpringVelocity:0.4 options:UIViewAnimationOptionCurveEaseOut animations:^{
        self.pill.frame = CGRectMake((self.window.bounds.size.width-width)/2.0, 5.0, width, 58.0);
        self.pill.cornerRadius = 25.0;
        self.assistantOrb.alpha=0;self.assistantOrbButton.alpha=0;
        [self.pill applyMaterial];
        [self layoutExpandedContent];
        self.titleLabel.alpha = 1;
        self.subtitleLabel.alpha = 1;
        self.symbolView.alpha = 1;
        self.playPauseButton.alpha = showPlayback ? 1 : 0;
        self.previousButton.alpha = showPlayback ? 0.9 : 0;
        self.nextButton.alpha = showPlayback ? 0.9 : 0;
    } completion:nil];
}
- (void)showStatus:(NSString *)status symbol:(NSString *)symbol duration:(NSTimeInterval)duration {
    [self installIfNeeded];
    if (!self.pill) return;
    self.symbolView.image = [UIImage systemImageNamed:symbol];
    [self showMusicTitle:status subtitle:@""];
    self.symbolView.image = [UIImage systemImageNamed:symbol];
    self.symbolView.layer.cornerRadius = 0;
    self.symbolView.clipsToBounds = NO;
    if (duration > 0) {
        if (self.dismissBlock) dispatch_block_cancel(self.dismissBlock);
        __weak typeof(self) weakSelf = self;
        self.dismissBlock = dispatch_block_create(0, ^{ [weakSelf dismiss]; weakSelf.dismissBlock = nil; });
        dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(duration * NSEC_PER_SEC)), dispatch_get_main_queue(), self.dismissBlock);
    }
}
- (void)dismiss {
    if (self.dismissBlock) { dispatch_block_cancel(self.dismissBlock); self.dismissBlock = nil; }
    if (!self.pill) return;
    self.expanded = NO;
    CGFloat width = MIN(126.0, self.window.bounds.size.width - 40.0);
    [UIView animateWithDuration:0.28 delay:0 usingSpringWithDamping:0.82 initialSpringVelocity:0.3 options:UIViewAnimationOptionCurveEaseInOut animations:^{
        self.pill.frame = CGRectMake((self.window.bounds.size.width-width)/2.0, 7.0, width, 30.0);
        self.pill.cornerRadius = 16.0;
        self.assistantOrb.alpha=1;self.assistantOrbButton.alpha=1;
        [self.pill applyMaterial];
        self.titleLabel.alpha = 0;
        self.subtitleLabel.alpha = 0;
        self.symbolView.alpha = 0;
        self.playPauseButton.alpha = 0;
        self.previousButton.alpha = 0;
        self.nextButton.alpha = 0;
    } completion:nil];
}
@end
