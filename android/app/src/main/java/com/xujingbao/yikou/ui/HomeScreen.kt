package com.xujingbao.yikou.ui

import androidx.compose.foundation.background
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.Spacer
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.height
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.safeDrawingPadding
import androidx.compose.foundation.layout.widthIn
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.material3.Button
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.Text
import androidx.compose.material3.TextButton
import androidx.compose.runtime.Composable
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.unit.dp
import com.xujingbao.yikou.BreathModel

@Composable
fun HomeScreen(model: BreathModel, onSettings: () -> Unit) {
    val scheme = MaterialTheme.colorScheme
    Box(
        Modifier
            .fillMaxSize()
            .background(scheme.background)
            .background(model.skin.accent.copy(alpha = 0.06f))
            .safeDrawingPadding(),
    ) {
        TextButton(onClick = onSettings, modifier = Modifier.align(Alignment.TopEnd).padding(8.dp)) {
            Text(model.s("设置", "Settings"))
        }
        Column(
            Modifier.fillMaxSize().padding(horizontal = 24.dp),
            horizontalAlignment = Alignment.CenterHorizontally,
            verticalArrangement = Arrangement.Center,
        ) {
            Spacer(Modifier.weight(1f))
            BreathMark(model.skin, 180.dp)
            Spacer(Modifier.height(28.dp))
            Text(
                model.s("一口", "Yikou"),
                style = MaterialTheme.typography.headlineLarge,
                fontWeight = FontWeight.SemiBold,
                color = scheme.onBackground,
            )
            Spacer(Modifier.height(8.dp))
            Text(
                model.s("跟着呼吸一分钟。", "Breathe for one minute."),
                style = MaterialTheme.typography.bodyLarge,
                color = scheme.onBackground.copy(alpha = 0.6f),
            )
            Spacer(Modifier.weight(1f))
            Button(
                onClick = model::begin,
                modifier = Modifier.widthIn(max = 260.dp).fillMaxWidth().height(52.dp),
            ) {
                Text(model.s("开始", "Start"), style = MaterialTheme.typography.titleMedium)
            }
            Spacer(Modifier.height(14.dp))
            Text(
                model.s("吸 4 秒，呼 6 秒，六次。", "Inhale 4 s, exhale 6 s, six times."),
                style = MaterialTheme.typography.bodySmall,
                color = scheme.onBackground.copy(alpha = 0.4f),
            )
            Spacer(Modifier.height(32.dp))
        }
    }
}
