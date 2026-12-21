import Orion
import UIKit
import os

struct iOS16Features: HookGroup {}
struct iOS14And15Features: HookGroup {}
struct VersionNeutralFeatures: HookGroup {}

private let systemTimeViews = NSHashTable<UIView>.weakObjects()
private let pageDotsViews = NSHashTable<UIView>.weakObjects()
private let unlockHintViews = NSHashTable<UIView>.weakObjects()
private let lockscreenLogger = Logger(subsystem: PreferenceDomain.identifier, category: "Lockscreen")
private let lockIconViews = NSHashTable<UIView>.weakObjects()
private let hiddenSystemViews = NSMapTable<UIView, NSNumber>.weakToStrongObjects()
private let lockscreenHosts = NSHashTable<UIViewController>.weakObjects()

private func setSystemViewHidden(_ view: UIView, hidden: Bool) {
    if hidden {
        if hiddenSystemViews.object(forKey: view) == nil {
            hiddenSystemViews.setObject(NSNumber(value: view.isHidden), forKey: view)
        }
        view.isHidden = true
    } else if let wasHidden = hiddenSystemViews.object(forKey: view) {
        view.isHidden = wasHidden.boolValue
        hiddenSystemViews.removeObject(forKey: view)
    }
}

private func updateSystemTimeView(_ view: UIView) {
    systemTimeViews.add(view)
    setSystemViewHidden(view, hidden: lockscreenStyle != nil)
}

private func updateLockscreen(_ host: UIViewController) {
    let controller = host.children.first { $0 is LockscreenViewController } as? LockscreenViewController
    if controller?.style == lockscreenStyle && controller?.appearance == lockscreenAppearance { return }
    if let controller = controller {
        controller.willMove(toParent: nil)
        controller.view.removeFromSuperview()
        controller.removeFromParent()
    }
    guard let style = lockscreenStyle else { return }
    do {
        let controller = try LockscreenViewController(style: style, appearance: lockscreenAppearance)
        host.addChild(controller)
        controller.view.translatesAutoresizingMaskIntoConstraints = false
        host.view.addSubview(controller.view)
        NSLayoutConstraint.activate([
            controller.view.topAnchor.constraint(equalTo: host.view.topAnchor),
            controller.view.leadingAnchor.constraint(equalTo: host.view.leadingAnchor),
            controller.view.trailingAnchor.constraint(equalTo: host.view.trailingAnchor),
            controller.view.bottomAnchor.constraint(equalTo: host.view.bottomAnchor)
        ])
        controller.didMove(toParent: host)
    } catch {
        lockscreenLogger.error("Failed to update lockscreen: \(String(describing: error), privacy: .public)")
    }
}

func refreshLockscreen() {
    for view in systemTimeViews.allObjects {
        setSystemViewHidden(view, hidden: lockscreenStyle != nil)
    }
    for view in pageDotsViews.allObjects {
        setSystemViewHidden(view, hidden: lockscreenStyle?.hidesPageDots == true)
    }
    for view in lockIconViews.allObjects {
        setSystemViewHidden(view, hidden: lockscreenStyle?.hidesLockIcon == true)
    }
    for view in unlockHintViews.allObjects {
        setSystemViewHidden(view, hidden: lockscreenStyle?.hidesPageDots == true)
    }
    for host in lockscreenHosts.allObjects {
        updateLockscreen(host)
    }
}

class iOS16_LSTimeHook : ClassHook<UIView> {
    typealias Group = iOS16Features
    static let targetName = "CSProminentDisplayView"

    func didMoveToWindow() {
        orig.didMoveToWindow()
        updateSystemTimeView(target.subviews[1])
    }
}

class iOS14And15_LSTimeHook : ClassHook<UIView> {
    typealias Group = iOS14And15Features
    static let targetName = "SBFLockScreenDateView"

    func didMoveToWindow() {
        orig.didMoveToWindow()
        updateSystemTimeView(target)
    }
}

class LSPageDotsHook: ClassHook<UIView> {
    typealias Group = VersionNeutralFeatures
    static let targetName = "CSPageControl"

    func didMoveToWindow() {
        orig.didMoveToWindow()
        pageDotsViews.add(target)
        setSystemViewHidden(target, hidden: lockscreenStyle?.hidesPageDots == true)
    }
}

class ProudLockHook: ClassHook<UIView> {
    typealias Group = VersionNeutralFeatures
    static let targetName = "SBUIProudLockIconView"

    func didMoveToWindow() {
        orig.didMoveToWindow()
        lockIconViews.add(target)
        setSystemViewHidden(target, hidden: lockscreenStyle?.hidesLockIcon == true)
    }
}

class UnlockHintsHook: ClassHook<UIView> {
    typealias Group = VersionNeutralFeatures
    static let targetName = "CSTeachableMomentsContainerView"

    func _layoutHomeAffordanceContainer() {
        orig._layoutHomeAffordanceContainer()
        if let view = target.value(forKey: "homeAffordanceContainerView") as! UIView? {
            unlockHintViews.add(view)
            setSystemViewHidden(view, hidden: lockscreenStyle?.hidesPageDots == true)
        }
    }

    func _layoutCallToActionLabel() {
        orig._layoutCallToActionLabel()
        if let view = target.value(forKey: "callToActionLabel") as! UIView? {
            unlockHintViews.add(view)
            setSystemViewHidden(view, hidden: lockscreenStyle?.hidesPageDots == true)
        }
    }
}

// Home-button unlock hints live in the fixed footer, separate from gesture hints.
class HomeButtonUnlockHintsHook: ClassHook<UIView> {
    typealias Group = VersionNeutralFeatures
    static let targetName = "CSFixedFooterView"

    func _layoutCallToActionView() {
        orig._layoutCallToActionView()
        if let view = target.value(forKey: "callToActionShakeView") as! UIView? {
            unlockHintViews.add(view)
            setSystemViewHidden(view, hidden: lockscreenStyle?.hidesPageDots == true)
        }
    }
}

class LockscreenHostHook: ClassHook<UIViewController> {
    typealias Group = VersionNeutralFeatures
    static let targetName = "CSMainPageContentViewController"

    func viewDidLoad() {
        orig.viewDidLoad()
        lockscreenHosts.add(target)
        updateLockscreen(target)
    }
}

class LockscreenBacklightHook: ClassHook<NSObject> {
    typealias Group = VersionNeutralFeatures
    static let targetName = "SBBacklightController"

    func _notifyObserversWillAnimateToFactor(_ factor: Float, source: Int64) {
        // Update synchronously before the backlight change request is submitted.
        for host in lockscreenHosts.allObjects {
            for case let controller as LockscreenViewController in host.children {
                controller.screenWillChange(isOn: factor > 0)
            }
        }
        orig._notifyObserversWillAnimateToFactor(factor, source: source)
    }
}
