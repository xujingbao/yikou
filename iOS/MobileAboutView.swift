import SwiftUI

struct MobileAboutView: View {
    @ObservedObject var model: MobileBreathModel

    var body: some View {
        VStack(spacing: 0) {
            BreathMark(skin: model.skin, side: 120)
                .padding(.top, 24)
            Text(model.s("一口", "Yikou"))
                .font(.title2.weight(.semibold))
                .padding(.top, 12)
            Text(model.s("版本 \(version)", "Version \(version)"))
                .font(.callout)
                .foregroundStyle(.secondary)
                .padding(.top, 4)
            Text(model.s("跟着呼吸一分钟。", "Breathe for one minute."))
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .padding(.top, 8)
            RisingLines(paragraphs: Meaning.paragraphs(chinese: model.chinese))
                .id(model.languageChoice)
                .padding(.top, 24)
            Spacer(minLength: 12)
            Link("uecstudio.com/yikou", destination: URL(string: "https://uecstudio.com/yikou/")!)
                .font(.footnote)
            Text("© 2026 UEC Studio")
                .font(.footnote)
                .foregroundStyle(.secondary)
                .padding(.top, 6)
                .padding(.bottom, 20)
        }
        .padding(.horizontal, 28)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .navigationTitle(model.s("关于", "About"))
        .navigationBarTitleDisplayMode(.inline)
    }

    private var version: String {
        Bundle.main.object(forInfoDictionaryKey: "CFBundleShortVersionString") as? String ?? "0.1.0"
    }
}
