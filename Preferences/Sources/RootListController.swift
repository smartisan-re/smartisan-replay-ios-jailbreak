import Preferences
import UIKit

class RootListController: PreferencesListController {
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

    @objc private func openLink(_ specifier: PSSpecifier) {
        let url = URL(string: specifier.property(forKey: "url") as! String)!
        UIApplication.shared.open(url)
    }
}
