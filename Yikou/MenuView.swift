import AppKit
import SwiftUI

struct MenuView: View {
    @ObservedObject var model: BreathModel
    private let updates = UpdateCenter.shared
    @Environment(\.openWindow) private var openWindow

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            status
            shortcuts
            if case .available(let version, let url) = updates.state {
                Button(model.s("有新版本 \(version)", "Version \(version) is available")) {
                    updates.open(url)
                }
                .buttonStyle(.bordered)
                .controlSize(.small)
            }
            footer
        }
        .padding(14)
        .frame(width: 332)
        .preferredColorScheme(model.theme.colorScheme)
        .onAppear { model.theme.apply() }
    }

    private var status: some View {
        VStack(spacing: 12) {
            Text(model.s("一口", "Yikou"))
                .font(.headline)
            Text(subtitle)
                .font(.caption)
                .foregroundStyle(.secondary)
                .lineLimit(1)
            Button(model.running ? model.s("结束", "End") : model.s("开始", "Start")) {
                model.toggle()
            }
            .buttonStyle(.borderedProminent)
            .tint(model.skin.accent)
            .controlSize(.large)
            .frame(minWidth: 140)
        }
        .padding(.vertical, 16)
        .frame(maxWidth: .infinity)
        .background(
            model.skin.accent.opacity(0.09),
            in: RoundedRectangle(cornerRadius: 14, style: .continuous)
        )
    }

    private var shortcuts: some View {
        HStack(spacing: 16) {
            Text(model.s("\(model.hotKeyLabel) 开始", "\(model.hotKeyLabel) start"))
                .help(model.s("立刻开始这一口", "Start this breath"))
            Text(model.s("⌘, 设置", "⌘, Settings"))
                .help(model.s("打开设置", "Open Settings"))
        }
        .font(.caption)
        .foregroundStyle(.tertiary)
        .frame(maxWidth: .infinity)
    }

    private var footer: some View {
        HStack {
            Button(model.s("设置", "Settings")) { openSettings() }
                .buttonStyle(.bordered)
                .keyboardShortcut(",", modifiers: .command)
            Spacer()
            Button(model.s("退出", "Quit")) { NSApp.terminate(nil) }
                .buttonStyle(.borderless)
                .foregroundStyle(.secondary)
        }
        .controlSize(.small)
    }

    private func openSettings() {
        NSApp.activate(ignoringOtherApps: true)
        if let window = settingsWindow {
            window.makeKeyAndOrderFront(nil)
            return
        }
        openWindow(id: "settings")
        DispatchQueue.main.async {
            NSApp.activate(ignoringOtherApps: true)
            settingsWindow?.makeKeyAndOrderFront(nil)
        }
    }

    private var settingsWindow: NSWindow? {
        NSApp.windows.first {
            $0.identifier?.rawValue == Language.settingsWindowID || $0.title == "一口设置" || $0.title == "Yikou Settings"
        }
    }

    private var subtitle: String {
        switch model.step {
        case .inhale: model.s("吸气", "Inhale")
        case .exhale: model.s("呼气", "Exhale")
        case .done: model.s("好了", "Done")
        case .idle: model.s("跟着呼吸一分钟", "Breathe for one minute")
        }
    }
}
