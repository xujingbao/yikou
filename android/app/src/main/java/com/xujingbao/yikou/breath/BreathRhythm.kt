package com.xujingbao.yikou.breath

/** 吸 4 秒，呼 6 秒，六次。和 macOS、iOS 是同一份节奏，不进设置。 */
object BreathRhythm {
    const val INHALE_SECONDS = 4.0
    const val EXHALE_SECONDS = 6.0
    const val CYCLES = 6
    const val DONE_SECONDS = 1.2
}

enum class BreathStep { IDLE, INHALE, EXHALE, DONE }

/** 单调时钟，秒。粒子游动和阶段起点都用它。 */
fun nowSeconds(): Double = System.nanoTime() / 1_000_000_000.0
