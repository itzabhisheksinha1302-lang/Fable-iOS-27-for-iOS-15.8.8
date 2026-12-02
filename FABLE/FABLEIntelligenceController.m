#import "FABLEIntelligenceController.h"
#import "FABLEGlassSurface.h"
#import "FABLEKeyStore.h"
#import "FABLEDIslandController.h"

@interface FABLEIntelligenceController () <UITextFieldDelegate>
@property(nonatomic,strong) FABLEGlassSurface *panel;
@property(nonatomic,strong) UIView *orb;
@property(nonatomic,strong) UILabel *response;
@property(nonatomic,strong) UILabel *stateLabel;
@property(nonatomic,strong) UIScrollView *responseScroll;
@property(nonatomic,strong) UITextField *prompt;
@property(nonatomic,strong) UITextField *keyField;
@property(nonatomic,strong) UIButton *send;
@property(nonatomic,weak) UIWindow *host;
@end

@implementation FABLEIntelligenceController
+ (instancetype)shared {
    static id x;
    static dispatch_once_t once;
    dispatch_once(&once,^{ x=[self new]; });
    return x;
}

- (void)loadView {
    self.view=[[UIView alloc] initWithFrame:UIScreen.mainScreen.bounds];
    self.view.overrideUserInterfaceStyle=UIUserInterfaceStyleDark;
    self.view.backgroundColor=[UIColor colorWithWhite:0 alpha:0.38];

    CGFloat w=MIN(350,self.view.bounds.size.width-24);
    CGFloat h=MIN(570,self.view.bounds.size.height-36);
    self.panel=[[FABLEGlassSurface alloc] initWithFrame:CGRectMake((self.view.bounds.size.width-w)/2,(self.view.bounds.size.height-h)/2,w,h)];
    self.panel.cornerRadius=30;
    self.panel.tintColor=[UIColor colorWithWhite:0.055 alpha:0.92];
    self.panel.highlightOpacity=0.12;
    [self.panel applyMaterial];
    [self.view addSubview:self.panel];

    UILabel *eyebrow=[[UILabel alloc] initWithFrame:CGRectMake(22,15,w-70,13)];
    eyebrow.text=@"FABLE SYSTEM ASSISTANT";
    eyebrow.font=[UIFont systemFontOfSize:9 weight:UIFontWeightSemibold];
    eyebrow.textColor=[UIColor colorWithWhite:1 alpha:0.52];
    eyebrow.textAlignment=NSTextAlignmentCenter;
    [self.panel addSubview:eyebrow];

    UILabel *title=[[UILabel alloc] initWithFrame:CGRectMake(20,31,w-60,28)];
    title.text=@"Siri";
    title.font=[UIFont systemFontOfSize:22 weight:UIFontWeightSemibold];
    title.textColor=UIColor.whiteColor;
    title.textAlignment=NSTextAlignmentCenter;
    [self.panel addSubview:title];

    UIButton *close=[UIButton buttonWithType:UIButtonTypeSystem];
    close.frame=CGRectMake(w-48,12,32,32);
    [close setImage:[UIImage systemImageNamed:@"xmark"] forState:UIControlStateNormal];
    close.tintColor=[UIColor colorWithWhite:1 alpha:0.72];
    [close addTarget:self action:@selector(close) forControlEvents:UIControlEventTouchUpInside];
    [self.panel addSubview:close];

    self.orb=[[UIView alloc] initWithFrame:CGRectMake((w-112)/2,67,112,112)];
    self.orb.backgroundColor=[UIColor colorWithWhite:0.035 alpha:1];
    self.orb.layer.cornerRadius=56;
    self.orb.layer.borderWidth=0.7;
    self.orb.layer.borderColor=[UIColor colorWithWhite:1 alpha:0.24].CGColor;
    self.orb.layer.shadowColor=UIColor.blackColor.CGColor;
    self.orb.layer.shadowOpacity=0.38;
    self.orb.layer.shadowRadius=18;
    self.orb.layer.shadowOffset=CGSizeMake(0,5);
    self.orb.clipsToBounds=YES;
    CAGradientLayer *orbMaterial=[CAGradientLayer layer];
    orbMaterial.frame=self.orb.bounds;
    orbMaterial.cornerRadius=56;
    orbMaterial.colors=@[
        (id)[UIColor colorWithRed:0.055 green:0.070 blue:0.105 alpha:1].CGColor,
        (id)[UIColor colorWithRed:0.10 green:0.13 blue:0.19 alpha:1].CGColor,
        (id)[UIColor colorWithRed:0.055 green:0.10 blue:0.12 alpha:1].CGColor
    ];
    orbMaterial.startPoint=CGPointMake(0.15,0.05);
    orbMaterial.endPoint=CGPointMake(0.85,0.95);
    [self.orb.layer addSublayer:orbMaterial];
    UIView *orbHighlight=[[UIView alloc] initWithFrame:CGRectMake(17,12,42,18)];
    orbHighlight.backgroundColor=[UIColor colorWithWhite:1 alpha:0.055];
    orbHighlight.layer.cornerRadius=9;
    orbHighlight.transform=CGAffineTransformMakeRotation(-0.42);
    [self.orb addSubview:orbHighlight];
    [self.panel addSubview:self.orb];

    self.stateLabel=[[UILabel alloc] initWithFrame:CGRectMake(20,184,w-40,18)];
    self.stateLabel.text=@"Ready when you are";
    self.stateLabel.font=[UIFont systemFontOfSize:11 weight:UIFontWeightMedium];
    self.stateLabel.textColor=[UIColor colorWithWhite:1 alpha:0.58];
    self.stateLabel.textAlignment=NSTextAlignmentCenter;
    [self.panel addSubview:self.stateLabel];

    self.responseScroll=[[UIScrollView alloc] initWithFrame:CGRectMake(18,211,w-36,126)];
    self.responseScroll.backgroundColor=[UIColor colorWithWhite:0 alpha:0.16];
    self.responseScroll.layer.cornerRadius=17;
    self.responseScroll.layer.borderWidth=0.55;
    self.responseScroll.layer.borderColor=[UIColor colorWithWhite:1 alpha:0.12].CGColor;
    self.responseScroll.alwaysBounceVertical=YES;
    self.responseScroll.showsVerticalScrollIndicator=NO;
    [self.panel addSubview:self.responseScroll];

    self.response=[[UILabel alloc] initWithFrame:CGRectMake(13,11,w-62,104)];
    self.response.numberOfLines=0;
    self.response.textAlignment=NSTextAlignmentLeft;
    self.response.font=[UIFont systemFontOfSize:13];
    self.response.textColor=[UIColor colorWithWhite:1 alpha:0.82];
    [self.responseScroll addSubview:self.response];
    [self setResponseText:@"Connect a Gemini API key to enable online responses. FABLE's interface remains available offline."];

    self.prompt=[[UITextField alloc] initWithFrame:CGRectMake(18,349,w-36,43)];
    self.prompt.placeholder=@"Message Siri";
    self.prompt.backgroundColor=[UIColor colorWithWhite:1 alpha:0.065];
    self.prompt.layer.cornerRadius=14;
    self.prompt.layer.borderWidth=0.55;
    self.prompt.layer.borderColor=[UIColor colorWithWhite:1 alpha:0.14].CGColor;
    if (@available(iOS 13.0,*)) self.prompt.layer.cornerCurve=kCACornerCurveContinuous;
    self.prompt.leftView=[[UIView alloc] initWithFrame:CGRectMake(0,0,13,1)];
    self.prompt.leftViewMode=UITextFieldViewModeAlways;
    self.prompt.textColor=UIColor.whiteColor;
    self.prompt.attributedPlaceholder=[[NSAttributedString alloc] initWithString:@"Message Siri" attributes:@{NSForegroundColorAttributeName:[UIColor colorWithWhite:1 alpha:0.42]}];
    self.prompt.returnKeyType=UIReturnKeySend;
    self.prompt.delegate=self;
    [self.panel addSubview:self.prompt];

    self.keyField=[[UITextField alloc] initWithFrame:CGRectMake(18,402,w-36,38)];
    self.keyField.placeholder=@"Gemini API key · stored in Keychain";
    self.keyField.secureTextEntry=YES;
    self.keyField.font=[UIFont systemFontOfSize:11];
    self.keyField.backgroundColor=[UIColor colorWithWhite:1 alpha:0.045];
    self.keyField.layer.cornerRadius=12;
    self.keyField.layer.borderWidth=0.5;
    self.keyField.layer.borderColor=[UIColor colorWithWhite:1 alpha:0.11].CGColor;
    self.keyField.leftView=[[UIView alloc] initWithFrame:CGRectMake(0,0,11,1)];
    self.keyField.leftViewMode=UITextFieldViewModeAlways;
    self.keyField.textColor=UIColor.whiteColor;
    self.keyField.attributedPlaceholder=[[NSAttributedString alloc] initWithString:@"Gemini API key · stored in Keychain" attributes:@{NSForegroundColorAttributeName:[UIColor colorWithWhite:1 alpha:0.36]}];
    self.keyField.delegate=self;
    [self.panel addSubview:self.keyField];

    UIButton *save=[UIButton buttonWithType:UIButtonTypeSystem];
    save.frame=CGRectMake(18,447,w-36,29);
    [save setTitle:@"Save API key securely" forState:UIControlStateNormal];
    [save setTitleColor:[UIColor colorWithRed:0.55 green:0.72 blue:1 alpha:1] forState:UIControlStateNormal];
    save.titleLabel.font=[UIFont systemFontOfSize:12 weight:UIFontWeightMedium];
    [save addTarget:self action:@selector(saveKey) forControlEvents:UIControlEventTouchUpInside];
    [self.panel addSubview:save];

    self.send=[UIButton buttonWithType:UIButtonTypeSystem];
    self.send.frame=CGRectMake(18,h-49,w-36,35);
    self.send.backgroundColor=[UIColor colorWithRed:0.19 green:0.43 blue:0.86 alpha:0.94];
    self.send.layer.cornerRadius=13;
    if (@available(iOS 13.0,*)) self.send.layer.cornerCurve=kCACornerCurveContinuous;
    [self.send setTitle:@"Send" forState:UIControlStateNormal];
    [self.send setTitleColor:UIColor.whiteColor forState:UIControlStateNormal];
    self.send.titleLabel.font=[UIFont systemFontOfSize:13 weight:UIFontWeightSemibold];
    [self.send addTarget:self action:@selector(sendPrompt) forControlEvents:UIControlEventTouchUpInside];
    [self.panel addSubview:self.send];
}

