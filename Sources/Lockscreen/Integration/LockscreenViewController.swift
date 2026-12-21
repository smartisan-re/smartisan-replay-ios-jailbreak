import UIKit
import SmartisanReplayC

final class LockscreenViewController: UIViewController {
    let style: LockscreenStyle
    let appearance: LockscreenAppearance
    private enum Content {
        case special(SpecialLockscreenView, LockscreenTimeFormatter)
        case nutR2(NutR2LockscreenView, LockscreenTimeFormatter)
        case nutR1(NutR1LockscreenView, LockscreenTimeFormatter)
        case classic(ClassicLockscreenView, LockscreenTimeFormatter)
    }
    private let content: Content
    private var timer: Timer?
    private var isVisible = false
    private var screenIsOn = SmartisanReplayScreenIsOn()

    init(style: LockscreenStyle, appearance: LockscreenAppearance) throws {
        self.style = style
        self.appearance = appearance
        switch style {
        case .nutR2:
            content = .nutR2(try NutR2LockscreenView(appearance: appearance), LockscreenTimeFormatter(padsHour: true, localizesPeriod: true))
        case .nutR1:
            content = .nutR1(try NutR1LockscreenView(appearance: appearance), LockscreenTimeFormatter(padsHour: false, localizesPeriod: false))
        case .classic:
            content = .classic(try ClassicLockscreenView(appearance: appearance), LockscreenTimeFormatter(padsHour: false, localizesPeriod: true))
        case .special:
            content = .special(try SpecialLockscreenView(appearance: appearance), LockscreenTimeFormatter(padsHour: true, localizesPeriod: true))
        }
        super.init(nibName: nil, bundle: nil)
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func loadView() {
        switch content {
        case .special(let contentView, _): view = contentView
        case .nutR2(let contentView, _): view = contentView
        case .nutR1(let contentView, _): view = contentView
        case .classic(let contentView, _): view = contentView
        }
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        isVisible = true
        updateTime()
        if screenIsOn {
            scheduleMinuteUpdates()
        }
        switch content {
        case .nutR2(let contentView, _): contentView.startAnimating()
        case .nutR1(let contentView, _): contentView.startAnimating()
        case .classic(let contentView, _): contentView.startAnimating()
        case .special: break
        }
    }

    override func viewDidDisappear(_ animated: Bool) {
        super.viewDidDisappear(animated)
        isVisible = false
        stopMinuteUpdates()
        switch content {
        case .nutR2(let contentView, _): contentView.stopAnimating()
        case .nutR1(let contentView, _): contentView.stopAnimating()
        case .classic(let contentView, _): contentView.stopAnimating()
        case .special: break
        }
    }

    deinit {
        timer?.invalidate()
    }

    override func _canShowWhileLocked() -> Bool {
        return true
    }

    func screenWillChange(isOn: Bool) {
        guard screenIsOn != isOn else { return }
        screenIsOn = isOn
        if isOn && isVisible {
            updateTime()
            scheduleMinuteUpdates()
        } else {
            stopMinuteUpdates()
        }
    }

    private func scheduleMinuteUpdates() {
        timer?.invalidate()
        let nextMinute = Date(timeIntervalSince1970: (floor(Date().timeIntervalSince1970 / 60) + 1) * 60)
        let timer = Timer(fire: nextMinute, interval: 60, repeats: true) { [weak self] _ in
            self?.updateTime()
        }
        self.timer = timer
        RunLoop.main.add(timer, forMode: .common)
    }

    private func stopMinuteUpdates() {
        timer?.invalidate()
        timer = nil
    }

    private func updateTime() {
        let now = Date()
        switch content {
        case .special(let contentView, let formatter):
            let text = formatter.stackedString(from: now)
            contentView.update(hour: text.hour, minute: text.minute, period: text.period, weekday: text.weekday, date: text.date)
        case .nutR1(let contentView, let formatter):
            let text = formatter.string(from: now)
            contentView.update(time: text.time, period: text.period, weekday: text.weekday, date: text.date)
        case .classic(let contentView, let formatter):
            let text = formatter.string(from: now)
            contentView.update(time: text.time, period: text.period, weekday: text.weekday, date: text.date)
        case .nutR2(let contentView, let formatter):
            let text = formatter.string(from: now)
            contentView.update(time: text.time, period: text.period, weekday: text.weekday, date: text.date)
        }
    }
}
