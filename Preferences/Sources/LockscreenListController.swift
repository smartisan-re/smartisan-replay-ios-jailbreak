import Preferences
import UIKit

@objc(LockscreenListController)
class LockscreenListController: PreferencesListController {
    override var plistName: String { "Lockscreen" }

    override func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = super.tableView(tableView, cellForRowAt: indexPath)
        let specifier = specifier(at: indexPath)!
        let value = specifier.property(forKey: "value") as! String
        cell.accessoryType = (readPreferenceValue(specifier) as! String) == value ? .checkmark : .none
        cell.textLabel!.textColor = .label
        return cell
    }

    override func readPreferenceValue(_ specifier: PSSpecifier!) -> Any! {
        let key = specifier.property(forKey: "key") as! String
        return CFPreferencesCopyAppValue(key as CFString, PreferenceDomain.identifier as CFString) ?? specifier.property(forKey: "default")
    }

    override func setPreferenceValue(_ value: Any!, specifier: PSSpecifier!) {
        let key = specifier.property(forKey: "key") as! String
        let domain = PreferenceDomain.identifier as CFString
        let selection = value as! String
        CFPreferencesSetAppValue(key as CFString, key == "lockscreenStyle" && selection == "none" ? nil : selection as CFString, domain)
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

    @objc private func selectOption(_ specifier: PSSpecifier) {
        setPreferenceValue(specifier.property(forKey: "value"), specifier: specifier)
        table.reloadData()
    }
}
