import AudioToolbox
import SwiftUI
import UIKit

@MainActor
final class MobileBreathModel: ObservableObject {
    static let shared = MobileBreathModel()

    private static let soundKey = "yikou.soundOn"
    private static let hapticsKey = "yikou.hapticsOn"

    @Published var theme: ThemeChoice = ThemeChoice.stored {
        didSet { if theme != oldValue { theme.store() } }
    }
    @Published var skin: BreathSkin = BreathSkin.stored {
        didSet { if skin != oldValue { skin.store() } }
    }
    @Published var languageChoice: LanguageChoice = Language.choice {
        didSet { if languageChoice != oldValue { Language.choice = languageChoice } }
    }
    @Published var soundOn: Bool = UserDefaults.standard.bool(forKey: soundKey) {
        didSet { UserDefaults.standard.set(soundOn, forKey: Self.soundKey) }
    }
    @Published var hapticsOn: Bool = UserDefaults.standard.object(forKey: hapticsKey) as? Bool ?? true {
        didSet { UserDefaults.standard.set(hapticsOn, forKey: Self.hapticsKey) }
    }

    @Published private(set) var step: BreathStep = .idle
    @Published private(set) var phaseDuration: Double = BreathRhythm.inhaleSeconds
    @Published private(set) var phaseBegan = Date()
    /// 呼吸页是否盖在最上面。做完或中途结束后收起。
    @Published var presented = false

    private var task: Task<Void, Never>?

    var running: Bool { step == .inhale || step == .exhale }

    var chinese: Bool { Language.chinese(languageChoice) }

    func s(_ zh: String, _ en: String) -> String {
        chinese ? zh : en
    }

    private init() {}

    /// 立刻开始。正在吸气或呼气时不重来。
    func begin() {
        presented = true
        guard !running else { return }
        task?.cancel()
        task = Task { await run() }
    }

    func stop() {
        halt()
        presented = false
    }

    func halt() {
        task?.cancel()
        task = nil
        step = .idle
        UIApplication.shared.isIdleTimerDisabled = false
    }

    private func run() async {
        UIApplication.shared.isIdleTimerDisabled = true
        for _ in 0..<BreathRhythm.cycles {
            guard !Task.isCancelled else { return }
            enter(.inhale, seconds: BreathRhythm.inhaleSeconds)
            guard await sleep(BreathRhythm.inhaleSeconds) else { return }
            enter(.exhale, seconds: BreathRhythm.exhaleSeconds)
            guard await sleep(BreathRhythm.exhaleSeconds) else { return }
        }
        guard !Task.isCancelled else { return }
        step = .done
        UIApplication.shared.isIdleTimerDisabled = false
        guard await sleep(BreathRhythm.doneSeconds) else { return }
        guard !Task.isCancelled else { return }
        step = .idle
        presented = false
    }

    private func enter(_ next: BreathStep, seconds: Double) {
        phaseBegan = Date()
        phaseDuration = seconds
        step = next
        cue(inhaling: next == .inhale)
    }

    private func sleep(_ seconds: Double) async -> Bool {
        do {
            try await Task.sleep(nanoseconds: UInt64(seconds * 1_000_000_000))
            return !Task.isCancelled
        } catch {
            return false
        }
    }

    private func cue(inhaling: Bool) {
        if soundOn {
            AudioServicesPlaySystemSound(inhaling ? 1104 : 1103)
        }
        if hapticsOn {
            UIImpactFeedbackGenerator(style: inhaling ? .soft : .light).impactOccurred(intensity: 0.6)
        }
    }
}
