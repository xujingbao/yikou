import SwiftUI

struct HomeView: View {
    @ObservedObject var model: MobileBreathModel
    @State private var showingSettings = false

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                Spacer(minLength: 0)
                BreathMark(skin: model.skin, side: 180)
                Text(model.s("一口", "Yikou"))
                    .font(.largeTitle.weight(.semibold))
                    .padding(.top, 28)
                Text(model.s("跟着呼吸一分钟。", "Breathe for one minute."))
                    .font(.body)
                    .foregroundStyle(.secondary)
                    .padding(.top, 8)
                Spacer(minLength: 0)
                Button {
                    model.begin()
                } label: {
                    Text(model.s("开始", "Start"))
                        .font(.title3.weight(.semibold))
                        .frame(maxWidth: 240)
                        .padding(.vertical, 6)
                }
                .buttonStyle(.borderedProminent)
                .buttonBorderShape(.capsule)
                .tint(model.skin.accent)
                .controlSize(.large)
                Text(model.s("吸 4 秒，呼 6 秒，六次。", "Inhale 4 s, exhale 6 s, six times."))
                    .font(.footnote)
                    .foregroundStyle(.tertiary)
                    .padding(.top, 14)
                    .padding(.bottom, 32)
            }
            .frame(maxWidth: .infinity)
            .padding(.horizontal, 24)
            .background(model.skin.accent.opacity(0.06).ignoresSafeArea())
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        showingSettings = true
                    } label: {
                        Image(systemName: "gearshape")
                    }
                    .accessibilityLabel(model.s("设置", "Settings"))
                }
            }
        }
        .tint(model.skin.accent)
        .preferredColorScheme(model.theme.colorScheme)
        .sheet(isPresented: $showingSettings) {
            MobileSettingsView(model: model)
        }
        .fullScreenCover(isPresented: $model.presented, onDismiss: { model.halt() }) {
            SessionView(model: model)
        }
    }
}
