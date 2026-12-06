import SwiftUI

/// 粒子跟着吸气散开、呼气收回。各端共用这一份公式，尺寸以 228 为基准等比缩放。
struct BreathSphere: View {
    var skin: BreathSkin
    var started: Date
    var duration: Double
    var inhaling: Bool
    var word: String
    var side: CGFloat = 228
    var wordSize: CGFloat = 18

    var body: some View {
        TimelineView(.animation) { timeline in
            let sample = BreathParticles.sample(at: timeline.date, started: started, duration: duration, inhaling: inhaling)
            ZStack {
                Canvas { graphics, size in
                    BreathParticles.draw(sample, clock: timeline.date.timeIntervalSinceReferenceDate, skin: skin, in: graphics, size: size)
                }
                Text(word)
                    .font(.system(size: wordSize, weight: .medium, design: .rounded))
                    .foregroundStyle(.white)
                    .shadow(color: skin.accent.opacity(0.45 + 0.45 * sample.fill), radius: 3 + 7 * sample.fill)
            }
        }
        .frame(width: side, height: side)
    }
}

/// 不动的一帧，吸满。给小组件这种不能逐帧刷新的地方用。
struct BreathStill: View {
    var skin: BreathSkin
    var side: CGFloat

    var body: some View {
        Canvas { graphics, size in
            let sample = BreathSample(elapsed: BreathRhythm.inhaleSeconds, span: BreathRhythm.inhaleSeconds, fill: 1, inhaling: true)
            BreathParticles.draw(sample, clock: 0, skin: skin, in: graphics, size: size)
        }
        .frame(width: side, height: side)
    }
}

/// 关于页顶部的圆。没有字，自己按 4/6 呼吸。
struct BreathMark: View {
    var skin: BreathSkin
    var side: CGFloat = 96

    var body: some View {
        TimelineView(.animation) { timeline in
            let inhale = BreathRhythm.inhaleSeconds
            let cycle = inhale + BreathRhythm.exhaleSeconds
            let into = timeline.date.timeIntervalSinceReferenceDate.truncatingRemainder(dividingBy: cycle)
            let breathingIn = into < inhale
            let local = breathingIn ? into : into - inhale
            BreathSphere(
                skin: skin,
                started: timeline.date.addingTimeInterval(-local),
                duration: breathingIn ? inhale : BreathRhythm.exhaleSeconds,
                inhaling: breathingIn,
                word: "",
                side: side
            )
        }
        .frame(width: side, height: side)
        .clipShape(Circle())
    }
}

struct BreathSample {
    var elapsed: Double
    var span: Double
    var fill: Double
    var inhaling: Bool
}

enum BreathParticles {
    private static let base: CGFloat = 228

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

    static func sample(at date: Date, started: Date, duration: Double, inhaling: Bool) -> BreathSample {
        let elapsed = max(0, date.timeIntervalSince(started))
        let span = max(duration, 0.01)
        let shaped = ease(min(1, elapsed / span))
        return BreathSample(
            elapsed: elapsed,
            span: span,
            fill: inhaling ? shaped : 1 - shaped,
            inhaling: inhaling
        )
    }

    static func draw(_ sample: BreathSample, clock: Double, skin: BreathSkin, in graphics: GraphicsContext, size: CGSize) {
        let k = min(size.width, size.height) / base
        let center = CGPoint(x: size.width / 2, y: size.height / 2)
        let field = lerp(72, 116, sample.fill) * k
        graphics.fill(
            circle(center, field),
            with: .radialGradient(
                Gradient(colors: [skin.accent.opacity(0.16 + 0.34 * sample.fill), .clear]),
                center: center,
                startRadius: 4 * k,
                endRadius: field
            )
        )
        for particle in particles {
            let own = fill(sample, lag: particle.lag)
            let rate = 0.28 + (particle.seed / 24) * 0.62
            let breathe = lerp(0.46, 1, own)
            let radial = 1 + 0.055 * sin(clock * rate + particle.seed * 0.37)
            let reach = particle.base * 104 * breathe * CGFloat(radial)
            let angle = particle.angle + sin(clock * rate * 0.55 + particle.seed) * 0.22
            let drift = CGFloat(sin(clock * rate + particle.seed)) * 6.5
            let driftY = CGFloat(cos(clock * rate * 0.83 + particle.seed * 1.15)) * 6.5
            let spot = polar(center, angle, reach * k)
            let point = CGPoint(x: spot.x + drift * k, y: spot.y + driftY * k)
            let delta = abs(Double(particle.base) - sample.fill)
            let near = exp(-(delta * delta) / 0.10)
            let pocket = smooth(Double(reach / 36))
            let twinkle = 0.78 + 0.22 * sin(clock * rate * 1.15 + particle.seed * 0.8)
            let alpha = particle.alpha * (0.36 + 0.64 * near) * (0.42 + 0.58 * pocket) * twinkle
            let pulse = 0.94 + 0.06 * sin(clock * rate * 1.3 + particle.seed)
            let diameter = particle.size * lerp(0.78, 1.28, own) * CGFloat(pulse) * k
            let rect = CGRect(
                x: point.x - diameter / 2,
                y: point.y - diameter / 2,
                width: diameter,
                height: diameter
            )
            graphics.fill(Path(ellipseIn: rect), with: .color(skin.deep.mix(skin.light, particle.tone).opacity(alpha)))
        }
    }

    /// 慢起、中段展开、到顶停住。吸气和呼气都走这条曲线。
    private static func ease(_ t: Double) -> Double {
        0.5 - 0.5 * cos(min(1, max(0, t)) * .pi)
    }

    private static func fill(_ sample: BreathSample, lag: Double) -> Double {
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

    private static func circle(_ center: CGPoint, _ radius: CGFloat) -> Path {
        Path(ellipseIn: CGRect(x: center.x - radius, y: center.y - radius, width: radius * 2, height: radius * 2))
    }

    private static func polar(_ center: CGPoint, _ angle: Double, _ radius: CGFloat) -> CGPoint {
        CGPoint(
            x: center.x + CGFloat(cos(angle)) * radius,
            y: center.y + CGFloat(sin(angle)) * radius
        )
    }

    private static func lerp(_ from: CGFloat, _ to: CGFloat, _ t: Double) -> CGFloat {
        from + (to - from) * CGFloat(t)
    }

    private static func smooth(_ t: Double) -> Double {
        let x = min(1, max(0, t))
        return x * x * (3 - 2 * x)
    }
}
