#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN
@interface FABLEPreferences : NSObject
+ (instancetype)shared;
@property (nonatomic, readonly) BOOL enabled;
@property (nonatomic, readonly) BOOL islandEnabled;
@property (nonatomic, readonly) BOOL glassEnabled;
- (void)reload;
@end
NS_ASSUME_NONNULL_END
