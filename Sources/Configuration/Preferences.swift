import Foundation
import os

enum LockscreenStyle: String {
    case nutR2
    case nutR1
    case classic
    case special

    var hidesPageDots: Bool {
        switch self {
        case .nutR2, .nutR1, .classic:
            return true
        case .special:
            return false
        }
    }

    var hidesLockIcon: Bool {
        self == .special
    }
}

private(set) var lockscreenStyle: LockscreenStyle?
private let preferencesLogger = Logger(subsystem: PreferenceDomain.identifier, category: "Preferences")

func reloadPreferences() -> Bool {
    let domain = PreferenceDomain.identifier as CFString
    guard CFPreferencesAppSynchronize(domain) else {
        preferencesLogger.error("Failed to reload preferences.")
        return false
    }
    if let value = CFPreferencesCopyAppValue("lockscreenStyle" as CFString, domain) {
        lockscreenStyle = LockscreenStyle(rawValue: value as! String)!
    } else {
        lockscreenStyle = nil
    }
    return true
}
