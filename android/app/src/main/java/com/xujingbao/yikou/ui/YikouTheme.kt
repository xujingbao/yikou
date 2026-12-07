package com.xujingbao.yikou.ui

import androidx.compose.foundation.isSystemInDarkTheme
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.darkColorScheme
import androidx.compose.material3.lightColorScheme
import androidx.compose.runtime.Composable
import com.xujingbao.yikou.ThemeChoice
import com.xujingbao.yikou.breath.BreathSkin

@Composable
fun isDark(theme: ThemeChoice): Boolean = when (theme) {
    ThemeChoice.SYSTEM -> isSystemInDarkTheme()
    ThemeChoice.LIGHT -> false
    ThemeChoice.DARK -> true
}

@Composable
fun YikouTheme(theme: ThemeChoice, skin: BreathSkin, content: @Composable () -> Unit) {
    val scheme = if (isDark(theme)) {
        darkColorScheme(primary = skin.accent, secondary = skin.accent)
    } else {
        lightColorScheme(primary = skin.accent, secondary = skin.accent)
    }
    MaterialTheme(colorScheme = scheme, content = content)
}
