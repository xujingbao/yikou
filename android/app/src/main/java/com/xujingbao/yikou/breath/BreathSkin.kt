package com.xujingbao.yikou.breath

import androidx.compose.ui.graphics.Color

class Rgb(val red: Float, val green: Float, val blue: Float) {
    fun mix(other: Rgb, amount: Float, alpha: Float): Color = Color(
        red = red + (other.red - red) * amount,
        green = green + (other.green - green) * amount,
        blue = blue + (other.blue - blue) * amount,
        alpha = alpha.coerceIn(0f, 1f),
    )

    val color: Color get() = Color(red, green, blue)
}

enum class BreathSkin(
    val key: String,
    val glow: Rgb,
    val deep: Rgb,
    val light: Rgb,
    private val zh: String,
    private val en: String,
) {
    TEAL("teal", Rgb(0.16f, 0.62f, 0.66f), Rgb(0.05f, 0.40f, 0.46f), Rgb(0.74f, 0.96f, 0.96f), "青", "Teal"),
    VIOLET("violet", Rgb(0.55f, 0.32f, 0.96f), Rgb(0.48f, 0.18f, 0.86f), Rgb(0.89f, 0.76f, 1.0f), "紫", "Violet"),
    AMBER("amber", Rgb(0.90f, 0.48f, 0.18f), Rgb(0.72f, 0.30f, 0.08f), Rgb(1.0f, 0.86f, 0.64f), "暖", "Amber"),
    MOSS("moss", Rgb(0.30f, 0.62f, 0.36f), Rgb(0.10f, 0.40f, 0.22f), Rgb(0.78f, 0.96f, 0.80f), "苔", "Moss"),
    INK("ink", Rgb(0.28f, 0.42f, 0.58f), Rgb(0.12f, 0.20f, 0.32f), Rgb(0.78f, 0.86f, 0.94f), "墨", "Ink");

    val accent: Color get() = glow.color

    fun label(chinese: Boolean): String = if (chinese) zh else en

    companion object {
        fun from(key: String?): BreathSkin = entries.firstOrNull { it.key == key } ?: TEAL
    }
}
