#import <UIKit/UIKit.h>
#import "FABLEPreferences.h"
#import "FABLEDIslandController.h"

%group FABLESpringBoard
%hook SpringBoard
- (void)applicationDidFinishLaunching:(id)application {
    %orig;
    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(1.0 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
        [[FABLEDIslandController shared] installIfNeeded];
    });
}
%end
%end

%ctor {
    @autoreleasepool {
        if ([NSBundle.mainBundle.bundleIdentifier isEqualToString:@"com.apple.springboard"]) {
            %init(FABLESpringBoard);
        }
    }
}
