import Preferences
import UIKit
import Foundation
import os

class PreferencesListController: PSListController {
    var plistName: String { "Root" }
    static let logger = Logger(subsystem: PreferenceDomain.identifier, category: "Preferences")

    private func localized(_ key: String) -> String {
        Bundle(for: PreferencesListController.self).localizedString(forKey: key, value: nil, table: nil)
    }

    override var specifiers: NSMutableArray? {
        get {
            if let specifiers = value(forKey: "_specifiers") as! NSMutableArray? {
                return specifiers
            } else {
                let specifiers = loadSpecifiers(fromPlistName: plistName, target: self)
                if let title = title {
                    self.title = localized(title)
                }
                for specifier in specifiers as! [PSSpecifier] {
                    if let name = specifier.name {
                        specifier.name = localized(name)
                    }
                    if let footer = specifier.property(forKey: "footerText") as! String? {
                        specifier.setProperty(localized(footer), forKey: "footerText")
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
}
