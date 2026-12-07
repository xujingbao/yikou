package com.xujingbao.yikou.ui

import androidx.compose.foundation.gestures.detectVerticalDragGestures
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.BoxWithConstraints
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.Spacer
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.height
import androidx.compose.foundation.layout.offset
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.runtime.LaunchedEffect
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableDoubleStateOf
import androidx.compose.runtime.mutableFloatStateOf
import androidx.compose.runtime.mutableIntStateOf
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.setValue
import androidx.compose.runtime.withFrameNanos
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.clipToBounds
import androidx.compose.ui.draw.drawWithContent
import androidx.compose.ui.graphics.BlendMode
import androidx.compose.ui.graphics.Brush
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.graphics.CompositingStrategy
import androidx.compose.ui.graphics.graphicsLayer
import androidx.compose.ui.input.pointer.pointerInput
import androidx.compose.ui.layout.onSizeChanged
import androidx.compose.ui.platform.LocalDensity
import androidx.compose.ui.text.TextStyle
import androidx.compose.ui.text.rememberTextMeasurer
import androidx.compose.ui.text.style.TextAlign
import androidx.compose.ui.unit.IntOffset
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp
import com.xujingbao.yikou.breath.nowSeconds
import kotlin.math.max
import kotlin.math.roundToInt

private val VIEWPORT = 156.dp
private val SPACING = 16.dp
private val SPEED = 10.dp

/** 关于页的意义。一句一行，太长就在逗号处断开，再匀速慢慢上移；可以上下拖，松开后接着滚。 */
@Composable
fun RisingLines(paragraphs: List<String>, modifier: Modifier = Modifier) {
    val density = LocalDensity.current
    val measurer = rememberTextMeasurer()
    val style = TextStyle(
        fontSize = 13.sp,
        lineHeight = 19.sp,
        textAlign = TextAlign.Center,
        color = MaterialTheme.colorScheme.onBackground.copy(alpha = 0.8f),
    )
    val spacingPx = with(density) { SPACING.toPx() }
    val speedPx = with(density) { SPEED.toPx() }

    var now by remember { mutableDoubleStateOf(nowSeconds()) }
    var started by remember { mutableDoubleStateOf(nowSeconds()) }
    var pausedAt by remember { mutableStateOf<Double?>(null) }
    var drag by remember { mutableFloatStateOf(0f) }
    var blockHeight by remember { mutableIntStateOf(0) }

    LaunchedEffect(Unit) {
        while (true) withFrameNanos { now = nowSeconds() }
    }

    fun shown(at: Double): Float {
        val period = blockHeight + spacingPx
        if (period <= 1) return 0f
        val traveled = (max(0.0, at - started) * speedPx).toFloat() % period
        var value = (-traveled + drag) % period
        if (value > 0) value -= period
        return value
    }

    fun finishDrag() {
        val period = blockHeight + spacingPx
        if (period > 1) {
            var traveled = (-shown(nowSeconds())) % period
            if (traveled < 0) traveled += period
            started = nowSeconds() - traveled / speedPx
        }
        pausedAt = null
        drag = 0f
    }

    BoxWithConstraints(
        modifier
            .height(VIEWPORT)
            .clipToBounds()
            .graphicsLayer(compositingStrategy = CompositingStrategy.Offscreen)
            .drawWithContent {
                drawContent()
                drawRect(
                    Brush.verticalGradient(0f to Color.Black, 0.84f to Color.Black, 1f to Color.Transparent),
                    blendMode = BlendMode.DstIn,
                )
            }
            .pointerInput(Unit) {
                detectVerticalDragGestures(
                    onDragStart = { if (pausedAt == null) pausedAt = nowSeconds() },
                    onDragEnd = { finishDrag() },
                    onDragCancel = { finishDrag() },
                    onVerticalDrag = { _, dy -> drag += dy },
                )
            },
    ) {
        val limit = max(with(density) { 120.dp.toPx() }, constraints.maxWidth * 0.7f)
        val rows = remember(paragraphs, limit) {
            rows(paragraphs) { measurer.measure(it, style).size.width <= limit }
        }
        Column(
            Modifier.fillMaxWidth().offset { IntOffset(0, shown(pausedAt ?: now).roundToInt()) },
            verticalArrangement = Arrangement.spacedBy(SPACING),
        ) {
            Block(rows, style, Modifier.onSizeChanged { blockHeight = it.height })
            Block(rows, style, Modifier)
        }
    }
}

@Composable
private fun Block(rows: List<String>, style: TextStyle, modifier: Modifier) {
    Column(
        modifier.fillMaxWidth(),
        horizontalAlignment = Alignment.CenterHorizontally,
        verticalArrangement = Arrangement.spacedBy(SPACING),
    ) {
        Spacer(Modifier.height(VIEWPORT / 2 - SPACING))
        rows.forEach { Text(it, style = style, modifier = Modifier.fillMaxWidth()) }
    }
}

/** 先按句断开。一句比画面宽的七成还长时，再在逗号或冒号处拆开。 */
private fun rows(paragraphs: List<String>, fits: (String) -> Boolean): List<String> =
    paragraphs.flatMap { paragraph -> sentences(paragraph).flatMap { wrap(it, fits) } }

private fun sentences(paragraph: String): List<String> {
    val result = mutableListOf<String>()
    val current = StringBuilder()
    for (c in paragraph) {
        current.append(c)
        if (c in "。！？") {
            current.toString().trim().takeIf { it.isNotEmpty() }?.let(result::add)
            current.clear()
        }
    }
    current.toString().trim().takeIf { it.isNotEmpty() }?.let(result::add)
    return result
}

private fun wrap(sentence: String, fits: (String) -> Boolean): List<String> {
    if (fits(sentence)) return listOf(sentence)
    val parts = clauses(sentence)
    if (parts.size <= 1) return listOf(sentence)
    val lines = mutableListOf<String>()
    var line = ""
    for (part in parts) {
        val next = line + part
        if (line.isEmpty() || fits(next)) {
            line = next
        } else {
            lines += line
            line = part
        }
    }
    if (line.isNotEmpty()) lines += line
    return lines
}

private fun clauses(sentence: String): List<String> {
    val parts = mutableListOf<String>()
    val current = StringBuilder()
    var depth = 0
    for (c in sentence) {
        if (c in "「『（《") depth += 1
        current.append(c)
        if (c in "」』）》") depth = max(0, depth - 1)
        if (depth == 0 && c in "，：") {
            parts += current.toString()
            current.clear()
        }
    }
    if (current.isNotEmpty()) parts += current.toString()
    return parts
}