- (void)setResponseText:(NSString *)text {
    self.response.text=text?:@"";
    CGFloat width=MAX(1.0,self.responseScroll.bounds.size.width-26.0);
    CGSize size=[self.response sizeThatFits:CGSizeMake(width,CGFLOAT_MAX)];
    CGFloat height=MAX(self.responseScroll.bounds.size.height-22.0,size.height);
    self.response.frame=CGRectMake(13,11,width,height);
    self.responseScroll.contentSize=CGSizeMake(self.responseScroll.bounds.size.width,height+22.0);
    [self.responseScroll setContentOffset:CGPointZero animated:NO];
}

- (BOOL)textFieldShouldReturn:(UITextField *)textField {
    if(textField==self.prompt){[textField resignFirstResponder];[self sendPrompt];}
    else if(textField==self.keyField){[textField resignFirstResponder];[self saveKey];}
    return YES;
}

- (void)saveKey {
    NSString *key=self.keyField.text?:@"";
    [FABLEKeyStore saveGeminiKey:key];
    self.keyField.text=@"";
    self.stateLabel.text=@"Connected";
    [self setResponseText:@"API key saved in the device Keychain. Online replies need an internet connection."];
}

- (void)sendPrompt {
    NSString *key=[FABLEKeyStore geminiKey];
    NSString *prompt=self.prompt.text;
    if(key.length==0){[self setResponseText:@"Add your Gemini API key first."];return;}
    if(prompt.length==0)return;
    self.send.enabled=NO;
    self.stateLabel.text=@"Thinking";
    [self setResponseText:@"Thinking…"];
    NSURL *url=[NSURL URLWithString:@"https://generativelanguage.googleapis.com/v1beta/models/gemini-3.8-flash:generateContent"];
    NSDictionary *body=@{@"contents":@[@{@"parts":@[@{@"text":prompt}]}]};
    NSMutableURLRequest *request=[NSMutableURLRequest requestWithURL:url];
    request.HTTPMethod=@"POST";
    request.timeoutInterval=35;
    request.HTTPBody=[NSJSONSerialization dataWithJSONObject:body options:0 error:nil];
    [request setValue:@"application/json" forHTTPHeaderField:@"Content-Type"];
    [request setValue:key forHTTPHeaderField:@"x-goog-api-key"];
    [[[NSURLSession sharedSession] dataTaskWithRequest:request completionHandler:^(NSData *data,NSURLResponse *response,NSError *error){
        dispatch_async(dispatch_get_main_queue(), ^{
            self.send.enabled=YES;
            self.stateLabel.text=@"Ready";
            if(error){[self setResponseText:[NSString stringWithFormat:@"Network error: %@",error.localizedDescription]];return;}
            NSDictionary *json=data?[NSJSONSerialization JSONObjectWithData:data options:NSJSONReadingMutableContainers error:nil]:nil;
            NSArray *candidates=[json[@"candidates"] isKindOfClass:NSArray.class]?json[@"candidates"]:nil;
            NSDictionary *candidate=candidates.count && [candidates.firstObject isKindOfClass:NSDictionary.class]?candidates.firstObject:nil;
            NSDictionary *content=[candidate[@"content"] isKindOfClass:NSDictionary.class]?candidate[@"content"]:nil;
            NSArray *parts=[content[@"parts"] isKindOfClass:NSArray.class]?content[@"parts"]:nil;
            NSMutableArray *textParts=[NSMutableArray array];
            for(id partObject in parts) if([partObject isKindOfClass:NSDictionary.class] && [partObject[@"text"] isKindOfClass:NSString.class]) [textParts addObject:partObject[@"text"]];
            NSString *generatedText=[textParts componentsJoinedByString:@"\n"];
            NSDictionary *apiError=[json[@"error"] isKindOfClass:NSDictionary.class]?json[@"error"]:nil;
            NSInteger statusCode=[response isKindOfClass:NSHTTPURLResponse.class]?((NSHTTPURLResponse *)response).statusCode:0;
            NSString *fallback=apiError[@"message"]?:[NSString stringWithFormat:@"Gemini request failed (HTTP %ld).",(long)statusCode];
            [self setResponseText:generatedText.length?generatedText:fallback];
        });
    }] resume];
}

- (void)presentFromWindow:(UIWindow *)window {
    self.host=window;
    self.view.frame=window.bounds;
    [window addSubview:self.view];
    self.view.alpha=0;
    self.panel.transform=CGAffineTransformMakeScale(0.975,0.975);
    [UIView animateWithDuration:0.28 delay:0 usingSpringWithDamping:0.9 initialSpringVelocity:0.25 options:UIViewAnimationOptionCurveEaseOut animations:^{
        self.view.alpha=1;
        self.panel.transform=CGAffineTransformIdentity;
    } completion:nil];
}

- (void)close {
    [self.prompt resignFirstResponder];
    [self.keyField resignFirstResponder];
    [[FABLEDIslandController shared] setAssistantInteractiveView:nil];
    [UIView animateWithDuration:0.18 animations:^{
        self.view.alpha=0;
        self.panel.transform=CGAffineTransformMakeScale(0.985,0.985);
    } completion:^(BOOL finished){[self.view removeFromSuperview];}];
}
@end
