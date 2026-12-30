// Copyright (c) 2026 Hoanqnguyen292. All rights reserved.
// Proprietary source-available license — see LICENSE in the repository root.

package io.github.hoanqnguyen292.garanaavatar

import android.content.ComponentName
import android.content.Context
import android.content.pm.PackageManager
import androidx.annotation.DrawableRes
import androidx.annotation.StringRes

/** Built-in launcher icons. The default alias is always part of the manifest. */
enum class AppIconPreset(
    val id: String,
    @StringRes val labelRes: Int,
    @DrawableRes val previewRes: Int,
    val aliasSuffix: String?,
) {
    Default("default", R.string.settings_icon_default, R.drawable.icon_preset_default, null),
    Apple("apple", R.string.settings_icon_apple, R.drawable.icon_preset_apple, "MainActivityApple"),
    Violet("violet", R.string.settings_icon_violet, R.drawable.icon_preset_violet, "MainActivityViolet"),
}

object AppIconManager {
    private const val DEFAULT_ALIAS = "MainActivityDefault"

    private fun component(context: Context, aliasSuffix: String?): ComponentName {
        val alias = aliasSuffix ?: DEFAULT_ALIAS
        return ComponentName(context.packageName, "${context.packageName}.$alias")
    }

    fun current(context: Context): AppIconPreset {
        val pm = context.packageManager
        val active = AppIconPreset.entries.firstOrNull { preset ->
            pm.getComponentEnabledSetting(component(context, preset.aliasSuffix)) ==
                PackageManager.COMPONENT_ENABLED_STATE_ENABLED
        }
        return active ?: AppIconPreset.Default
    }

    fun apply(context: Context, preset: AppIconPreset): Boolean {
        val pm = context.packageManager
        val target = component(context, preset.aliasSuffix)
        return runCatching {
            // Enable the new launcher entry first so there is never zero entries.
            pm.setComponentEnabledSetting(
                target,
                PackageManager.COMPONENT_ENABLED_STATE_ENABLED,
                PackageManager.DONT_KILL_APP,
            )
            AppIconPreset.entries.forEach { other ->
                if (other != preset) {
                    pm.setComponentEnabledSetting(
                        component(context, other.aliasSuffix),
                        PackageManager.COMPONENT_ENABLED_STATE_DISABLED,
                        PackageManager.DONT_KILL_APP,
                    )
                }
            }
            context.getSharedPreferences(AppPreferences.NAME, Context.MODE_PRIVATE)
                .edit()
                .putString(AppPreferences.KEY_APP_ICON, preset.id)
                .apply()
            true
        }.getOrDefault(false)
    }
}
