#import "FABLEPreferences.h"

static NSString * const kFABLEDomain = @"com.fable.ios27";
@implementation FABLEPreferences {
    NSDictionary *_values;
}
+ (instancetype)shared {
    static FABLEPreferences *instance;
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{ instance = [FABLEPreferences new]; [instance reload]; });
    return instance;
}
- (void)reload {
    NSUserDefaults *defaults = [[NSUserDefaults alloc] initWithSuiteName:kFABLEDomain];
    _values = [defaults dictionaryRepresentation] ?: @{};
}
- (BOOL)enabled { return _values[@"Enabled"] ? [_values[@"Enabled"] boolValue] : YES; }
- (BOOL)islandEnabled { return _values[@"DynamicIslandEnabled"] ? [_values[@"DynamicIslandEnabled"] boolValue] : YES; }
- (BOOL)glassEnabled { return _values[@"LiquidGlassEnabled"] ? [_values[@"LiquidGlassEnabled"] boolValue] : YES; }
@end
