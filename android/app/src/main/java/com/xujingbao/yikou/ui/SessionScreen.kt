package com.xujingbao.yikou.ui

import androidx.activity.compose.BackHandler
import androidx.compose.foundation.background
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.Spacer
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.height
import androidx.compose.foundation.layout.size
import androidx.compose.foundation.layout.safeDrawingPadding
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.OutlinedButton
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.runtime.DisposableEffect
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.alpha
import androidx.compose.ui.platform.LocalView
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.unit.dp
import com.xujingbao.yikou.BreathModel
import com.xujingbao.yikou.breath.BreathStep

/** 全屏的呼吸页。做完显示「好了」后自己收起；中途结束或返回不显示「好了」。 */
@Composable
fun SessionScreen(model: BreathModel) {
    val view = LocalView.current
    DisposableEffect(Unit) {
        view.keepScreenOn = true
        onDispose { view.keepScreenOn = false }
    }
    BackHandler { model.stop() }
    val scheme = MaterialTheme.colorScheme
    Column(
        Modifier.fillMaxSize().background(scheme.background).safeDrawingPadding(),
        horizontalAlignment = Alignment.CenterHorizontally,
    ) {
        Spacer(Modifier.weight(1f))
        Box(Modifier.size(340.dp), contentAlignment = Alignment.Center) {
            if (model.running) {
                val inhaling = model.step == BreathStep.INHALE
                BreathSphere(
                    skin = model.skin,
                    started = model.phaseBegan,
                    duration = model.phaseDuration,
                    inhaling = inhaling,
                    word = if (inhaling) model.s("吸气", "Inhale") else model.s("呼气", "Exhale"),
                    side = 340.dp,
                )
            } else {
                val done = model.step == BreathStep.DONE
                Column(horizontalAlignment = Alignment.CenterHorizontally) {
                    Text(
                        if (done) model.s("好了", "Done") else model.s("一口", "Yikou"),
                        style = MaterialTheme.typography.headlineLarge,
                        fontWeight = FontWeight.SemiBold,
                        color = scheme.onBackground,
                    )
                    Spacer(Modifier.height(10.dp))
                    Text(
                        if (done) model.s("这一分钟到了。", "That minute is done.") else model.s("跟着呼吸一分钟。", "Breathe for one minute."),
                        color = scheme.onBackground.copy(alpha = 0.6f),
                    )
                }
            }
        }
        Spacer(Modifier.weight(1f))
        OutlinedButton(
            onClick = model::stop,
            enabled = model.running,
            modifier = Modifier.alpha(if (model.running) 1f else 0f),
        ) {
            Text(model.s("结束", "End"))
        }
        Spacer(Modifier.height(40.dp))
    }
}
