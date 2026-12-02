#import "FABLEIntelligenceController.h"
#import "FABLEGlassSurface.h"
#import "FABLEKeyStore.h"
#import "FABLEDIslandController.h"

@interface FABLEIntelligenceController () <UITextFieldDelegate>
@property(nonatomic,strong)FABLEGlassSurface *panel;
@property(nonatomic,strong)UIView *orb;
@property(nonatomic,strong)UILabel *response;
@property(nonatomic,strong)UIScrollView *responseScroll;
@property(nonatomic,strong)UITextField *prompt;
@property(nonatomic,strong)UITextField *keyField;
@property(nonatomic,strong)UIButton *send;
@property(nonatomic,weak)UIWindow *host;
@end
@implementation FABLEIntelligenceController
+ (instancetype)shared {static id x;static dispatch_once_t once;dispatch_once(&once,^{x=[self new];});return x;}
- (void)loadView {
 self.view=[[UIView alloc]initWithFrame:UIScreen.mainScreen.bounds];self.view.backgroundColor=[UIColor colorWithWhite:0 alpha:0.5];
 CGFloat w=MIN(350,self.view.bounds.size.width-24),h=MIN(570,self.view.bounds.size.height-50);
 self.panel=[[FABLEGlassSurface alloc]initWithFrame:CGRectMake((self.view.bounds.size.width-w)/2,(self.view.bounds.size.height-h)/2,w,h)];self.panel.cornerRadius=30;self.panel.tintColor=[UIColor colorWithWhite:0.92 alpha:0.2];[self.panel applyMaterial];[self.view addSubview:self.panel];
 UILabel *title=[[UILabel alloc]initWithFrame:CGRectMake(20,16,w-60,28)];title.text=@"Apple Intelligence & Siri";title.font=[UIFont systemFontOfSize:18 weight:UIFontWeightBold];title.textColor=UIColor.labelColor;[self.panel addSubview:title];
 UIButton *close=[UIButton buttonWithType:UIButtonTypeSystem];close.frame=CGRectMake(w-48,12,32,32);[close setImage:[UIImage systemImageNamed:@"xmark.circle.fill"] forState:UIControlStateNormal];[close addTarget:self action:@selector(close) forControlEvents:UIControlEventTouchUpInside];[self.panel addSubview:close];
 self.orb=[[UIView alloc]initWithFrame:CGRectMake((w-142)/2,65,142,142)];self.orb.layer.cornerRadius=71;self.orb.backgroundColor=[UIColor colorWithRed:0.25 green:0.48 blue:0.98 alpha:0.26];self.orb.layer.borderWidth=1;self.orb.layer.borderColor=[UIColor colorWithWhite:1 alpha:0.7].CGColor;self.orb.layer.shadowColor=[UIColor systemBlueColor].CGColor;self.orb.layer.shadowOpacity=0.7;self.orb.layer.shadowRadius=28;[self.panel addSubview:self.orb];
 CAGradientLayer *glow=[CAGradientLayer layer];glow.frame=self.orb.bounds;glow.cornerRadius=71;glow.colors=@[(id)[UIColor colorWithRed:0.3 green:0.65 blue:1 alpha:0.95].CGColor,(id)[UIColor colorWithRed:0.65 green:0.38 blue:1 alpha:0.72].CGColor,(id)[UIColor colorWithRed:0.18 green:0.85 blue:0.9 alpha:0.7].CGColor];glow.startPoint=CGPointMake(0.1,0.1);glow.endPoint=CGPointMake(0.9,0.9);[self.orb.layer insertSublayer:glow atIndex:0];
 CABasicAnimation *pulse=[CABasicAnimation animationWithKeyPath:@"transform.scale"];pulse.fromValue=@0.96;pulse.toValue=@1.04;pulse.duration=2.1;pulse.autoreverses=YES;pulse.repeatCount=HUGE_VALF;[self.orb.layer addAnimation:pulse forKey:@"fable.orb.pulse"];
 self.responseScroll=[[UIScrollView alloc]initWithFrame:CGRectMake(18,214,w-36,136)];self.responseScroll.backgroundColor=[UIColor colorWithWhite:1 alpha:0.06];self.responseScroll.layer.cornerRadius=13;self.responseScroll.alwaysBounceVertical=YES;self.responseScroll.showsVerticalScrollIndicator=YES;[self.panel addSubview:self.responseScroll];
 self.response=[[UILabel alloc]initWithFrame:CGRectMake(10,8,w-56,120)];self.response.numberOfLines=0;self.response.textAlignment=NSTextAlignmentLeft;self.response.font=[UIFont systemFontOfSize:13];self.response.textColor=UIColor.secondaryLabelColor;[self.responseScroll addSubview:self.response];[self setResponseText:@"FABLE Intelligence\nConnect a Gemini API key to enable online responses. The interface remains available offline."];
 self.prompt=[[UITextField alloc]initWithFrame:CGRectMake(18,360,w-36,42)];self.prompt.placeholder=@"Ask FABLE…";self.prompt.backgroundColor=[UIColor colorWithWhite:1 alpha:0.13];self.prompt.layer.cornerRadius=14;self.prompt.leftView=[[UIView alloc]initWithFrame:CGRectMake(0,0,12,1)];self.prompt.leftViewMode=UITextFieldViewModeAlways;self.prompt.textColor=UIColor.labelColor;self.prompt.returnKeyType=UIReturnKeySend;self.prompt.delegate=self;[self.panel addSubview:self.prompt];
 self.keyField=[[UITextField alloc]initWithFrame:CGRectMake(18,412,w-36,38)];self.keyField.placeholder=@"Gemini API key (stored in iOS Keychain)";self.keyField.secureTextEntry=YES;self.keyField.font=[UIFont systemFontOfSize:11];self.keyField.backgroundColor=[UIColor colorWithWhite:1 alpha:0.1];self.keyField.layer.cornerRadius=12;self.keyField.leftView=[[UIView alloc]initWithFrame:CGRectMake(0,0,10,1)];self.keyField.leftViewMode=UITextFieldViewModeAlways;self.keyField.textColor=UIColor.labelColor;self.keyField.delegate=self;[self.panel addSubview:self.keyField];
 UIButton *save=[UIButton buttonWithType:UIButtonTypeSystem];save.frame=CGRectMake(18,458,w-36,32);[save setTitle:@"Save API key securely" forState:UIControlStateNormal];[save setTitleColor:UIColor.systemBlueColor forState:UIControlStateNormal];[save addTarget:self action:@selector(saveKey) forControlEvents:UIControlEventTouchUpInside];[self.panel addSubview:save];
 self.send=[UIButton buttonWithType:UIButtonTypeSystem];self.send.frame=CGRectMake(18,h-48,w-36,36);self.send.backgroundColor=[UIColor colorWithRed:0.12 green:0.48 blue:0.98 alpha:1];self.send.layer.cornerRadius=14;[self.send setTitle:@"Ask Gemini" forState:UIControlStateNormal];[self.send setTitleColor:UIColor.whiteColor forState:UIControlStateNormal];[self.send addTarget:self action:@selector(sendPrompt) forControlEvents:UIControlEventTouchUpInside];[self.panel addSubview:self.send];
 }
