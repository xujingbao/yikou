package com.xujingbao.yikou.breath

import androidx.compose.ui.graphics.Color
import kotlin.math.PI
import kotlin.math.abs
import kotlin.math.cos
import kotlin.math.exp
import kotlin.math.max
import kotlin.math.min
import kotlin.math.sin
import kotlin.math.sqrt

class BreathSample(val elapsed: Double, val span: Double, val fill: Double, val inhaling: Boolean)

/**
 * 粒子跟着吸气散开、呼气收回。公式与 Swift 版 BreathParticles 一致，
 * 尺寸以 228 为基准等比缩放。只算位置和颜色，画在哪里由调用方决定。
 */
object BreathParticles {
    private const val BASE = 228f

    private class Particle(
        val angle: Double,
        val base: Float,
        val size: Float,
        val lag: Double,
        val tone: Float,
        val alpha: Double,
        val seed: Double,
    )

    private val particles: List<Particle> = makeParticles()

    fun sample(now: Double, started: Double, duration: Double, inhaling: Boolean): BreathSample {
        val elapsed = max(0.0, now - started)
        val span = max(duration, 0.01)
        val shaped = ease(min(1.0, elapsed / span))
        return BreathSample(elapsed, span, if (inhaling) shaped else 1 - shaped, inhaling)
    }

    /** 吸满时不动的一帧。 */
    fun still(): BreathSample =
        BreathSample(BreathRhythm.INHALE_SECONDS, BreathRhythm.INHALE_SECONDS, 1.0, true)

    /** 背后那团光：半径和中心颜色。外圈透明。 */
    fun field(sample: BreathSample, side: Float, skin: BreathSkin): Pair<Float, Color> {
        val k = side / BASE
        val radius = lerp(72f, 116f, sample.fill) * k
        return radius to skin.accent.copy(alpha = (0.16 + 0.34 * sample.fill).toFloat())
    }

    class Dot(val x: Float, val y: Float, val radius: Float, val color: Color)

    fun forEachDot(sample: BreathSample, clock: Double, skin: BreathSkin, side: Float, dot: (Dot) -> Unit) {
        for (particle in particles) {
            dot(compute(particle, sample, clock, skin, side))
        }
    }

    private fun compute(particle: Particle, sample: BreathSample, clock: Double, skin: BreathSkin, side: Float): Dot {
        val k = side / BASE
        val center = side / 2
        val own = fill(sample, particle.lag)
        val rate = 0.28 + (particle.seed / 24) * 0.62
        val breathe = lerp(0.46f, 1f, own)
        val radial = 1 + 0.055 * sin(clock * rate + particle.seed * 0.37)
        val reach = particle.base * 104 * breathe * radial.toFloat()
        val angle = particle.angle + sin(clock * rate * 0.55 + particle.seed) * 0.22
        val drift = (sin(clock * rate + particle.seed) * 6.5).toFloat()
        val driftY = (cos(clock * rate * 0.83 + particle.seed * 1.15) * 6.5).toFloat()
        val x = center + cos(angle).toFloat() * reach * k + drift * k
        val y = center + sin(angle).toFloat() * reach * k + driftY * k
        val delta = abs(particle.base - sample.fill)
        val near = exp(-(delta * delta) / 0.10)
        val pocket = smooth((reach / 36).toDouble())
        val twinkle = 0.78 + 0.22 * sin(clock * rate * 1.15 + particle.seed * 0.8)
        val alpha = particle.alpha * (0.36 + 0.64 * near) * (0.42 + 0.58 * pocket) * twinkle
        val pulse = 0.94 + 0.06 * sin(clock * rate * 1.3 + particle.seed)
        val diameter = particle.size * lerp(0.78f, 1.28f, own) * pulse.toFloat() * k
        return Dot(x, y, diameter / 2, skin.deep.mix(skin.light, particle.tone, alpha.toFloat()))
    }

    /** 慢起、中段展开、到顶停住。吸气和呼气都走这条曲线。 */
    private fun ease(t: Double): Double = 0.5 - 0.5 * cos(t.coerceIn(0.0, 1.0) * PI)

    private fun fill(sample: BreathSample, lag: Double): Double {
        val shaped = ease(min(1.0, max(0.0, sample.elapsed - lag) / sample.span))
        val value = if (sample.inhaling) shaped else 1 - shaped
        val remain = sample.span - sample.elapsed
        val settle = 0.55
        if (remain >= settle) return value
        val end = if (sample.inhaling) 1.0 else 0.0
        return value + (end - value) * ease((settle - remain) / settle)
    }

    private fun makeParticles(): List<Particle> {
        var state = 0xA17E3C2DC0FFL
        fun unit(): Double {
            state = state * 6364136223846793005L + 1
            return (state ushr 33).toDouble() / (1L shl 31).toDouble()
        }
        return List(320) { index ->
            val dust = index >= 220
            val lobe = (unit() * 5).toInt()
            val angle = if (dust) unit() * 2 * PI else lobe * 1.31 + 0.4 + (unit() - 0.5) * 1.45
            val reach = if (dust) sqrt(unit()) else min(1.0, max(0.05, 0.18 + unit() * 0.78))
            val size = if (dust) 0.7 + unit() * 1.2 else 1.5 + unit() * unit() * 4.6
            Particle(
                angle = angle,
                base = reach.toFloat(),
                size = size.toFloat(),
                lag = unit() * 0.62,
                tone = (0.28 + unit() * 0.72).toFloat(),
                alpha = if (dust) 0.4 + unit() * 0.45 else 0.32 + unit() * 0.58,
                seed = unit() * 24,
            )
        }
    }

    private fun lerp(from: Float, to: Float, t: Double): Float = from + (to - from) * t.toFloat()

    private fun smooth(t: Double): Double {
        val x = t.coerceIn(0.0, 1.0)
        return x * x * (3 - 2 * x)
    }
}
