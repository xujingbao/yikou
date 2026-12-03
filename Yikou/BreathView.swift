import SwiftUI

struct BreathView: View {
    @ObservedObject var model: BreathModel

    var body: some View {
        Group {
            if model.showingAbout {
                AboutView { model.closeAbout() }
            } else {
                session
            }
        }
    }

    private var session: some View {
        VStack(spacing: 0) {
            if model.running {
                stage
            } else {
                idle
            }
            Button(model.running ? "结束" : "开始") {
                model.toggle()
            }
            .buttonStyle(.borderedProminent)
            .controlSize(.large)
            .padding(.top, 8)
            HStack {
                Text(model.running ? "Esc 结束" : "")
                Spacer()
                Toggle("提示音", isOn: $model.soundOn)
                    .toggleStyle(.checkbox)
            }
            .font(.caption)
            .foregroundStyle(.secondary)
            .padding(.top, 16)
        }
        .padding(24)
        .frame(width: 320, height: 360)
    }

    private var idle: some View {
        VStack(spacing: 8) {
            Spacer(minLength: 0)
            Text(model.step == .done ? "好了" : "一口")
                .font(.title2.weight(.semibold))
            Text(model.step == .done ? "这一分钟到了。" : "跟着呼吸一分钟。")
                .font(.subheadline)
                .foregroundStyle(.secondary)
            Spacer(minLength: 0)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }

    private var stage: some View {
        BreathSphere(
            started: model.phaseBegan,
            duration: model.phaseDuration,
            inhaling: model.step == .inhale,
            word: model.step == .inhale ? "吸气" : "呼气"
        )
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}

private struct BreathSphere: View {
    var started: Date
    var duration: Double
    var inhaling: Bool
    var word: String

    private let glow = Color(red: 0.55, green: 0.32, blue: 0.96)

    var body: some View {
        TimelineView(.animation) { timeline in
            let sample = sample(at: timeline.date)
            ZStack {
                Canvas { graphics, size in
                    draw(sample, in: graphics, size: size)
                }
                Text(word)
                    .font(.system(size: 18, weight: .medium, design: .rounded))
                    .foregroundStyle(.white)
                    .shadow(color: glow.opacity(0.9), radius: sample.fill > 0.55 ? 10 : 3)
            }
        }
        .frame(width: 228, height: 228)
    }

    private struct Sample {
        var elapsed: Double
        var span: Double
        var fill: Double
        var inhaling: Bool
    }

    private struct Particle {
        var angle: Double
        var base: CGFloat
        var size: CGFloat
        var lag: Double
        var tone: Double
        var alpha: Double
        var seed: Double
    }

    private static let particles: [Particle] = makeParticles()

    /// 慢起、中段展开、到顶停住。吸气和呼气都走这条曲线。
    private func ease(_ t: Double) -> Double {
        0.5 - 0.5 * cos(min(1, max(0, t)) * .pi)
    }

    private func sample(at date: Date) -> Sample {
        let elapsed = max(0, date.timeIntervalSince(started))
        let span = max(duration, 0.01)
        let shaped = ease(min(1, elapsed / span))
        return Sample(
            elapsed: elapsed,
            span: span,
            fill: inhaling ? shaped : 1 - shaped,
            inhaling: inhaling
        )
    }

    private func fill(_ sample: Sample, lag: Double) -> Double {
        let shaped = ease(min(1, max(0, sample.elapsed - lag) / sample.span))
        return sample.inhaling ? shaped : 1 - shaped
    }

    private func draw(_ sample: Sample, in graphics: GraphicsContext, size: CGSize) {
        let center = CGPoint(x: size.width / 2, y: size.height / 2)
        let field = lerp(72, 116, sample.fill)
        graphics.fill(
            circle(center, field),
            with: .radialGradient(
                Gradient(colors: [glow.opacity(0.16 + 0.34 * sample.fill), .clear]),
                center: center,
                startRadius: 4,
                endRadius: field
            )
        )
        for particle in Self.particles {
            let own = fill(sample, lag: particle.lag)
            let reach = particle.base * 104 * lerp(0.42, 1, own)
            let drift = CGFloat(sin(sample.elapsed * 1.1 + particle.seed)) * 2.6
            let driftY = CGFloat(cos(sample.elapsed * 0.8 + particle.seed * 1.7)) * 2.6
            let spot = polar(center, particle.angle, reach)
            let point = CGPoint(x: spot.x + drift, y: spot.y + driftY)
            let near = 1 - min(1, abs(Double(particle.base) - sample.fill) / 0.22)
            let pocket = min(1, Double(reach / 28))
            let alpha = particle.alpha * (0.18 + 0.82 * near) * (0.22 + 0.78 * pocket)
            let diameter = particle.size * lerp(0.7, 1.35, own)
            let rect = CGRect(
                x: point.x - diameter / 2,
                y: point.y - diameter / 2,
                width: diameter,
                height: diameter
            )
            graphics.fill(Path(ellipseIn: rect), with: .color(toneColor(particle.tone).opacity(alpha)))
        }
    }

    private func toneColor(_ tone: Double) -> Color {
        let deep = (red: 0.48, green: 0.18, blue: 0.86)
        let light = (red: 0.89, green: 0.76, blue: 1.0)
        return Color(
            red: deep.red + (light.red - deep.red) * tone,
            green: deep.green + (light.green - deep.green) * tone,
            blue: deep.blue + (light.blue - deep.blue) * tone
        )
    }

    private static func makeParticles() -> [Particle] {
        var state: UInt64 = 0xA17E_3C2D_C0FF
        func unit() -> Double {
            state = state &* 6364136223846793005 &+ 1
            return Double(state >> 33) / Double(UInt64(1) << 31)
        }
        var items: [Particle] = []
        items.reserveCapacity(180)
        for index in 0..<180 {
            let dust = index >= 132
            let lobe = Int(unit() * 5)
            let angle = dust
                ? unit() * 2 * .pi
                : Double(lobe) * 1.31 + 0.4 + (unit() - 0.5) * 1.45
            let reach = dust
                ? sqrt(unit())
                : min(1, max(0.05, 0.18 + unit() * 0.78))
            let size = dust
                ? CGFloat(0.7 + unit() * 1.2)
                : CGFloat(1.5 + unit() * unit() * 4.6)
            items.append(Particle(
                angle: angle,
                base: CGFloat(reach),
                size: size,
                lag: unit() * 0.62,
                tone: 0.28 + unit() * 0.72,
                alpha: dust ? 0.4 + unit() * 0.45 : 0.32 + unit() * 0.58,
                seed: unit() * 24
            ))
        }
        return items
    }

    private func circle(_ center: CGPoint, _ radius: CGFloat) -> Path {
        Path(ellipseIn: CGRect(x: center.x - radius, y: center.y - radius, width: radius * 2, height: radius * 2))
    }

    private func polar(_ center: CGPoint, _ angle: Double, _ radius: CGFloat) -> CGPoint {
        CGPoint(
            x: center.x + CGFloat(cos(angle)) * radius,
            y: center.y + CGFloat(sin(angle)) * radius
        )
    }

    private func lerp(_ from: CGFloat, _ to: CGFloat, _ t: Double) -> CGFloat {
        from + (to - from) * CGFloat(t)
    }
}

private struct BreathMark: View {
    private let side: CGFloat = 96

    var body: some View {
        TimelineView(.animation) { timeline in
            let inhale = BreathModel.inhaleSeconds
            let cycle = inhale + BreathModel.exhaleSeconds
            let into = timeline.date.timeIntervalSinceReferenceDate.truncatingRemainder(dividingBy: cycle)
            let breathingIn = into < inhale
            let local = breathingIn ? into : into - inhale
            BreathSphere(
                started: timeline.date.addingTimeInterval(-local),
                duration: breathingIn ? inhale : BreathModel.exhaleSeconds,
                inhaling: breathingIn,
                word: ""
            )
        }
        .scaleEffect(side / 228)
        .frame(width: side, height: side)
        .clipShape(Circle())
    }
}

private struct AboutView: View {
    var onBack: () -> Void

    var body: some View {
        VStack(spacing: 0) {
            BreathMark()
            Text("一口")
                .font(.title2.weight(.semibold))
                .padding(.top, 10)
            Text("版本 \(version)")
                .font(.callout)
                .foregroundStyle(.secondary)
                .padding(.top, 4)
            Text("跟着呼吸一分钟。")
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .padding(.top, 6)
            VStack(alignment: .leading, spacing: 14) {
                Text("《庄子》里写着吐故纳新：把浊气吐出去，把清气纳进来。《素问》说「肺者，气之本」。气匀了，心才静得下来。")
                Text("这一口吸四秒，呼六秒，六次大约一分钟。呼得比吸得长，是把气慢慢放掉。")
                Text("不计数，也不评分。")
            }
            .font(.system(size: 13))
            .lineSpacing(5)
            .padding(.top, 18)
            Spacer(minLength: 12)
            Text("© 2026 UEC Studio")
                .font(.callout)
                .foregroundStyle(.secondary)
            Button("返回", action: onBack)
                .buttonStyle(.borderedProminent)
                .padding(.top, 16)
        }
        .padding(24)
        .frame(width: 320, height: 560)
    }

    private var version: String {
        Bundle.main.object(forInfoDictionaryKey: "CFBundleShortVersionString") as? String ?? "0.1.0"
    }
}

struct MenuView: View {
    @ObservedObject var model: BreathModel

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(menuTitle)
                .font(.headline)
            Button(model.running ? "结束" : "开始") {
                model.toggle()
            }
            Button("关于") {
                model.openAbout()
            }
            Toggle("提示音", isOn: $model.soundOn)
            Divider()
            Button("退出") {
                NSApp.terminate(nil)
            }
        }
        .padding(14)
        .frame(width: 220)
    }

    private var menuTitle: String {
        switch model.step {
        case .inhale: "吸气"
        case .exhale: "呼气"
        case .done: "好了"
        case .idle: "跟着呼吸一分钟"
        }
    }
}
