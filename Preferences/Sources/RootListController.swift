import Preferences
import UIKit
import Foundation
import os

class RootListController: PSListController {
    private static let logger = Logger(subsystem: PreferenceDomain.identifier, category: "Preferences")

    private func localized(_ key: String) -> String {
        Bundle(for: RootListController.self).localizedString(forKey: key, value: nil, table: nil)
    }

    override var specifiers: NSMutableArray? {
        get {
            if let specifiers = value(forKey: "_specifiers") as! NSMutableArray? {
                return specifiers
            } else {
                let specifiers = loadSpecifiers(fromPlistName: "Root", target: self)
                for specifier in specifiers as! [PSSpecifier] {
                    if let name = specifier.name {
                        specifier.name = localized(name)
                    }
                    if let footer = specifier.property(forKey: "footerText") as! String? {
                        specifier.setProperty(localized(footer), forKey: "footerText")
                    }
                    if let titles = specifier.titleDictionary as! [AnyHashable: String]? {
                        specifier.titleDictionary = titles.mapValues { localized($0) }
                    }
                    if let titles = specifier.shortTitleDictionary as! [AnyHashable: String]? {
                        specifier.shortTitleDictionary = titles.mapValues { localized($0) }
                    }
                }
                setValue(specifiers, forKey: "_specifiers")
                return specifiers
            }
        }
        set {
            super.specifiers = newValue
        }
    }

    @objc private func openTheme(_ specifier: PSSpecifier) {
        let url = SnowBoardPreferencesURL()
        if !FileManager.default.fileExists(atPath: url.path) {
            UIApplication.shared.open(URL(string: "https://www.sparkdev.me/package/com.spark.snowboard")!)
            return
        }

        let bundle = Bundle(url: url)!
        do {
            try bundle.loadAndReturnError()
        } catch {
            Self.logger.error("Failed to load SnowBoard preferences: \(error.localizedDescription, privacy: .public)")
            return
        }
        let controller = (bundle.principalClass as! PSListController.Type).init()
        controller.specifier = specifier
        controller.parent = self
        controller.root = root
        push(controller, animate: true)
    }

    override func readPreferenceValue(_ specifier: PSSpecifier!) -> Any! {
        let key = specifier.property(forKey: "key") as! String
        return CFPreferencesCopyAppValue(key as CFString, PreferenceDomain.identifier as CFString) ?? "none" as CFString
    }

    override func setPreferenceValue(_ value: Any!, specifier: PSSpecifier!) {
        let key = specifier.property(forKey: "key") as! String
        let domain = PreferenceDomain.identifier as CFString
        let style = value as! String
        CFPreferencesSetAppValue(key as CFString, style == "none" ? nil : style as CFString, domain)
        guard CFPreferencesAppSynchronize(domain) else {
            Self.logger.error("Failed to save preferences.")
            return
        }
        CFNotificationCenterPostNotification(
            CFNotificationCenterGetDarwinNotifyCenter(),
            CFNotificationName(rawValue: PreferenceDomain.changedNotification as CFString),
            nil, nil, true
        )
    }
}