- (void)setResponseText:(NSString *)text {
 self.response.text=text?:@"";
 CGFloat width=MAX(1.0,self.responseScroll.bounds.size.width-20.0);
 CGSize size=[self.response sizeThatFits:CGSizeMake(width,CGFLOAT_MAX)];
 CGFloat height=MAX(self.responseScroll.bounds.size.height-16.0,size.height);
 self.response.frame=CGRectMake(10,8,width,height);
 self.responseScroll.contentSize=CGSizeMake(self.responseScroll.bounds.size.width,height+16.0);
 [self.responseScroll setContentOffset:CGPointZero animated:NO];
}
- (BOOL)textFieldShouldReturn:(UITextField *)textField {
 if(textField==self.prompt){[textField resignFirstResponder];[self sendPrompt];}
 else if(textField==self.keyField){[textField resignFirstResponder];[self saveKey];}
 return YES;
}
- (void)saveKey {NSString *key=self.keyField.text?:@"";[FABLEKeyStore saveGeminiKey:key];self.keyField.text=@"";[self setResponseText:@"API key saved in the device Keychain. FABLE's interface works offline; Gemini replies require an internet connection."];}
- (void)sendPrompt {
 NSString *key=[FABLEKeyStore geminiKey];NSString *prompt=self.prompt.text;
 if(key.length==0){[self setResponseText:@"Add your Gemini API key first."];return;}
 if(prompt.length==0)return;
 self.send.enabled=NO;[self setResponseText:@"Connecting to Gemini…"];
 NSURL *url=[NSURL URLWithString:@"https://generativelanguage.googleapis.com/v1beta/models/gemini-3.8-flash:generateContent"];
 NSDictionary *body=@{@"contents":@[@{@"parts":@[@{@"text":prompt}]}]};
 NSMutableURLRequest *request=[NSMutableURLRequest requestWithURL:url];request.HTTPMethod=@"POST";request.timeoutInterval=35;request.HTTPBody=[NSJSONSerialization dataWithJSONObject:body options:0 error:nil];[request setValue:@"application/json" forHTTPHeaderField:@"Content-Type"];
 [request setValue:key forHTTPHeaderField:@"x-goog-api-key"];
 [[[NSURLSession sharedSession] dataTaskWithRequest:request completionHandler:^(NSData *data,NSURLResponse *response,NSError *error){
  dispatch_async(dispatch_get_main_queue(),^{self.send.enabled=YES;
   if(error){[self setResponseText:[NSString stringWithFormat:@"Network error: %@",error.localizedDescription]];return;}
   NSDictionary *json=data?[NSJSONSerialization JSONObjectWithData:data options:NSJSONReadingMutableContainers error:nil]:nil;
   NSArray *candidates=[json[@"candidates"] isKindOfClass:NSArray.class]?json[@"candidates"]:nil;
   NSDictionary *candidate=candidates.count && [candidates.firstObject isKindOfClass:NSDictionary.class]?candidates.firstObject:nil;
   NSDictionary *content=[candidate[@"content"] isKindOfClass:NSDictionary.class]?candidate[@"content"]:nil;
   NSArray *parts=[content[@"parts"] isKindOfClass:NSArray.class]?content[@"parts"]:nil;
   NSMutableArray *textParts=[NSMutableArray array];
   for(id partObject in parts){if([partObject isKindOfClass:NSDictionary.class] && [partObject[@"text"] isKindOfClass:NSString.class]) [textParts addObject:partObject[@"text"]];}
   NSString *generatedText=[textParts componentsJoinedByString:@"\n"];
   NSDictionary *apiError=[json[@"error"] isKindOfClass:NSDictionary.class]?json[@"error"]:nil;
   NSInteger statusCode=[response isKindOfClass:NSHTTPURLResponse.class]?((NSHTTPURLResponse *)response).statusCode:0;
   NSString *fallback=apiError[@"message"]?:[NSString stringWithFormat:@"Gemini request failed (HTTP %ld).",(long)statusCode];
   [self setResponseText:generatedText.length?generatedText:fallback];
  });
 }] resume];
}
- (void)presentFromWindow:(UIWindow *)window {self.host=window;self.view.frame=window.bounds;[window addSubview:self.view];self.view.alpha=0;[UIView animateWithDuration:0.3 animations:^{self.view.alpha=1;}];}
- (void)close {[self.prompt resignFirstResponder];[self.keyField resignFirstResponder];[[FABLEDIslandController shared] setAssistantInteractiveView:nil];[UIView animateWithDuration:0.2 animations:^{self.view.alpha=0;} completion:^(BOOL f){[self.view removeFromSuperview];}];}
@end
