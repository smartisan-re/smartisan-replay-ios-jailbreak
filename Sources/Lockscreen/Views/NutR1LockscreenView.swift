import UIKit

// Reference: smartisan-replay/apps/lock-screen/src/components/LockScreen720.
// Original: KeyguardSmartisan keyguard_host_view_trident.xml / SlideBar.java (7.2.0.3).
final class NutR1LockscreenView: SlideBarLockscreenView {
    private let timeLabel = UILabel()
    private let periodLabel = UILabel()
    private let weekdayLabel = UILabel()
    private let dateLabel = UILabel()
    private let allStretchConstraints: [NSLayoutConstraint]
    private let bottomStretchConstraints: [NSLayoutConstraint]

    private static let fonts = Result {
        (time: try LockscreenResources.font("SmartisanClock-Light", size: 30 * 1.25),
         period: try LockscreenResources.font("SmartisanClock-Light", size: 29.299988 * 1.25),
         date: try LockscreenResources.font("Smartisan_Compact-Bold", size: 9 * 1.25))
    }
    private static let darkBackground = Result { try loadBackground(suffix: "") }
    private static let lightBackground = Result { try loadBackground(suffix: "Light") }

    private static func loadBackground(suffix: String) throws -> [UIImage] {
        // slidebar_bg_trident.9.png, split once into its six original vertical bands.
        // Each band preserves 90px on either side; only its horizontal middle stretches.
        try (1...6).map { index in
            try LockscreenResources.image("NutR1/BarBackground\(suffix)\(index)").resizableImage(
                withCapInsets: UIEdgeInsets(top: 0, left: 30, bottom: 0, right: 30), resizingMode: .stretch)
        }
    }

    init(appearance: LockscreenAppearance) throws {
        let fonts = try Self.fonts.get()
        let background = try (appearance == .dark ? Self.darkBackground : Self.lightBackground).get()
        let bands = background.map { UIImageView(image: $0) }
        let barBackground = UIStackView(arrangedSubviews: bands)
        barBackground.axis = .vertical
        // Without a bottom safe area, preserve the original Nine-patch stretch ratio: 62:2:61.
        allStretchConstraints = [
            bands[1].heightAnchor.constraint(equalTo: bands[5].heightAnchor, multiplier: 62.0 / 61.0),
            bands[3].heightAnchor.constraint(equalTo: bands[5].heightAnchor, multiplier: 2.0 / 61.0)
        ]
        // With a bottom safe area, keep the first two stretch bands fixed; only the last grows.
        bottomStretchConstraints = [
            bands[1].heightAnchor.constraint(equalToConstant: 62.0 / 3.0),
            bands[3].heightAnchor.constraint(equalToConstant: 2.0 / 3.0)
        ]
        try super.init(background: barBackground, appearance: appearance)
        NSLayoutConstraint.activate([
            bands[0].heightAnchor.constraint(equalToConstant: 8.0 / 3.0),
            bands[2].heightAnchor.constraint(equalToConstant: 13.0 / 3.0),
            bands[4].heightAnchor.constraint(equalToConstant: 13.0 / 3.0)
        ] + allStretchConstraints)
        let timeGroup = UIStackView(arrangedSubviews: [timeLabel, periodLabel])
        timeGroup.axis = .horizontal
        timeGroup.alignment = .top
        timeGroup.spacing = 8 * 1.25
        let calendar = UIStackView(arrangedSubviews: [weekdayLabel, dateLabel])
        calendar.axis = .horizontal
        calendar.alignment = .firstBaseline
        calendar.spacing = 4 * 1.25

        timeLabel.font = fonts.time
        periodLabel.font = fonts.period
        for label in [timeLabel, periodLabel] {
            label.textColor = appearance == .dark
                ? UIColor.white.withAlphaComponent(0.8)
                : UIColor.black.withAlphaComponent(158.0 / 255.0)
        }
        for label in [weekdayLabel, dateLabel] {
            label.font = fonts.date
            label.textColor = appearance == .dark
                ? UIColor.white.withAlphaComponent(0.4)
                : UIColor.black.withAlphaComponent(76.0 / 255.0)
        }

        clockContainer.addSubview(timeGroup)
        clockContainer.addSubview(calendar)
        for view in [timeGroup, calendar] {
            view.translatesAutoresizingMaskIntoConstraints = false
        }
        NSLayoutConstraint.activate([
            clockContainer.trailingAnchor.constraint(equalTo: bar.trailingAnchor),
            timeGroup.centerXAnchor.constraint(equalTo: clockContainer.centerXAnchor),
            timeGroup.topAnchor.constraint(equalTo: clockContainer.topAnchor, constant: 8 * 1.25),
            calendar.leadingAnchor.constraint(equalTo: timeGroup.trailingAnchor, constant: 8 * 1.25),
            calendar.topAnchor.constraint(equalTo: clockContainer.topAnchor, constant: 15 * 1.25)
        ])
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func safeAreaInsetsDidChange() {
        super.safeAreaInsetsDidChange()
        if safeAreaInsets.bottom > 0 {
            NSLayoutConstraint.deactivate(allStretchConstraints)
            NSLayoutConstraint.activate(bottomStretchConstraints)
        } else {
            NSLayoutConstraint.deactivate(bottomStretchConstraints)
            NSLayoutConstraint.activate(allStretchConstraints)
        }
    }

    func update(time: String, period: String?, weekday: String, date: String) {
        timeLabel.text = time
        periodLabel.text = period
        periodLabel.isHidden = period == nil
        weekdayLabel.text = weekday
        dateLabel.text = date
    }
}
