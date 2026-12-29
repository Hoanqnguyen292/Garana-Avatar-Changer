package io.github.hoanqnguyen292.garanaavatar.ui

import androidx.compose.runtime.Composable
import androidx.compose.runtime.remember
import androidx.compose.ui.graphics.Color
import top.yukonga.miuix.kmp.theme.ColorSchemeMode
import top.yukonga.miuix.kmp.theme.MiuixTheme
import top.yukonga.miuix.kmp.theme.ThemeController
import top.yukonga.miuix.kmp.theme.darkColorScheme
import top.yukonga.miuix.kmp.theme.lightColorScheme

enum class AppThemeMode(val storageValue: String) {
    System("system"),
    Light("light"),
    Dark("dark");

    val miuixMode: ColorSchemeMode
        get() = when (this) {
            System -> ColorSchemeMode.System
            Light -> ColorSchemeMode.Light
            Dark -> ColorSchemeMode.Dark
        }

    companion object {
        fun fromStorage(value: String?): AppThemeMode =
            entries.firstOrNull { it.storageValue == value } ?: System
    }
}

// Palette sampled from icon-android.png / icon-apple.png: deep black-teal,
// neon mint/cyan, lime highlight and soft warm pink.
private val LightColors = lightColorScheme().copy(
    primary = Color(0xFF00796B),
    onPrimary = Color(0xFFFFFFFF),
    primaryVariant = Color(0xFF00796B),
    onPrimaryVariant = Color(0xFFBFF4EA),
    primaryContainer = Color(0xFFC4F2E8),
    onPrimaryContainer = Color(0xFF003731),
    secondary = Color(0xFFE2F2EF),
    onSecondary = Color(0xFF0D2B29),
    secondaryVariant = Color(0xFFE4F3F0),
    onSecondaryVariant = Color(0xFF123B37),
    disabledSecondaryVariant = Color(0xFFEAF5F3),
    disabledOnSecondaryVariant = Color(0xFF9AB3AF),
    secondaryContainer = Color(0xFFE4F3F0),
    onSecondaryContainer = Color(0xFF3A5B57),
    secondaryContainerVariant = Color(0xFFE4F3F0),
    onSecondaryContainerVariant = Color(0xFF456763),
    tertiaryContainer = Color(0xFFD8F5DC),
    onTertiaryContainer = Color(0xFF1B6B3A),
    background = Color(0xFFF1FAF8),
    onBackground = Color(0xFF0A1F1E),
    onBackgroundVariant = Color(0xFF4E6B68),
    surface = Color(0xFFF1FAF8),
    onSurface = Color(0xFF0A1F1E),
    surfaceVariant = Color(0xFFFFFFFF),
    onSurfaceSecondary = Color(0xCC0A1F1E),
    onSurfaceVariantSummary = Color(0x990A1F1E),
    onSurfaceVariantActions = Color(0x66071C1B),
    disabledOnSurface = Color(0xFF9FB5B2),
    surfaceContainer = Color(0xFFFFFFFF),
    onSurfaceContainer = Color(0xFF0A1F1E),
    onSurfaceContainerVariant = Color(0xFF4E6B68),
    surfaceContainerHigh = Color(0xFFE7F4F2),
    onSurfaceContainerHigh = Color(0xFF3F5E5A),
    surfaceContainerHighest = Color(0xFFDCEFEC),
    onSurfaceContainerHighest = Color(0xFF0A1F1E),
    outline = Color(0xFFD3E7E3),
    dividerLine = Color(0xFFDFF0ED),
    error = Color(0xFFBA1A1A),
    onError = Color(0xFFFFFFFF),
    errorContainer = Color(0xFFFFE9E6),
    onErrorContainer = Color(0xFF5D1714),
    disabledPrimary = Color(0xFFC7E3DD),
    disabledOnPrimary = Color(0xFFFFFFFF),
    disabledPrimaryButton = Color(0xFFC7E3DD),
    disabledOnPrimaryButton = Color(0xFF5F807B),
    windowDimming = Color(0x66000000),
)

private val DarkColors = darkColorScheme().copy(
    primary = Color(0xFF3BE8C2),
    onPrimary = Color(0xFF00201B),
    primaryVariant = Color(0xFF3BE8C2),
    onPrimaryVariant = Color(0xFFB8FFF0),
    primaryContainer = Color(0xFF0C3A35),
    onPrimaryContainer = Color(0xFFB8FFF0),
    secondary = Color(0xFF14282B),
    onSecondary = Color(0xFFE6F5F2),
    secondaryVariant = Color(0xFF122326),
    onSecondaryVariant = Color(0xFFE0F2EE),
    disabledSecondaryVariant = Color(0xFF132528),
    disabledOnSecondaryVariant = Color(0xFF6F8A85),
    secondaryContainer = Color(0xFF0F1F22),
    onSecondaryContainer = Color(0xFF9DB5B1),
    secondaryContainerVariant = Color(0xFF112326),
    onSecondaryContainerVariant = Color(0xFF96AFAB),
    tertiaryContainer = Color(0xFF123322),
    onTertiaryContainer = Color(0xFF9BF37A),
    background = Color(0xFF050A0B),
    onBackground = Color(0xFFEAF7F4),
    onBackgroundVariant = Color(0xFF9FB8B4),
    surface = Color(0xFF050A0B),
    onSurface = Color(0xFFEAF7F4),
    surfaceVariant = Color(0xFF0D181A),
    onSurfaceSecondary = Color(0xCCEAF7F4),
    onSurfaceVariantSummary = Color(0x99EAF7F4),
    onSurfaceVariantActions = Color(0x66EAF7F4),
    disabledOnSurface = Color(0xFF5F7471),
    surfaceContainer = Color(0xFF0D181A),
    onSurfaceContainer = Color(0xFFEAF7F4),
    onSurfaceContainerVariant = Color(0xFF9DB5B1),
    surfaceContainerHigh = Color(0xFF122124),
    onSurfaceContainerHigh = Color(0xFFA9C1BD),
    surfaceContainerHighest = Color(0xFF17292C),
    onSurfaceContainerHighest = Color(0xFFEAF7F4),
    outline = Color(0xFF223A3D),
    dividerLine = Color(0xFF1A2E31),
    error = Color(0xFFFFB4AB),
    onError = Color(0xFF690005),
    errorContainer = Color(0xFF3B1210),
    onErrorContainer = Color(0xFFFFDAD6),
    disabledPrimary = Color(0xFF173B35),
    disabledOnPrimary = Color(0xFF7A9B94),
    disabledPrimaryButton = Color(0xFF173B35),
    disabledOnPrimaryButton = Color(0xFF7A9B94),
    windowDimming = Color(0x99000000),
)

@Composable
fun AvatarTheme(
    themeMode: AppThemeMode = AppThemeMode.System,
    content: @Composable () -> Unit,
) {
    val controller = remember(themeMode) {
        ThemeController(
            colorSchemeMode = themeMode.miuixMode,
            lightColors = LightColors,
            darkColors = DarkColors,
        )
    }
    MiuixTheme(controller = controller, content = content)
}
