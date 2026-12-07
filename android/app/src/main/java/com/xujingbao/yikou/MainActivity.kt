package com.xujingbao.yikou

import android.content.Intent
import android.os.Bundle
import androidx.activity.ComponentActivity
import androidx.activity.SystemBarStyle
import androidx.activity.compose.setContent
import androidx.activity.enableEdgeToEdge
import androidx.activity.viewModels
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.saveable.rememberSaveable
import androidx.compose.runtime.setValue
import com.xujingbao.yikou.ui.AboutScreen
import com.xujingbao.yikou.ui.HomeScreen
import com.xujingbao.yikou.ui.SessionScreen
import com.xujingbao.yikou.ui.SettingsScreen
import com.xujingbao.yikou.ui.YikouTheme
import com.xujingbao.yikou.ui.isDark

private enum class Screen { HOME, SETTINGS, ABOUT }

class MainActivity : ComponentActivity() {
    private val model: BreathModel by viewModels()

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        if (savedInstanceState == null) handle(intent)
        setContent {
            val dark = isDark(model.theme)
            enableEdgeToEdge(
                statusBarStyle = SystemBarStyle.auto(android.graphics.Color.TRANSPARENT, android.graphics.Color.TRANSPARENT) { dark },
                navigationBarStyle = SystemBarStyle.auto(android.graphics.Color.TRANSPARENT, android.graphics.Color.TRANSPARENT) { dark },
            )
            YikouTheme(model.theme, model.skin) {
                var screen by rememberSaveable { mutableStateOf(Screen.HOME) }
                when {
                    model.presented -> SessionScreen(model)
                    screen == Screen.SETTINGS -> SettingsScreen(
                        model,
                        onAbout = { screen = Screen.ABOUT },
                        onBack = { screen = Screen.HOME },
                    )
                    screen == Screen.ABOUT -> AboutScreen(model, onBack = { screen = Screen.SETTINGS })
                    else -> HomeScreen(model, onSettings = { screen = Screen.SETTINGS })
                }
            }
        }
    }

    override fun onNewIntent(intent: Intent) {
        super.onNewIntent(intent)
        handle(intent)
    }

    /** 离开前台就停下，不出现「好了」。 */
    override fun onStop() {
        super.onStop()
        if (!isChangingConfigurations && model.presented) model.stop()
    }

    private fun handle(intent: Intent?) {
        val data = intent?.data ?: return
        if (data.scheme == "yikou" && data.host == "start") model.begin()
    }
}
