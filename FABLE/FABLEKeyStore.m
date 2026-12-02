#import "FABLEKeyStore.h"
#import <Security/Security.h>
static NSString * const kService=@"com.fable.ios27.gemini";
@implementation FABLEKeyStore
+ (void)saveGeminiKey:(NSString *)key {
 [self deleteGeminiKey]; if(key.length==0)return;
 NSData *data=[key dataUsingEncoding:NSUTF8StringEncoding];
 NSDictionary *q=@{(__bridge id)kSecClass:(__bridge id)kSecClassGenericPassword,(__bridge id)kSecAttrService:kService,(__bridge id)kSecAttrAccount:@"api-key",(__bridge id)kSecValueData:data,(__bridge id)kSecAttrAccessible:(__bridge id)kSecAttrAccessibleAfterFirstUnlockThisDeviceOnly};
 SecItemAdd((__bridge CFDictionaryRef)q,NULL);
}
+ (NSString *)geminiKey {
 NSDictionary *q=@{(__bridge id)kSecClass:(__bridge id)kSecClassGenericPassword,(__bridge id)kSecAttrService:kService,(__bridge id)kSecAttrAccount:@"api-key",(__bridge id)kSecReturnData:@YES,(__bridge id)kSecMatchLimit:(__bridge id)kSecMatchLimitOne};
 CFTypeRef result=NULL;OSStatus s=SecItemCopyMatching((__bridge CFDictionaryRef)q,&result);
 if(s!=errSecSuccess||!result)return nil;
 NSData *d=CFBridgingRelease(result);return [[NSString alloc]initWithData:d encoding:NSUTF8StringEncoding];
}
+ (void)deleteGeminiKey {
 NSDictionary *q=@{(__bridge id)kSecClass:(__bridge id)kSecClassGenericPassword,(__bridge id)kSecAttrService:kService,(__bridge id)kSecAttrAccount:@"api-key"};
 SecItemDelete((__bridge CFDictionaryRef)q);
}
@end
