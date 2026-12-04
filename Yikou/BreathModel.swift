import AppKit
import ServiceManagement
import SwiftUI

@MainActor
final class BreathModel: ObservableObject {
    static let shared = BreathModel()

    enum Step: Equatable {
        case idle
        case inhale
        case exhale
        case done
    }

    static let inhaleSeconds: Double = 4
    static let exhaleSeconds: Double = 6
    static let cycles = 6
    private static let soundKey = "yikou.soundOn"
    private static let hotKeyCodeKey = "yikou.hotKeyCode"
    private static let hotKeyModsKey = "yikou.hotKeyModifiers"

    @Published var theme: ThemeChoice = ThemeChoice.stored {
        didSet {
            guard theme != oldValue else { return }
            theme.store()
            theme.apply()
        }
    }
    @Published var skin: BreathSkin = BreathSkin.stored {
        didSet {
            guard skin != oldValue else { return }
            skin.store()
        }
    }
    @Published var languageChoice: LanguageChoice = Language.choice {
        didSet {
            guard languageChoice != oldValue else { return }
            Language.choice = languageChoice
            Language.retitle()
            refreshLoginStatus()
        }
    }

    @Published var step: Step = .idle
    @Published var expanded = false
    @Published var phaseDuration: Double = inhaleSeconds
    @Published var phaseBegan = Date()
    @Published var soundOn: Bool = UserDefaults.standard.bool(forKey: soundKey) {
        didSet { UserDefaults.standard.set(soundOn, forKey: Self.soundKey) }
    }
    @Published var launchAtLoginOn = false
    @Published var launchAtLoginMessage: String?
    @Published var hotKeyCode: UInt16 = BreathHotKey.defaultKeyCode
    @Published var hotKeyModifiers: UInt32 = BreathHotKey.defaultModifiers
    @Published var hotKeyRejection: HotKeyRejection?

    var hotKeyLabel: String {
        BreathHotKey.label(keyCode: hotKeyCode, modifiers: hotKeyModifiers)
    }

    func s(_ zh: String, _ en: String) -> String {
        Language.chinese(languageChoice) ? zh : en
    }

    var hotKeyMessage: String? {
        switch hotKeyRejection {
        case .pingqi: s("⌘L 是屏憩的。", "⌘L belongs to PingQi.")
        case .settings: s("⌘, 是设置的。", "⌘, opens Settings.")
        case .modifier: s("需要带上 ⌘、⌥ 或 ⌃。", "Include ⌘, ⌥, or ⌃.")
        case .unusable: s("这个键不能用作快捷键。", "This key can’t be a shortcut.")
        case .taken: s("这个快捷键被占用了。", "That shortcut is already used.")
        case nil: nil
        }
    }

    var running: Bool { step == .inhale || step == .exhale }

    private init() {
        let defaults = UserDefaults.standard
        guard defaults.object(forKey: Self.hotKeyCodeKey) != nil else { return }
        let code = UInt16(defaults.integer(forKey: Self.hotKeyCodeKey))
        let mods = UInt32(defaults.integer(forKey: Self.hotKeyModsKey))
        guard BreathHotKey.accepts(keyCode: code, modifiers: mods) else { return }
        hotKeyCode = code
        hotKeyModifiers = mods
    }

    private var task: Task<Void, Never>?

    func toggle() {
        if running {
            stop()
        } else {
            start()
        }
    }

    func start() {
        task?.cancel()
        task = Task { await run() }
    }

    func setShortcut(keyCode: UInt16, modifiers: UInt32) -> Bool {
        if let rejection = BreathHotKey.rejection(keyCode: keyCode, modifiers: modifiers) {
            hotKeyRejection = rejection
            return false
        }
        guard BreathHotKey.use(keyCode: keyCode, modifiers: modifiers, retry: false) else {
            hotKeyRejection = .taken
            return false
        }
        hotKeyCode = keyCode
        hotKeyModifiers = modifiers
        let defaults = UserDefaults.standard
        defaults.set(Int(keyCode), forKey: Self.hotKeyCodeKey)
        defaults.set(Int(modifiers), forKey: Self.hotKeyModsKey)
        hotKeyRejection = nil
        return true
    }

    /// 立刻开始。正在吸气或呼气时不重来。
    func beginQuick() {
        if running {
            BreathPanelController.shared.show()
            return
        }
        start()
    }

    func refreshLoginStatus() {
        applyLoginStatus()
    }

    func setLaunchAtLogin(_ enabled: Bool) {
        var failure: String?
        do {
            if enabled {
                try SMAppService.mainApp.register()
            } else {
                try SMAppService.mainApp.unregister()
            }
        } catch {
            failure = s("没能更新登录项。可以把一口拖进「应用程序」文件夹后再试。", "The login item could not be changed. Move Yikou into Applications and try again.")
        }
        applyLoginStatus(failure: failure)
    }

    private func applyLoginStatus(failure: String? = nil) {
        switch SMAppService.mainApp.status {
        case .enabled:
            launchAtLoginOn = true
            launchAtLoginMessage = nil
        case .requiresApproval:
            launchAtLoginOn = true
            launchAtLoginMessage = s("请到「系统设置 → 通用 → 登录项与扩展」里允许一口。", "Allow Yikou in System Settings → General → Login Items & Extensions.")
        default:
            launchAtLoginOn = false
            launchAtLoginMessage = failure
        }
    }

    func stop() {
        halt()
        BreathPanelController.shared.hide()
    }

    func halt() {
        task?.cancel()
        task = nil
        step = .idle
        expanded = false
    }

    private func run() async {
        BreathPanelController.shared.show()
        for _ in 0..<Self.cycles {
            guard !Task.isCancelled else { return }
            begin(step: .inhale, expanded: true, seconds: Self.inhaleSeconds, high: true)
            guard await sleep(Self.inhaleSeconds) else { return }
            begin(step: .exhale, expanded: false, seconds: Self.exhaleSeconds, high: false)
            guard await sleep(Self.exhaleSeconds) else { return }
        }
        guard !Task.isCancelled else { return }
        step = .done
        guard await sleep(1.2) else { return }
        guard !Task.isCancelled else { return }
        step = .idle
        BreathPanelController.shared.hide()
    }

    private func begin(step: Step, expanded: Bool, seconds: Double, high: Bool) {
        phaseBegan = Date()
        phaseDuration = seconds
        self.step = step
        self.expanded = expanded
        chime(high: high)
    }

    private func sleep(_ seconds: Double) async -> Bool {
        do {
            try await Task.sleep(nanoseconds: UInt64(seconds * 1_000_000_000))
            return !Task.isCancelled
        } catch {
            return false
        }
    }

    private func chime(high: Bool) {
        guard soundOn else { return }
        let sound = NSSound(named: high ? "Pop" : "Tink")
        sound?.volume = 0.3
        sound?.play()
    }
}
