package com.xujingbao.yikou.ui

import androidx.compose.foundation.Canvas
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.size
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.runtime.LaunchedEffect
import androidx.compose.runtime.State
import androidx.compose.runtime.mutableDoubleStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.withFrameNanos
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.clip
import androidx.compose.ui.geometry.Offset
import androidx.compose.ui.graphics.Brush
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.graphics.Shadow
import androidx.compose.ui.graphics.drawscope.DrawScope
import androidx.compose.foundation.shape.CircleShape
import androidx.compose.ui.text.TextStyle
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.unit.Dp
import androidx.compose.ui.unit.TextUnit
import androidx.compose.ui.unit.sp
import com.xujingbao.yikou.breath.BreathParticles
import com.xujingbao.yikou.breath.BreathRhythm
import com.xujingbao.yikou.breath.BreathSample
import com.xujingbao.yikou.breath.BreathSkin
import com.xujingbao.yikou.breath.nowSeconds

/** 每帧更新一次的时钟。只在绘制阶段读，不触发重组。 */
@Composable
private fun rememberFrameClock(): State<Double> {
    val clock = remember { mutableDoubleStateOf(nowSeconds()) }
    LaunchedEffect(Unit) {
        while (true) {
            withFrameNanos { clock.doubleValue = nowSeconds() }
        }
    }
    return clock
}

@Composable
fun BreathSphere(
    skin: BreathSkin,
    started: Double,
    duration: Double,
    inhaling: Boolean,
    word: String,
    side: Dp,
    wordSize: TextUnit = 26.sp,
) {
    val clock = rememberFrameClock()
    Box(Modifier.size(side), contentAlignment = Alignment.Center) {
        Canvas(Modifier.size(side)) {
            val now = clock.value
            drawBreath(BreathParticles.sample(now, started, duration, inhaling), now, skin)
        }
        if (word.isNotEmpty()) {
            Text(
                word,
                style = TextStyle(
                    color = Color.White,
                    fontSize = wordSize,
                    fontWeight = FontWeight.Medium,
                    shadow = Shadow(skin.accent.copy(alpha = 0.7f), blurRadius = 16f),
                ),
            )
        }
    }
}

/** 没有字的圆，自己按 4/6 呼吸。 */
@Composable
fun BreathMark(skin: BreathSkin, side: Dp) {
    val clock = rememberFrameClock()
    Canvas(Modifier.size(side).clip(CircleShape)) {
        val now = clock.value
        val inhale = BreathRhythm.INHALE_SECONDS
        val cycle = inhale + BreathRhythm.EXHALE_SECONDS
        val into = now % cycle
        val breathingIn = into < inhale
        val local = if (breathingIn) into else into - inhale
        val duration = if (breathingIn) inhale else BreathRhythm.EXHALE_SECONDS
        drawBreath(BreathParticles.sample(now, now - local, duration, breathingIn), now, skin)
    }
}

fun DrawScope.drawBreath(sample: BreathSample, clock: Double, skin: BreathSkin) {
    val side = size.minDimension
    val center = Offset(size.width / 2, size.height / 2)
    val (radius, glow) = BreathParticles.field(sample, side, skin)
    drawCircle(
        brush = Brush.radialGradient(listOf(glow, Color.Transparent), center = center, radius = radius),
        radius = radius,
        center = center,
    )
    BreathParticles.forEachDot(sample, clock, skin, side) { dot ->
        drawCircle(dot.color, dot.radius, Offset(dot.x, dot.y))
    }
}
