#import <Orion/Orion.h>
#import "Tweak.h"
#if defined(THEOS_PACKAGE_SCHEME_ROOTHIDE)
#import <roothide.h>
#else
#import <rootless.h>
#endif

@interface SBBacklightController : NSObject
+ (instancetype)sharedInstance;
- (BOOL)screenIsOn;
@end

BOOL SmartisanReplayScreenIsOn(void) {
    return [[NSClassFromString(@"SBBacklightController") sharedInstance] screenIsOn];
}

NSURL *SmartisanReplayResourcesURL(void) {
    NSString *path = @"/Library/Application Support/SmartisanReplay/SmartisanReplay.bundle";
#if defined(THEOS_PACKAGE_SCHEME_ROOTHIDE)
    path = jbroot(path);
#else
    path = ROOT_PATH_NS(path);
#endif
    return [NSURL fileURLWithPath:path isDirectory:YES];
}

__attribute__((constructor)) static void init() {
    orion_init();
}
