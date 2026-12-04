import SwiftUI

private enum SettingsTab: Hashable {
    case general
    case about
}

struct SettingsView: View {
    @ObservedObject var model: BreathModel
    @State private var tab = SettingsTab.general
    @State private var aboutEntry = 0

    var body: some View {
        TabView(selection: $tab) {
            settingsPage
                .tag(SettingsTab.general)
                .tabItem { Label("设置", systemImage: "gearshape") }
            AboutPage()
                .id(aboutEntry)
                .tag(SettingsTab.about)
                .tabItem { Label("关于", systemImage: "info.circle") }
        }
        .frame(width: 440, height: 500)
        .onAppear { model.refreshLoginStatus() }
        .onChange(of: tab) { _, new in
            if new == .about { aboutEntry += 1 }
        }
    }

    private var settingsPage: some View {
        Form {
            Section {
                LabeledContent("快捷键") {
                    HotKeyRecorder(model: model)
                }
            } footer: {
                Text(model.hotKeyMessage ?? "正在进行时再按，不会重来。")
            }
            Section {
                Toggle("提示音", isOn: $model.soundOn)
            } footer: {
                Text("吸气和呼气交换时有一声很轻的提示。")
            }
            Section {
                Toggle("登录时启动", isOn: launchAtLogin)
                if let message = model.launchAtLoginMessage {
                    Text(message)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                        .fixedSize(horizontal: false, vertical: true)
                }
            } footer: {
                Text("登录后在菜单栏里等着。")
            }
        }
        .formStyle(.grouped)
    }

    private var launchAtLogin: Binding<Bool> {
        Binding(
            get: { model.launchAtLoginOn },
            set: { model.setLaunchAtLogin($0) }
        )
    }
}

private struct HotKeyRecorder: View {
    @ObservedObject var model: BreathModel
    @State private var recording = false
    @State private var monitor: Any?

    var body: some View {
        HStack(spacing: 8) {
            Text(recording ? "请按键" : model.hotKeyLabel)
                .font(.body.monospaced())
                .frame(minWidth: 72, alignment: .trailing)
            Button(recording ? "取消" : "更改") {
                recording.toggle()
            }
        }
        .onChange(of: recording) { _, isRecording in
            removeMonitor()
            if isRecording {
                model.hotKeyMessage = nil
                BreathHotKey.suspend()
                monitor = NSEvent.addLocalMonitorForEvents(matching: .keyDown) { event in
                    capture(event)
                    return nil
                }
            } else {
                BreathHotKey.resume()
            }
        }
        .onDisappear {
            recording = false
            removeMonitor()
        }
    }

    private func capture(_ event: NSEvent) {
        if event.keyCode == 53 {
            recording = false
            return
        }
        if event.isARepeat || BreathHotKey.isModifierKey(event.keyCode) { return }
        let modifiers = BreathHotKey.carbonModifiers(event.modifierFlags)
        if model.setShortcut(keyCode: event.keyCode, modifiers: modifiers) {
            recording = false
        } else {
            BreathHotKey.suspend()
        }
    }

    private func removeMonitor() {
        guard let monitor else { return }
        NSEvent.removeMonitor(monitor)
        self.monitor = nil
    }
}
