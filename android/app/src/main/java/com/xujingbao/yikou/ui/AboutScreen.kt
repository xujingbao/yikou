package com.xujingbao.yikou.ui

import androidx.activity.compose.BackHandler
import androidx.compose.foundation.background
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.Spacer
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.height
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.safeDrawingPadding
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.Text
import androidx.compose.material3.TextButton
import androidx.compose.runtime.Composable
import androidx.compose.runtime.key
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.platform.LocalContext
import androidx.compose.ui.platform.LocalUriHandler
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.unit.dp
import com.xujingbao.yikou.BreathModel
import com.xujingbao.yikou.breath.Meaning

@Composable
fun AboutScreen(model: BreathModel, onBack: () -> Unit) {
    BackHandler(onBack = onBack)
    val scheme = MaterialTheme.colorScheme
    val context = LocalContext.current
    val uri = LocalUriHandler.current
    val version = context.packageManager.getPackageInfo(context.packageName, 0).versionName ?: "0.1.0"
    Column(
        Modifier.fillMaxSize().background(scheme.background).safeDrawingPadding().padding(horizontal = 28.dp),
        horizontalAlignment = Alignment.CenterHorizontally,
    ) {
        TextButton(onClick = onBack, modifier = Modifier.align(Alignment.Start)) { Text(model.s("返回", "Back")) }
        Spacer(Modifier.height(12.dp))
        BreathMark(model.skin, 120.dp)
        Spacer(Modifier.height(12.dp))
        Text(
            model.s("一口", "Yikou"),
            style = MaterialTheme.typography.titleLarge,
            fontWeight = FontWeight.SemiBold,
            color = scheme.onBackground,
        )
        Text(
            model.s("版本 $version", "Version $version"),
            style = MaterialTheme.typography.bodyMedium,
            color = scheme.onBackground.copy(alpha = 0.6f),
            modifier = Modifier.padding(top = 4.dp),
        )
        Text(
            model.s("跟着呼吸一分钟。", "Breathe for one minute."),
            style = MaterialTheme.typography.bodyMedium,
            color = scheme.onBackground.copy(alpha = 0.6f),
            modifier = Modifier.padding(top = 8.dp),
        )
        Spacer(Modifier.height(24.dp))
        key(model.language) {
            RisingLines(Meaning.paragraphs(model.chinese), Modifier.fillMaxWidth())
        }
        Spacer(Modifier.weight(1f))
        TextButton(onClick = { uri.openUri("https://uecstudio.com/yikou/") }) {
            Text("uecstudio.com/yikou", style = MaterialTheme.typography.bodySmall)
        }
        Text(
            "© 2026 UEC Studio",
            style = MaterialTheme.typography.bodySmall,
            color = scheme.onBackground.copy(alpha = 0.6f),
            modifier = Modifier.padding(bottom = 20.dp),
        )
    }
}
