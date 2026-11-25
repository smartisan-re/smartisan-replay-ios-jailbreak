import Foundation
import Orion

struct SmartisanReplay: Tweak {
    init() {
        CFNotificationCenterAddObserver(
            CFNotificationCenterGetDarwinNotifyCenter(), nil,
            { _, _, _, _, _ in
                DispatchQueue.main.async {
                    if reloadPreferences() {
                        refreshLockscreen()
                    }
                }
            },
            PreferenceDomain.changedNotification as CFString,
            nil, .deliverImmediately
        )
        _ = reloadPreferences()
        if #available(iOS 16, *) {
            iOS16Features().activate()
        } else {
            iOS14And15Features().activate()
        }
        VersionNeutralFeatures().activate()
    }
}
