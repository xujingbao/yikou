import AppKit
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

    @Published var step: Step = .idle
    @Published var expanded = false
    @Published var phaseDuration: Double = inhaleSeconds
    @Published var phaseBegan = Date()
    @Published var soundOn = false
    @Published var showingAbout = false

    var running: Bool { step == .inhale || step == .exhale }

    private var task: Task<Void, Never>?

    func toggle() {
        if running {
            stop()
        } else {
            start()
        }
    }

    func start() {
        showingAbout = false
        task?.cancel()
        task = Task { await run() }
    }

    func openAbout() {
        showingAbout = true
        BreathPanelController.shared.present(height: 460)
    }

    func closeAbout() {
        showingAbout = false
        BreathPanelController.shared.present(height: 360)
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
        showingAbout = false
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
