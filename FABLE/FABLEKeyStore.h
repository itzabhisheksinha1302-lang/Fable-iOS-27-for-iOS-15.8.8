#import <Foundation/Foundation.h>
@interface FABLEKeyStore : NSObject
+ (void)saveGeminiKey:(NSString *)key;
+ (NSString *)geminiKey;
+ (void)deleteGeminiKey;
@end
