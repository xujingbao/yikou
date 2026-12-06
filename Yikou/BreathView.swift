import SwiftUI

struct BreathView: View {
    @ObservedObject var model: BreathModel

    var body: some View {
        session
    }

    private var session: some View {
        VStack(spacing: 0) {
            if model.running {
                stage
            } else {
                idle
            }
            Button(model.running ? model.s("结束", "End") : model.s("开始", "Start")) {
                model.toggle()
            }
            .buttonStyle(.borderedProminent)
            .tint(model.skin.accent)
            .controlSize(.large)
            .padding(.top, 8)
            HStack {
                Text(model.running ? model.s("Esc 结束", "Esc to end") : "")
                Spacer()
                Toggle(model.s("提示音", "Sound"), isOn: $model.soundOn)
                    .toggleStyle(.checkbox)
            }
            .font(.caption)
            .foregroundStyle(.secondary)
            .padding(.top, 16)
        }
        .padding(24)
        .frame(width: 320, height: 360)
        .preferredColorScheme(model.theme.colorScheme)
    }

    private var idle: some View {
        VStack(spacing: 8) {
            Spacer(minLength: 0)
            Text(model.step == .done ? model.s("好了", "Done") : model.s("一口", "Yikou"))
                .font(.title2.weight(.semibold))
            Text(model.step == .done ? model.s("这一分钟到了。", "That minute is done.") : model.s("跟着呼吸一分钟。", "Breathe for one minute."))
                .font(.subheadline)
                .foregroundStyle(.secondary)
            Spacer(minLength: 0)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }

    private var stage: some View {
        BreathSphere(
            skin: model.skin,
            started: model.phaseBegan,
            duration: model.phaseDuration,
            inhaling: model.step == .inhale,
            word: model.step == .inhale ? model.s("吸气", "Inhale") : model.s("呼气", "Exhale")
        )
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}

struct AboutPage: View {
    @ObservedObject var model: BreathModel

    var body: some View {
        VStack(spacing: 0) {
            BreathMark(skin: model.skin)
            Text(model.s("一口", "Yikou"))
                .font(.title2.weight(.semibold))
                .padding(.top, 10)
            Text(model.s("版本 \(version)", "Version \(version)"))
                .font(.callout)
                .foregroundStyle(.secondary)
                .padding(.top, 4)
            UpdateControls(chinese: Language.chinese(model.languageChoice))
                .padding(.top, 10)
            Text(model.s("跟着呼吸一分钟。", "Breathe for one minute."))
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .padding(.top, 6)
            RisingLines(paragraphs: Meaning.paragraphs(chinese: Language.chinese(model.languageChoice)))
            .padding(.top, 18)
            Spacer(minLength: 12)
            Text("© 2026 UEC Studio")
                .font(.callout)
                .foregroundStyle(.secondary)
                .padding(.top, 12)
        }
        .padding(.horizontal, 28)
        .padding(.vertical, 20)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }

    private var version: String {
        Bundle.main.object(forInfoDictionaryKey: "CFBundleShortVersionString") as? String ?? "0.1.0"
    }
}
