import SwiftUI

/// 全屏的呼吸页。做完显示「好了」后自己收起；中途点结束不显示「好了」。
struct SessionView: View {
    @ObservedObject var model: MobileBreathModel

    var body: some View {
        VStack(spacing: 0) {
            Spacer(minLength: 0)
            if model.running {
                BreathSphere(
                    skin: model.skin,
                    started: model.phaseBegan,
                    duration: model.phaseDuration,
                    inhaling: model.step == .inhale,
                    word: model.step == .inhale ? model.s("吸气", "Inhale") : model.s("呼气", "Exhale"),
                    side: 340,
                    wordSize: 26
                )
            } else {
                VStack(spacing: 10) {
                    Text(model.step == .done ? model.s("好了", "Done") : model.s("一口", "Yikou"))
                        .font(.largeTitle.weight(.semibold))
                    Text(model.step == .done ? model.s("这一分钟到了。", "That minute is done.") : model.s("跟着呼吸一分钟。", "Breathe for one minute."))
                        .foregroundStyle(.secondary)
                }
                .frame(height: 340)
            }
            Spacer(minLength: 0)
            Button(model.s("结束", "End")) {
                model.stop()
            }
            .buttonStyle(.bordered)
            .buttonBorderShape(.capsule)
            .tint(model.skin.accent)
            .controlSize(.large)
            .opacity(model.running ? 1 : 0)
            .padding(.bottom, 40)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color(.systemBackground).ignoresSafeArea())
        .preferredColorScheme(model.theme.colorScheme)
        .statusBarHidden()
        .persistentSystemOverlays(.hidden)
    }
}
