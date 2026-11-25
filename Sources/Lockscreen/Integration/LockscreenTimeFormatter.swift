import Foundation

// KeyguardUtils: R1 / Classic drop the leading hour zero; Classic / R2 / Special localize the period.
final class LockscreenTimeFormatter {
    private let time = DateFormatter()
    private let period = DateFormatter()
    private let weekday = DateFormatter()
    private let date = DateFormatter()

    private let hour12Format: String
    private let hour24Format: String

    init(padsHour: Bool, localizesPeriod: Bool) {
        hour12Format = padsHour ? "hh:mm" : "h:mm"
        hour24Format = padsHour ? "kk:mm" : "k:mm"
        time.locale = Locale(identifier: "en_US_POSIX")
        for formatter in [time, period, weekday, date] {
            formatter.calendar = Calendar(identifier: .gregorian)
            formatter.timeZone = .autoupdatingCurrent
        }
        // Match the supported languages; keep numeric output independent of the region.
        let language = Bundle.preferredLocalizations(from: ["en", "zh-Hans"],
                                                     forPreferences: Locale.preferredLanguages)[0]
        let locale = Locale(identifier: language == "zh-Hans" ? "zh_CN" : "en_US_POSIX")
        period.locale = localizesPeriod ? locale : Locale(identifier: "en_US_POSIX")
        weekday.locale = locale
        date.locale = Locale(identifier: "en_US_POSIX")
        period.dateFormat = "a"
        weekday.dateFormat = "EEE"
        date.dateFormat = "MM.dd"
    }

    func string(from now: Date) -> (time: String, period: String?, weekday: String, date: String) {
        let hour12 = DateFormatter.dateFormat(fromTemplate: "j", options: 0, locale: .current)!.contains("a")
        time.dateFormat = hour12 ? hour12Format : hour24Format
        return (time.string(from: now), hour12 ? period.string(from: now) : nil,
                weekday.string(from: now), date.string(from: now))
    }

    func stackedString(from now: Date) -> (hour: String, minute: String, period: String?, weekday: String, date: String) {
        let text = string(from: now)
        // The POSIX time format above always contains one colon between hour and minute.
        let parts = text.time.split(separator: ":")
        return (String(parts[0]), String(parts[1]), text.period, text.weekday, text.date)
    }

}
