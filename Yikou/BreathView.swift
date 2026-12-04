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

private struct BreathSphere: View {
    var skin: BreathSkin
    var started: Date
    var duration: Double
    var inhaling: Bool
    var word: String

    private var glow: Color { skin.accent }

    var body: some View {
        TimelineView(.animation) { timeline in
            let sample = sample(at: timeline.date)
            ZStack {
                Canvas { graphics, size in
                    draw(sample, clock: timeline.date.timeIntervalSinceReferenceDate, in: graphics, size: size)
                }
                Text(word)
                    .font(.system(size: 18, weight: .medium, design: .rounded))
                    .foregroundStyle(.white)
                    .shadow(color: glow.opacity(0.45 + 0.45 * sample.fill), radius: 3 + 7 * sample.fill)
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
        let value = sample.inhaling ? shaped : 1 - shaped
        let remain = sample.span - sample.elapsed
        let settle = 0.55
        if remain >= settle {
            return value
        }
        let end = sample.inhaling ? 1.0 : 0.0
        return value + (end - value) * ease((settle - remain) / settle)
    }

    private func draw(_ sample: Sample, clock: Double, in graphics: GraphicsContext, size: CGSize) {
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
            let rate = 0.28 + (particle.seed / 24) * 0.62
            let breathe = lerp(0.46, 1, own)
            let radial = 1 + 0.055 * sin(clock * rate + particle.seed * 0.37)
            let reach = particle.base * 104 * breathe * CGFloat(radial)
            let angle = particle.angle + sin(clock * rate * 0.55 + particle.seed) * 0.22
            let drift = CGFloat(sin(clock * rate + particle.seed)) * 6.5
            let driftY = CGFloat(cos(clock * rate * 0.83 + particle.seed * 1.15)) * 6.5
            let spot = polar(center, angle, reach)
            let point = CGPoint(x: spot.x + drift, y: spot.y + driftY)
            let delta = abs(Double(particle.base) - sample.fill)
            let near = exp(-(delta * delta) / 0.10)
            let pocket = smooth(Double(reach / 36))
            let twinkle = 0.78 + 0.22 * sin(clock * rate * 1.15 + particle.seed * 0.8)
            let alpha = particle.alpha * (0.36 + 0.64 * near) * (0.42 + 0.58 * pocket) * twinkle
            let pulse = 0.94 + 0.06 * sin(clock * rate * 1.3 + particle.seed)
            let diameter = particle.size * lerp(0.78, 1.28, own) * CGFloat(pulse)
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
        skin.deep.mix(skin.light, tone)
    }

    private static func makeParticles() -> [Particle] {
        var state: UInt64 = 0xA17E_3C2D_C0FF
        func unit() -> Double {
            state = state &* 6364136223846793005 &+ 1
            return Double(state >> 33) / Double(UInt64(1) << 31)
        }
        var items: [Particle] = []
        items.reserveCapacity(320)
        for index in 0..<320 {
            let dust = index >= 220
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

    private func smooth(_ t: Double) -> Double {
        let x = min(1, max(0, t))
        return x * x * (3 - 2 * x)
    }
}

private struct BreathMark: View {
    var skin: BreathSkin
    private let side: CGFloat = 96

    var body: some View {
        TimelineView(.animation) { timeline in
            let inhale = BreathModel.inhaleSeconds
            let cycle = inhale + BreathModel.exhaleSeconds
            let into = timeline.date.timeIntervalSinceReferenceDate.truncatingRemainder(dividingBy: cycle)
            let breathingIn = into < inhale
            let local = breathingIn ? into : into - inhale
            BreathSphere(
                skin: skin,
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
            RisingLines(paragraphs: Language.chinese(model.languageChoice) ? chineseMeaning : englishMeaning)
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

    private var chineseMeaning: [String] {
        [
            "《庄子》里写着吐故纳新：把浊气吐出去，把清气纳进来。《素问》说「肺者，气之本」。气匀了，心才静得下来。",
            "这一口呼得比吸得长，是把气慢慢放掉，不是较劲。不计数，也不评分。做完就好。",
            "AI 把事情做快了，核对、选择和切换却堆回来，人越用越停不下来，注意力碎掉，气也乱了。这一口呼吸，是把气慢慢放回去。",
        ]
    }

    private var englishMeaning: [String] {
        [
            "The Zhuangzi writes of breathing out the stale and drawing in the fresh. The Suwen says the lung is the root of qi. When the breath is even, the mind can be still.",
            "This exhale is longer than the inhale. It lets the breath out slowly. There is no count and no score. When it is done, it is done.",
            "AI made the work faster. Checking, choosing, and switching piled back up, and it got harder to stop. Attention came apart, and the breath with it. This breath puts it back.",
        ]
    }
}
