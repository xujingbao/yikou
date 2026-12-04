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
                .tabItem { Label(model.s("设置", "Settings"), systemImage: "gearshape") }
            AboutPage(model: model)
                .id(aboutEntry)
                .tag(SettingsTab.about)
                .tabItem { Label(model.s("关于", "About"), systemImage: "info.circle") }
        }
        .frame(width: 440, height: 640)
        .preferredColorScheme(model.theme.colorScheme)
        .onAppear {
            model.refreshLoginStatus()
            Language.retitle()
            model.theme.apply()
        }
        .onChange(of: tab) { _, new in
            if new == .about { aboutEntry += 1 }
        }
        .onChange(of: model.languageChoice) { _, _ in
            aboutEntry += 1
            Language.retitle()
        }
    }

    private var settingsPage: some View {
        Form {
            Section {
                Picker(model.s("语言", "Language"), selection: $model.languageChoice) {
                    Text(model.s("跟随系统", "System")).tag(LanguageChoice.system)
                    Text("中文").tag(LanguageChoice.zh)
                    Text("English").tag(LanguageChoice.en)
                }
                Picker(model.s("主题", "Theme"), selection: $model.theme) {
                    Text(model.s("跟随系统", "System")).tag(ThemeChoice.system)
                    Text(model.s("亮色", "Light")).tag(ThemeChoice.light)
                    Text(model.s("暗色", "Dark")).tag(ThemeChoice.dark)
                }
                skinPicker
            }
            Section {
                LabeledContent(model.s("快捷键", "Shortcut")) {
                    HotKeyRecorder(model: model)
                }
            } footer: {
                Text(model.hotKeyMessage ?? model.s("正在进行时再按，不会重来。", "Pressing again during a breath does not restart it."))
            }
            Section {
                Toggle(model.s("提示音", "Sound"), isOn: $model.soundOn)
            } footer: {
                Text(model.s("吸气和呼气交换时有一声很轻的提示。", "A very quiet tone marks the turn from inhale to exhale."))
            }
            Section {
                Toggle(model.s("登录时启动", "Open at login"), isOn: launchAtLogin)
                if let message = model.launchAtLoginMessage {
                    Text(message)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                        .fixedSize(horizontal: false, vertical: true)
                }
            } footer: {
                Text(model.s("登录后在菜单栏里等着。", "It waits in the menu bar after you log in."))
            }
        }
        .formStyle(.grouped)
    }

    private var skinPicker: some View {
        LabeledContent(model.s("皮肤", "Skin")) {
            HStack(spacing: 8) {
                ForEach(BreathSkin.allCases) { skin in
                    Button {
                        model.skin = skin
                    } label: {
                        Circle()
                            .fill(skin.accent)
                            .frame(width: 16, height: 16)
                            .padding(3)
                            .overlay {
                                Circle()
                                    .strokeBorder(model.skin == skin ? Color.primary : Color.clear, lineWidth: 1.5)
                            }
                    }
                    .buttonStyle(.plain)
                    .help(skin.name(chinese: Language.chinese(model.languageChoice)))
                }
            }
        }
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
            Text(recording ? model.s("请按键", "Press a key") : model.hotKeyLabel)
                .font(.body.monospaced())
                .frame(minWidth: 72, alignment: .trailing)
            Button(recording ? model.s("取消", "Cancel") : model.s("更改", "Change")) {
                recording.toggle()
            }
        }
        .onChange(of: recording) { _, isRecording in
            removeMonitor()
            if isRecording {
                model.hotKeyRejection = nil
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
