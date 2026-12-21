import UIKit

// Reference: smartisan-replay/apps/lock-screen/src/components/LockScreen853.
// Original: KeyguardSmartisan tpage_time_layout.xml and MainPageAnimHelper.java (8.5.3).
final class NutR2LockscreenView: UIView {
    private let timeLabel = UILabel()
    private let periodLabel = UILabel()
    private let weekdayLabel = UILabel()
    private let dateLabel = UILabel()
    private let timeContainer = UIStackView()

    private static let fonts = Result {
        (time: try LockscreenResources.font("Smartisan_Compact-Regular", size: 30 * 1.25),
         date: try LockscreenResources.font("Smartisan_Compact-Bold", size: 9 * 1.25))
    }

    init(appearance: LockscreenAppearance) throws {
        let fonts = try NutR2LockscreenView.fonts.get()
        super.init(frame: .zero)
        isUserInteractionEnabled = false
        isOpaque = false
        backgroundColor = .clear

        timeLabel.font = fonts.time
        for label in [periodLabel, weekdayLabel, dateLabel] {
            label.font = fonts.date
        }
        for label in [timeLabel, periodLabel, weekdayLabel, dateLabel] {
            label.textColor = appearance == .dark
                ? UIColor.white.withAlphaComponent(230.0 / 255.0)
                : UIColor(white: 69.0 / 255.0, alpha: 1)
            label.textAlignment = .center
        }

        let dateRow = UIStackView(arrangedSubviews: [periodLabel, weekdayLabel, dateLabel])
        dateRow.axis = .horizontal
        dateRow.alignment = .firstBaseline
        dateRow.spacing = 6
        timeContainer.axis = .vertical
        timeContainer.alignment = .center
        timeContainer.addArrangedSubview(dateRow)
        timeContainer.addArrangedSubview(timeLabel)
        timeContainer.translatesAutoresizingMaskIntoConstraints = false
        addSubview(timeContainer)
        NSLayoutConstraint.activate([
            timeContainer.centerXAnchor.constraint(equalTo: centerXAnchor),
            timeContainer.bottomAnchor.constraint(equalTo: safeAreaLayoutGuide.bottomAnchor, constant: -13)
        ])
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    func update(time: String, period: String?, weekday: String, date: String) {
        timeLabel.text = time
        periodLabel.text = period
        periodLabel.isHidden = period == nil
        weekdayLabel.text = weekday
        dateLabel.text = date
    }

    func startAnimating() {
        guard !UIAccessibility.isReduceMotionEnabled else { return }
        let animation = breathingAnimation(keyPath: "transform.scale", from: 1, to: 1.05)
        timeContainer.layer.add(animation, forKey: "breathing")
    }

    func stopAnimating() {
        timeContainer.layer.removeAnimation(forKey: "breathing")
    }
}
