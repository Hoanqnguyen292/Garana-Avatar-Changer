package io.github.hoanqnguyen292.garanaavatar

import android.content.Context
import android.os.Bundle
import androidx.activity.ComponentActivity
import androidx.activity.compose.setContent
import androidx.activity.enableEdgeToEdge
import androidx.activity.viewModels
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.setValue
import io.github.hoanqnguyen292.garanaavatar.ui.AppThemeMode
import io.github.hoanqnguyen292.garanaavatar.ui.AvatarApp
import io.github.hoanqnguyen292.garanaavatar.ui.AvatarTheme

class MainActivity : ComponentActivity() {
    private val viewModel: MainViewModel by viewModels()

    override fun onCreate(savedInstanceState: Bundle?) {
        enableEdgeToEdge()
        super.onCreate(savedInstanceState)
        val preferences = getSharedPreferences(SETTINGS_PREFERENCES, Context.MODE_PRIVATE)
        setContent {
            var themeMode by remember {
                mutableStateOf(
                    AppThemeMode.fromStorage(preferences.getString(KEY_THEME_MODE, null)),
                )
            }
            AvatarTheme(themeMode = themeMode) {
                AvatarApp(
                    vm = viewModel,
                    themeMode = themeMode,
                    onThemeModeChange = { mode ->
                        themeMode = mode
                        preferences.edit().putString(KEY_THEME_MODE, mode.storageValue).apply()
                    },
                )
            }
        }
    }

    private companion object {
        const val SETTINGS_PREFERENCES = "garana_settings"
        const val KEY_THEME_MODE = "theme_mode"
    }
}
