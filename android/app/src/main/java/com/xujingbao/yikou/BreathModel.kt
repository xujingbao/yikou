package com.xujingbao.yikou

import android.app.Application
import android.media.AudioManager
import android.media.ToneGenerator
import android.os.Build
import android.os.VibrationEffect
import android.os.Vibrator
import android.os.VibratorManager
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableDoubleStateOf
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.setValue
import androidx.glance.appwidget.updateAll
import androidx.lifecycle.AndroidViewModel
import androidx.lifecycle.viewModelScope
import com.xujingbao.yikou.breath.BreathRhythm
import com.xujingbao.yikou.breath.BreathSkin
import com.xujingbao.yikou.breath.BreathStep
import com.xujingbao.yikou.breath.nowSeconds
import com.xujingbao.yikou.widget.YikouWidget
import kotlinx.coroutines.Job
import kotlinx.coroutines.delay
import kotlinx.coroutines.launch

class BreathModel(app: Application) : AndroidViewModel(app) {
    private val prefs = Prefs(app)

    var language by mutableStateOf(prefs.language)
        private set
    var theme by mutableStateOf(prefs.theme)
        private set
    var skin by mutableStateOf(prefs.skin)
        private set
    var soundOn by mutableStateOf(prefs.soundOn)
        private set
    var hapticsOn by mutableStateOf(prefs.hapticsOn)
        private set

    var step by mutableStateOf(BreathStep.IDLE)
        private set
    var phaseBegan by mutableDoubleStateOf(nowSeconds())
        private set
    var phaseDuration by mutableDoubleStateOf(BreathRhythm.INHALE_SECONDS)
        private set
    /** 呼吸页是否在最上面。做完或中途结束后收起。 */
    var presented by mutableStateOf(false)
        private set

    private var job: Job? = null
    private var tone: ToneGenerator? = null

    val running: Boolean get() = step == BreathStep.INHALE || step == BreathStep.EXHALE
    val chinese: Boolean get() = Prefs.chinese(language)

    fun s(zh: String, en: String): String = if (chinese) zh else en

    fun updateLanguage(value: LanguageChoice) { language = value; prefs.language = value; refreshWidget() }
    fun updateTheme(value: ThemeChoice) { theme = value; prefs.theme = value }
    fun updateSkin(value: BreathSkin) { skin = value; prefs.skin = value; refreshWidget() }

    private fun refreshWidget() {
        viewModelScope.launch { YikouWidget().updateAll(getApplication()) }
    }
    fun updateSound(value: Boolean) { soundOn = value; prefs.soundOn = value }
    fun updateHaptics(value: Boolean) { hapticsOn = value; prefs.hapticsOn = value }

    /** 立刻开始。正在吸气或呼气时不重来。 */
    fun begin() {
        presented = true
        if (running) return
        job?.cancel()
        job = viewModelScope.launch { run() }
    }

    /** 中途结束，不出现「好了」。 */
    fun stop() {
        job?.cancel()
        job = null
        step = BreathStep.IDLE
        presented = false
    }

    private suspend fun run() {
        repeat(BreathRhythm.CYCLES) {
            enter(BreathStep.INHALE, BreathRhythm.INHALE_SECONDS)
            delay(millis(BreathRhythm.INHALE_SECONDS))
            enter(BreathStep.EXHALE, BreathRhythm.EXHALE_SECONDS)
            delay(millis(BreathRhythm.EXHALE_SECONDS))
        }
        step = BreathStep.DONE
        delay(millis(BreathRhythm.DONE_SECONDS))
        step = BreathStep.IDLE
        presented = false
    }

    private fun enter(next: BreathStep, seconds: Double) {
        phaseBegan = nowSeconds()
        phaseDuration = seconds
        step = next
        cue(next == BreathStep.INHALE)
    }

    private fun millis(seconds: Double): Long = (seconds * 1000).toLong()

    private fun cue(inhaling: Boolean) {
        if (soundOn) {
            val generator = tone ?: ToneGenerator(AudioManager.STREAM_NOTIFICATION, 30).also { tone = it }
            generator.startTone(if (inhaling) ToneGenerator.TONE_PROP_ACK else ToneGenerator.TONE_PROP_BEEP, 90)
        }
        if (hapticsOn) {
            vibrator()?.vibrate(VibrationEffect.createOneShot(if (inhaling) 18 else 12, if (inhaling) 90 else 60))
        }
    }

    private fun vibrator(): Vibrator? {
        val context = getApplication<Application>()
        return if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S) {
            context.getSystemService(VibratorManager::class.java)?.defaultVibrator
        } else {
            @Suppress("DEPRECATION")
            context.getSystemService(Vibrator::class.java)
        }
    }

    override fun onCleared() {
        tone?.release()
        tone = null
    }
}
