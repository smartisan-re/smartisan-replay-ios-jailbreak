import UIKit

// Shared R1 / Classic frame, filters and SlideBar animation. Content is 53 * 1.25pt tall;
// the background extends through the bottom safe area.
class SlideBarLockscreenView: UIView {
    let bar = UIView()
    let clockContainer = UIView()

    // KeyguardSmartisan 7.2.0.3: slidebar_bg_shadow.png / status_bar_blur.png (xxhdpi).
    private static let shadowImage = Result { try LockscreenResources.image("SlideBar/BarShadow") }
    private static let darkOverlay = Result { try LockscreenResources.image("SlideBar/TopOverlay") }
    private static let lightOverlay = Result { try LockscreenResources.image("SlideBar/TopOverlayLight") }

    init(background: UIView, appearance: LockscreenAppearance) throws {
        let overlay = try (appearance == .dark ? Self.darkOverlay : Self.lightOverlay).get()
        super.init(frame: .zero)
        isUserInteractionEnabled = false
        isOpaque = false
        backgroundColor = .clear
        clipsToBounds = true

        // System blur approximates the original filter; wallpaper geometry stays untouched.
        let topBlur = UIVisualEffectView(effect: UIBlurEffect(style: appearance == .dark ? .dark : .light))
        let topOverlay = UIImageView(image: overlay)
        topBlur.contentView.addSubview(topOverlay)
        let shadow = UIImageView(image: try Self.shadowImage.get())
        let barBlur = UIVisualEffectView(effect: UIBlurEffect(style: appearance == .dark ? .dark : .light))
        addSubview(topBlur)
        addSubview(shadow)
        addSubview(bar)
        bar.addSubview(barBlur)
        bar.addSubview(background)
        bar.addSubview(clockContainer)
        for view in [topBlur, topOverlay, shadow, bar, barBlur, background, clockContainer] {
            view.translatesAutoresizingMaskIntoConstraints = false
        }
        // Height = max(top safe-area inset + 1pt, 23pt + 1pt).
        // The extra 1pt accounts for the bottom border in the TopOverlay image.
        let topBackgroundBottom = topBlur.bottomAnchor.constraint(equalTo: safeAreaLayoutGuide.topAnchor, constant: 1)
        topBackgroundBottom.priority = UILayoutPriority(999)
        NSLayoutConstraint.activate([
            topBlur.topAnchor.constraint(equalTo: topAnchor),
            topBlur.leadingAnchor.constraint(equalTo: leadingAnchor),
            topBlur.trailingAnchor.constraint(equalTo: trailingAnchor),
            topBackgroundBottom,
            topBlur.heightAnchor.constraint(greaterThanOrEqualToConstant: 23 + 1),
            topOverlay.topAnchor.constraint(equalTo: topBlur.contentView.topAnchor),
            topOverlay.leadingAnchor.constraint(equalTo: topBlur.contentView.leadingAnchor),
            topOverlay.trailingAnchor.constraint(equalTo: topBlur.contentView.trailingAnchor),
            topOverlay.bottomAnchor.constraint(equalTo: topBlur.contentView.bottomAnchor),
            shadow.leadingAnchor.constraint(equalTo: leadingAnchor),
            shadow.trailingAnchor.constraint(equalTo: trailingAnchor),
            shadow.bottomAnchor.constraint(equalTo: bottomAnchor, constant: 17.0 / 3.0),
            shadow.heightAnchor.constraint(equalToConstant: 9),
            bar.leadingAnchor.constraint(equalTo: leadingAnchor),
            bar.trailingAnchor.constraint(equalTo: trailingAnchor),
            bar.bottomAnchor.constraint(equalTo: bottomAnchor, constant: 10.0 / 3.0),
            bar.topAnchor.constraint(equalTo: safeAreaLayoutGuide.bottomAnchor, constant: -(53 * 1.25 - 3)),
            barBlur.leadingAnchor.constraint(equalTo: bar.leadingAnchor),
            barBlur.trailingAnchor.constraint(equalTo: bar.trailingAnchor),
            barBlur.bottomAnchor.constraint(equalTo: bar.bottomAnchor),
            barBlur.topAnchor.constraint(equalTo: bar.topAnchor, constant: 2),
            background.topAnchor.constraint(equalTo: bar.topAnchor),
            background.leadingAnchor.constraint(equalTo: bar.leadingAnchor),
            background.trailingAnchor.constraint(equalTo: bar.trailingAnchor),
            background.bottomAnchor.constraint(equalTo: bar.bottomAnchor),
            clockContainer.topAnchor.constraint(equalTo: bar.topAnchor),
            clockContainer.leadingAnchor.constraint(equalTo: bar.leadingAnchor),
            clockContainer.heightAnchor.constraint(equalToConstant: 53 * 1.25)
        ])
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    func startAnimating() {
        guard !UIAccessibility.isReduceMotionEnabled else { return }
        let lift = breathingAnimation(keyPath: "transform.translation.y", from: 0, to: -10.0 / 3.0)
        let clockLift = breathingAnimation(keyPath: "transform.translation.y", from: 0, to: 5.0 / 3.0)
        let scale = breathingAnimation(keyPath: "transform.scale", from: 1, to: 1.025)
        let start = CACurrentMediaTime()
        lift.beginTime = bar.layer.convertTime(start, from: nil)
        clockLift.beginTime = clockContainer.layer.convertTime(start, from: nil)
        scale.beginTime = clockLift.beginTime
        bar.layer.add(lift, forKey: "breathing")
        clockContainer.layer.add(clockLift, forKey: "breathingTranslation")
        clockContainer.layer.add(scale, forKey: "breathingScale")
    }

    func stopAnimating() {
        bar.layer.removeAnimation(forKey: "breathing")
        clockContainer.layer.removeAnimation(forKey: "breathingTranslation")
        clockContainer.layer.removeAnimation(forKey: "breathingScale")
    }
}
