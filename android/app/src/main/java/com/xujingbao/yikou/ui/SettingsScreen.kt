package com.xujingbao.yikou.ui

import androidx.activity.compose.BackHandler
import androidx.compose.foundation.background
import androidx.compose.foundation.border
import androidx.compose.foundation.clickable
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.Spacer
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.height
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.safeDrawingPadding
import androidx.compose.foundation.layout.size
import androidx.compose.foundation.rememberScrollState
import androidx.compose.foundation.shape.CircleShape
import androidx.compose.foundation.verticalScroll
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.SegmentedButton
import androidx.compose.material3.SegmentedButtonDefaults
import androidx.compose.material3.SingleChoiceSegmentedButtonRow
import androidx.compose.material3.Switch
import androidx.compose.material3.Text
import androidx.compose.material3.TextButton
import androidx.compose.runtime.Composable
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.semantics.contentDescription
import androidx.compose.ui.semantics.semantics
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.unit.dp
import com.xujingbao.yikou.BreathModel
import com.xujingbao.yikou.LanguageChoice
import com.xujingbao.yikou.ThemeChoice
import com.xujingbao.yikou.breath.BreathSkin

@Composable
fun SettingsScreen(model: BreathModel, onAbout: () -> Unit, onBack: () -> Unit) {
    BackHandler(onBack = onBack)
    val scheme = MaterialTheme.colorScheme
    Column(
        Modifier
            .fillMaxSize()
            .background(scheme.background)
            .safeDrawingPadding()
            .verticalScroll(rememberScrollState())
            .padding(horizontal = 20.dp),
    ) {
        Row(Modifier.fillMaxWidth().padding(vertical = 8.dp), verticalAlignment = Alignment.CenterVertically) {
            Text(
                model.s("设置", "Settings"),
                style = MaterialTheme.typography.titleLarge,
                fontWeight = FontWeight.SemiBold,
                color = scheme.onBackground,
                modifier = Modifier.weight(1f),
            )
            TextButton(onClick = onBack) { Text(model.s("完成", "Done")) }
        }
        Label(model.s("语言", "Language"))
        Choices(
            options = LanguageChoice.entries,
            selected = model.language,
            label = {
                when (it) {
                    LanguageChoice.SYSTEM -> model.s("跟随系统", "System")
                    LanguageChoice.ZH -> "中文"
                    LanguageChoice.EN -> "English"
                }
            },
            onSelect = model::updateLanguage,
        )
        Label(model.s("主题", "Theme"))
        Choices(
            options = ThemeChoice.entries,
            selected = model.theme,
            label = {
                when (it) {
                    ThemeChoice.SYSTEM -> model.s("跟随系统", "System")
                    ThemeChoice.LIGHT -> model.s("亮色", "Light")
                    ThemeChoice.DARK -> model.s("暗色", "Dark")
                }
            },
            onSelect = model::updateTheme,
        )
        Label(model.s("皮肤", "Skin"))
        SkinRow(model)
        Spacer(Modifier.height(12.dp))
        Toggle(model.s("提示音", "Sound"), model.soundOn, model::updateSound)
        Toggle(model.s("触感", "Haptics"), model.hapticsOn, model::updateHaptics)
        Text(
            model.s("吸气和呼气交换时，有一声很轻的提示或一下轻振。", "A quiet tone or a light tap marks each turn between inhale and exhale."),
            style = MaterialTheme.typography.bodySmall,
            color = scheme.onBackground.copy(alpha = 0.55f),
            modifier = Modifier.padding(top = 4.dp, bottom = 16.dp),
        )
        TextButton(onClick = onAbout) { Text(model.s("关于", "About")) }
        Text(
            model.s("也可以长按图标选「开始一口」，或在桌面放上一口的小组件。", "Long-press the icon for Start Yikou, or add the Yikou widget to your home screen."),
            style = MaterialTheme.typography.bodySmall,
            color = scheme.onBackground.copy(alpha = 0.55f),
            modifier = Modifier.padding(bottom = 24.dp),
        )
    }
}

@Composable
private fun Label(text: String) {
    Text(
        text,
        style = MaterialTheme.typography.labelLarge,
        color = MaterialTheme.colorScheme.onBackground.copy(alpha = 0.7f),
        modifier = Modifier.padding(top = 16.dp, bottom = 8.dp),
    )
}

@Composable
private fun <T> Choices(options: List<T>, selected: T, label: (T) -> String, onSelect: (T) -> Unit) {
    SingleChoiceSegmentedButtonRow(Modifier.fillMaxWidth()) {
        options.forEachIndexed { index, option ->
            SegmentedButton(
                selected = option == selected,
                onClick = { onSelect(option) },
                shape = SegmentedButtonDefaults.itemShape(index, options.size),
            ) { Text(label(option)) }
        }
    }
}

@Composable
private fun SkinRow(model: BreathModel) {
    Row(horizontalArrangement = Arrangement.spacedBy(12.dp)) {
        BreathSkin.entries.forEach { skin ->
            val ring = if (skin == model.skin) MaterialTheme.colorScheme.onBackground else Color.Transparent
            Box(
                Modifier
                    .size(34.dp)
                    .border(1.5.dp, ring, CircleShape)
                    .padding(4.dp)
                    .background(skin.accent, CircleShape)
                    .clickable { model.updateSkin(skin) }
                    .semantics { contentDescription = skin.label(model.chinese) },
            )
        }
    }
}

@Composable
private fun Toggle(title: String, checked: Boolean, onChange: (Boolean) -> Unit) {
    Row(Modifier.fillMaxWidth().padding(vertical = 6.dp), verticalAlignment = Alignment.CenterVertically) {
        Text(title, color = MaterialTheme.colorScheme.onBackground, modifier = Modifier.weight(1f))
        Switch(checked = checked, onCheckedChange = onChange)
    }
}
