#import <UIKit/UIKit.h>

@interface UIViewController (Private)
- (BOOL)_canShowWhileLocked;
@end

NSURL * _Nonnull SmartisanReplayResourcesURL(void);

BOOL SmartisanReplayScreenIsOn(void);
