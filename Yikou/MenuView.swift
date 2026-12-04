import AppKit
import SwiftUI

struct MenuView: View {
    @ObservedObject var model: BreathModel
    @Environment(\.openWindow) private var openWindow

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            status
            shortcuts
            footer
        }
        .padding(14)
        .frame(width: 332)
    }

    private var status: some View {
        VStack(spacing: 12) {
            Text("一口")
                .font(.headline)
            Text(subtitle)
                .font(.caption)
                .foregroundStyle(.secondary)
                .lineLimit(1)
            Button(model.running ? "结束" : "开始") {
                model.toggle()
            }
            .buttonStyle(.borderedProminent)
            .controlSize(.large)
            .frame(minWidth: 140)
        }
        .padding(.vertical, 16)
        .frame(maxWidth: .infinity)
        .background(
            Color(red: 0.55, green: 0.32, blue: 0.96).opacity(0.09),
            in: RoundedRectangle(cornerRadius: 14, style: .continuous)
        )
    }

    private var shortcuts: some View {
        HStack(spacing: 16) {
            Text("\(model.hotKeyLabel) 开始")
                .help("立刻开始这一口")
            Text("⌘, 设置")
                .help("打开设置")
        }
        .font(.caption)
        .foregroundStyle(.tertiary)
        .frame(maxWidth: .infinity)
    }

    private var footer: some View {
        HStack {
            Button("设置") { openSettings() }
                .buttonStyle(.bordered)
                .keyboardShortcut(",", modifiers: .command)
            Spacer()
            Button("退出") { NSApp.terminate(nil) }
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
        NSApp.windows.first { $0.title == "一口设置" }
    }

    private var subtitle: String {
        switch model.step {
        case .inhale: "吸气"
        case .exhale: "呼气"
        case .done: "好了"
        case .idle: "跟着呼吸一分钟"
        }
    }
}
