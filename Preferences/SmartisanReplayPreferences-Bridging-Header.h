#import <Foundation/Foundation.h>
#if defined(THEOS_PACKAGE_SCHEME_ROOTHIDE)
#import <roothide.h>
#else
#import <rootless.h>
#endif

static inline NSURL * _Nonnull SnowBoardPreferencesURL(void) {
    NSString *path = @"/Library/PreferenceBundles/SnowboardPrefs.bundle";
#if defined(THEOS_PACKAGE_SCHEME_ROOTHIDE)
    path = jbroot(path);
#else
    path = ROOT_PATH_NS(path);
#endif
    return [NSURL fileURLWithPath:path isDirectory:YES];
}
