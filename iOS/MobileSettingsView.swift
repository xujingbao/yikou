import SwiftUI

struct MobileSettingsView: View {
    @ObservedObject var model: MobileBreathModel
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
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
                    Toggle(model.s("提示音", "Sound"), isOn: $model.soundOn)
                    Toggle(model.s("触感", "Haptics"), isOn: $model.hapticsOn)
                } footer: {
                    Text(model.s("吸气和呼气交换时，有一声很轻的提示或一下轻振。", "A quiet tone or a light tap marks each turn between inhale and exhale."))
                }
                Section {
                    NavigationLink(model.s("关于", "About")) {
                        MobileAboutView(model: model)
                    }
                } footer: {
                    Text(model.s("也可以对 Siri 说「用一口呼吸」，或在桌面放上一口的小组件。", "You can also ask Siri to breathe with Yikou, or add the Yikou widget to your Home Screen."))
                }
            }
            .navigationTitle(model.s("设置", "Settings"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button(model.s("完成", "Done")) { dismiss() }
                }
            }
        }
        .tint(model.skin.accent)
        .preferredColorScheme(model.theme.colorScheme)
    }

    private var skinPicker: some View {
        LabeledContent(model.s("皮肤", "Skin")) {
            HStack(spacing: 10) {
                ForEach(BreathSkin.allCases) { skin in
                    Button {
                        model.skin = skin
                    } label: {
                        Circle()
                            .fill(skin.accent)
                            .frame(width: 22, height: 22)
                            .padding(3)
                            .overlay {
                                Circle()
                                    .strokeBorder(model.skin == skin ? Color.primary : Color.clear, lineWidth: 1.5)
                            }
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel(skin.name(chinese: model.chinese))
                }
            }
        }
    }
}
