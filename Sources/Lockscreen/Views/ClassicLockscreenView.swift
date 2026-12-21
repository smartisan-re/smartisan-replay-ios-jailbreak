import UIKit

// Reference: smartisan-replay/apps/lock-screen/src/components/LockScreenClassic.
// Original: KeyguardSmartisan 7.2.0.3, layout-xxhdpi-v4/keyguard_host_view.xml.
final class ClassicLockscreenView: SlideBarLockscreenView {
    private let timeLabel = UILabel()
    private let periodLabel = UILabel()
    private let weekdayLabel = UILabel()
    private let dateLabel = UILabel()

    private static let fonts = Result {
        (time: try LockscreenResources.font("SmartisanClock-Light", size: 32 * 1.25),
         date: try LockscreenResources.font("Smartisan_Compact-Regular", size: 9 * 1.25))
    }
    private static let darkImages = Result { try loadImages(suffix: "") }
    private static let lightImages = Result { try loadImages(suffix: "Light") }

    private static func loadImages(suffix: String) throws -> (background: UIImage, separator: UIImage) {
        // slidebar_bg.png is not a Nine-patch: preserve its 8px upper edge,
        // stretching the gradient below it to cover the bottom safe area.
        let background = try LockscreenResources.image("Classic/BarBackground\(suffix)").resizableImage(
            withCapInsets: UIEdgeInsets(top: 8.0 / 3.0, left: 0, bottom: 0, right: 0), resizingMode: .stretch)
        return (background, try LockscreenResources.image("Classic/Separator\(suffix)"))
    }

    init(appearance: LockscreenAppearance) throws {
        let fonts = try Self.fonts.get()
        let images = try (appearance == .dark ? Self.darkImages : Self.lightImages).get()
        try super.init(background: UIImageView(image: images.background), appearance: appearance)
        timeLabel.font = fonts.time
        for label in [periodLabel, weekdayLabel, dateLabel] {
            label.font = fonts.date
        }
        for label in [timeLabel, periodLabel, weekdayLabel, dateLabel] {
            label.textColor = (appearance == .dark ? UIColor.white : UIColor.black).withAlphaComponent(158.0 / 255.0)
        }

        let timeGroup = UIView()
        let dateColumn = UIView()
        let calendar = UIStackView(arrangedSubviews: [weekdayLabel, dateLabel])
        calendar.axis = .horizontal
        calendar.alignment = .firstBaseline
        calendar.spacing = 19.0 / 3.0 * 1.25
        let separator = UIImageView(image: images.separator)
        clockContainer.addSubview(timeGroup)
        timeGroup.addSubview(timeLabel)
        timeGroup.addSubview(dateColumn)
        dateColumn.addSubview(periodLabel)
        dateColumn.addSubview(calendar)
        bar.addSubview(separator)
        for view in [timeGroup, timeLabel, dateColumn, periodLabel, calendar, separator] {
            view.translatesAutoresizingMaskIntoConstraints = false
        }
        // The two date rows divide the height 4:5 after the top padding and row gap.
        let periodBottom = (53 - 10.0 / 3.0 - 4.0 / 3.0) * 4.0 / 9.0 * 1.25
        NSLayoutConstraint.activate([
            clockContainer.widthAnchor.constraint(equalToConstant: 156 * 1.25),
            timeGroup.centerXAnchor.constraint(equalTo: clockContainer.centerXAnchor),
            timeGroup.topAnchor.constraint(equalTo: clockContainer.topAnchor),
            timeGroup.bottomAnchor.constraint(equalTo: clockContainer.bottomAnchor),
            timeLabel.leadingAnchor.constraint(equalTo: timeGroup.leadingAnchor),
            timeLabel.topAnchor.constraint(equalTo: timeGroup.topAnchor, constant: 5 * 1.25),
            dateColumn.leadingAnchor.constraint(equalTo: timeLabel.trailingAnchor, constant: 7 * 1.25),
            dateColumn.trailingAnchor.constraint(equalTo: timeGroup.trailingAnchor),
            dateColumn.topAnchor.constraint(equalTo: timeGroup.topAnchor, constant: 10.0 / 3.0 * 1.25),
            dateColumn.bottomAnchor.constraint(equalTo: timeGroup.bottomAnchor),
            periodLabel.leadingAnchor.constraint(equalTo: dateColumn.leadingAnchor),
            periodLabel.trailingAnchor.constraint(lessThanOrEqualTo: dateColumn.trailingAnchor),
            periodLabel.bottomAnchor.constraint(equalTo: dateColumn.topAnchor, constant: periodBottom),
            calendar.leadingAnchor.constraint(equalTo: dateColumn.leadingAnchor),
            calendar.trailingAnchor.constraint(equalTo: dateColumn.trailingAnchor),
            calendar.topAnchor.constraint(equalTo: dateColumn.topAnchor, constant: periodBottom + 4.0 / 3.0 * 1.25),
            separator.leadingAnchor.constraint(equalTo: bar.leadingAnchor, constant: 464.0 / 3.0 * 1.25),
            separator.topAnchor.constraint(equalTo: bar.topAnchor, constant: 20.0 / 3.0 * 1.25),
            separator.widthAnchor.constraint(equalToConstant: 3),
            separator.heightAnchor.constraint(equalToConstant: 40 * 1.25)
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
}
