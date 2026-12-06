import AppIntents

/// 让 Siri、快捷指令和 Spotlight 能直接开始一口。
struct StartBreathIntent: AppIntent {
    static let title: LocalizedStringResource = "开始一口"
    static let description = IntentDescription("吸 4 秒，呼 6 秒，六次。")
    static let openAppWhenRun = true

    @MainActor
    func perform() async throws -> some IntentResult {
        MobileBreathModel.shared.begin()
        return .result()
    }
}

struct YikouShortcuts: AppShortcutsProvider {
    static var appShortcuts: [AppShortcut] {
        AppShortcut(
            intent: StartBreathIntent(),
            phrases: [
                "用\(.applicationName)呼吸",
                "开始\(.applicationName)",
                "Breathe with \(.applicationName)",
                "Start \(.applicationName)",
            ],
            shortTitle: "开始一口",
            systemImageName: "wind"
        )
    }
}
