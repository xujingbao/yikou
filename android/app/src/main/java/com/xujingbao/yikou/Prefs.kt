package com.xujingbao.yikou

import android.content.Context
import androidx.core.content.edit
import com.xujingbao.yikou.breath.BreathSkin
import java.util.Locale

enum class LanguageChoice(val key: String) { SYSTEM("system"), ZH("zh"), EN("en") }

enum class ThemeChoice(val key: String) { SYSTEM("system"), LIGHT("light"), DARK("dark") }

/** 和 macOS 版同样的键名。没存过就是默认值：跟随系统、青、提示音关、触感开。 */
class Prefs(context: Context) {
    private val store = context.getSharedPreferences("yikou", Context.MODE_PRIVATE)

    var language: LanguageChoice
        get() = LanguageChoice.entries.firstOrNull { it.key == store.getString(LANGUAGE, null) } ?: LanguageChoice.SYSTEM
        set(value) = store.edit { if (value == LanguageChoice.SYSTEM) remove(LANGUAGE) else putString(LANGUAGE, value.key) }

    var theme: ThemeChoice
        get() = ThemeChoice.entries.firstOrNull { it.key == store.getString(THEME, null) } ?: ThemeChoice.SYSTEM
        set(value) = store.edit { if (value == ThemeChoice.SYSTEM) remove(THEME) else putString(THEME, value.key) }

    var skin: BreathSkin
        get() = BreathSkin.from(store.getString(SKIN, null))
        set(value) = store.edit { if (value == BreathSkin.TEAL) remove(SKIN) else putString(SKIN, value.key) }

    var soundOn: Boolean
        get() = store.getBoolean(SOUND, false)
        set(value) = store.edit { putBoolean(SOUND, value) }

    var hapticsOn: Boolean
        get() = store.getBoolean(HAPTICS, true)
        set(value) = store.edit { putBoolean(HAPTICS, value) }

    companion object {
        private const val LANGUAGE = "yikou.language"
        private const val THEME = "yikou.theme"
        private const val SKIN = "yikou.skin"
        private const val SOUND = "yikou.soundOn"
        private const val HAPTICS = "yikou.hapticsOn"

        fun chinese(choice: LanguageChoice): Boolean = when (choice) {
            LanguageChoice.ZH -> true
            LanguageChoice.EN -> false
            LanguageChoice.SYSTEM -> Locale.getDefault().language == "zh"
        }
    }
}
