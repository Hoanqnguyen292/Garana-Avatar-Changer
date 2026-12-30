package io.github.hoanqnguyen292.garanaavatar

import android.content.Context
import android.os.Bundle
import android.widget.Toast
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
        val preferences = getSharedPreferences(AppPreferences.NAME, Context.MODE_PRIVATE)
        val appContext = applicationContext
        setContent {
            var themeMode by remember {
                mutableStateOf(
                    AppThemeMode.fromStorage(
                        preferences.getString(AppPreferences.KEY_THEME_MODE, null),
                    ),
                )
            }
            var appIcon by remember { mutableStateOf(AppIconManager.current(appContext)) }
            AvatarTheme(themeMode = themeMode) {
                AvatarApp(
                    vm = viewModel,
                    themeMode = themeMode,
                    onThemeModeChange = { mode ->
                        themeMode = mode
                        preferences.edit()
                            .putString(AppPreferences.KEY_THEME_MODE, mode.storageValue)
                            .apply()
                    },
                    appIcon = appIcon,
                    onAppIconChange = { preset ->
                        if (AppIconManager.apply(appContext, preset)) {
                            appIcon = preset
                        } else {
                            Toast.makeText(
                                appContext,
                                R.string.settings_icon_failed,
                                Toast.LENGTH_SHORT,
                            ).show()
                        }
                    },
                )
            }
        }
    }
}
