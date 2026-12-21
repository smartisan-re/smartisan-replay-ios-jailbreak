import UIKit

// Reference: smartisan-replay/apps/lock-screen/src/components/LockScreen680New.
// Original: KeyguardSmartisan 6.8.0 new_time_layout.xml and Smartisan_Latin-Bold metrics.
final class SpecialLockscreenView: UIView {
    private let hourLabel = UILabel()
    private let minuteLabel = UILabel()
    private let periodLabel = UILabel()
    private let weekdayLabel = UILabel()
    private let dateLabel = UILabel()

    private static let fonts = Result {
        (time: try LockscreenResources.font("Smartisan_Latin-Bold", size: 120 * 1.25),
         detail: try LockscreenResources.font("Smartisan_Compact-Regular-680", size: 15 * 1.25),
         date: try LockscreenResources.font("Smartisan_Compact-Regular-680", size: 16 * 1.25))
    }

    init(appearance: LockscreenAppearance) throws {
        let fonts = try SpecialLockscreenView.fonts.get()
        super.init(frame: .zero)
        isUserInteractionEnabled = false
        isOpaque = false
        backgroundColor = .clear

        hourLabel.font = fonts.time
        minuteLabel.font = fonts.time
        periodLabel.font = fonts.detail
        weekdayLabel.font = fonts.detail
        dateLabel.font = fonts.date
        for label in [hourLabel, minuteLabel, periodLabel, weekdayLabel, dateLabel] {
            label.textColor = appearance == .dark
                ? UIColor.white.withAlphaComponent(218.0 / 255.0)
                : UIColor.black.withAlphaComponent(102.0 / 255.0)
        }

        let timeColumn = UIView()
        timeColumn.addSubview(hourLabel)
        timeColumn.addSubview(minuteLabel)
        let dateRow = UIStackView(arrangedSubviews: [periodLabel, weekdayLabel, dateLabel])
        dateRow.axis = .horizontal
        dateRow.alignment = .firstBaseline
        dateRow.spacing = 8
        addSubview(timeColumn)
        addSubview(dateRow)
        for view in [timeColumn, hourLabel, minuteLabel, dateRow] {
            view.translatesAutoresizingMaskIntoConstraints = false
        }

        // Android includeFontPadding: em 1000, top 1056, bottom 271, ascent 928, descent 244.
        // Explicit baselines preserve its 0.75 line spacing with separate UIKit labels.
        let firstBaseline = 2 + 1056.0 / 1000 * (120 * 1.25)
        let baselineSpacing = (928.0 + 244.0) / 1000 * (120 * 1.25) * 0.75
        // Keep the date below the original (unrendered) signal row: top 46, height 32px @3x, gap 7.
        let dateBaseline = 46 + 32.0 / 3.0 + 7 + 1056.0 / 1000 * (16 * 1.25)
        NSLayoutConstraint.activate([
            timeColumn.leadingAnchor.constraint(equalTo: leadingAnchor, constant: 30),
            timeColumn.topAnchor.constraint(equalTo: safeAreaLayoutGuide.topAnchor),
            hourLabel.leadingAnchor.constraint(equalTo: timeColumn.leadingAnchor),
            hourLabel.trailingAnchor.constraint(equalTo: timeColumn.trailingAnchor),
            hourLabel.firstBaselineAnchor.constraint(equalTo: timeColumn.topAnchor, constant: firstBaseline),
            minuteLabel.leadingAnchor.constraint(equalTo: timeColumn.leadingAnchor),
            minuteLabel.trailingAnchor.constraint(equalTo: timeColumn.trailingAnchor),
            minuteLabel.firstBaselineAnchor.constraint(equalTo: hourLabel.firstBaselineAnchor, constant: baselineSpacing),
            timeColumn.bottomAnchor.constraint(equalTo: minuteLabel.lastBaselineAnchor, constant: 271.0 / 1000 * (120 * 1.25)),
            dateRow.leadingAnchor.constraint(equalTo: timeColumn.trailingAnchor, constant: 15),
            dateLabel.firstBaselineAnchor.constraint(equalTo: safeAreaLayoutGuide.topAnchor, constant: dateBaseline)
        ])
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    func update(hour: String, minute: String, period: String?, weekday: String, date: String) {
        hourLabel.text = hour
        minuteLabel.text = minute
        periodLabel.text = period
        periodLabel.isHidden = period == nil
        weekdayLabel.text = weekday
        dateLabel.text = date
    }
}
