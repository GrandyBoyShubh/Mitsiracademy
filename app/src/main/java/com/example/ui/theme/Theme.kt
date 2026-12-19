package com.example.ui.theme

import androidx.compose.foundation.isSystemInDarkTheme
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.rounded.DarkMode
import androidx.compose.material.icons.rounded.LightMode
import androidx.compose.material3.Icon
import androidx.compose.material3.IconButton
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.Shapes
import androidx.compose.material3.darkColorScheme
import androidx.compose.material3.lightColorScheme
import androidx.compose.runtime.Composable
import androidx.compose.runtime.CompositionLocalProvider
import androidx.compose.runtime.staticCompositionLocalOf
import androidx.compose.ui.Modifier
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.platform.testTag
import androidx.compose.ui.unit.dp

data class ThemeController(
    val isDark: Boolean,
    val onToggle: () -> Unit,
    val onSetDark: (Boolean) -> Unit
)

val LocalThemeController = staticCompositionLocalOf {
    ThemeController(
        isDark = false,
        onToggle = {},
        onSetDark = {}
    )
}

data class SemanticColors(
    val success: Color,
    val successContainer: Color,
    val warning: Color,
    val warningContainer: Color,
    val danger: Color,
    val dangerContainer: Color,
    val info: Color,
    val infoContainer: Color,
    val cardBorder: Color,
    val goldAccent: Color,
    val goldContainer: Color
)

private val LightSemanticColors = SemanticColors(
    success = ScholarEmerald,
    successContainer = ScholarEmeraldContainer,
    warning = ScholarWarning,
    warningContainer = ScholarWarningContainer,
    danger = ScholarCrimson,
    dangerContainer = ScholarCrimsonContainer,
    info = ScholarIndigo,
    infoContainer = ScholarIndigoContainer,
    cardBorder = ScholarBorder,
    goldAccent = AcademicAmber,
    goldContainer = AcademicAmberSoft
)

private val DarkSemanticColors = SemanticColors(
    success = ScholarEmeraldDark,
    successContainer = ScholarEmeraldDarkContainer,
    warning = ScholarWarningDark,
    warningContainer = ScholarWarningDarkContainer,
    danger = ScholarCrimsonDark,
    dangerContainer = ScholarCrimsonDarkContainer,
    info = Color(0xFF6FC4D6),
    infoContainer = Color(0xFF10353E),
    cardBorder = MidnightBorder,
    goldAccent = AcademicAmberBright,
    goldContainer = Color(0xFF233610)
)

val LocalSemanticColors = staticCompositionLocalOf { LightSemanticColors }

private val AcademyLightColorScheme = lightColorScheme(
    primary = AcademyNavy,
    onPrimary = Color.White,
    primaryContainer = Color(0xFFD6E6E9),
    onPrimaryContainer = AcademyNavyDeep,
    secondary = AcademicAmber,
    onSecondary = Color.White,
    secondaryContainer = AcademicAmberSoft,
    onSecondaryContainer = AcademicAmberDark,
    tertiary = ScholarIndigo,
    onTertiary = Color.White,
    tertiaryContainer = ScholarIndigoContainer,
    onTertiaryContainer = AcademyNavyDeep,
    background = ScholarIvory,
    onBackground = InkPrimary,
    surface = ScholarSurfaceWhite,
    onSurface = InkPrimary,
    surfaceVariant = ScholarSurfaceMuted,
    onSurfaceVariant = InkSecondary,
    surfaceContainerLowest = ScholarSurfaceWhite,
    surfaceContainerLow = Color(0xFFF1F5EE),
    surfaceContainer = ScholarSurfaceMuted,
    surfaceContainerHigh = Color(0xFFE4ECDF),
    surfaceContainerHighest = Color(0xFFD5E0C9),
    outline = ScholarBorder,
    outlineVariant = Color(0xFFE4ECDF),
    error = ScholarCrimson,
    onError = Color.White,
    errorContainer = ScholarCrimsonContainer,
    onErrorContainer = Color(0xFF5D0E16)
)

private val AcademyDarkColorScheme = darkColorScheme(
    primary = AcademicAmberBright,
    onPrimary = Color(0xFF0A2227),
    primaryContainer = AcademyNavyElevated,
    onPrimaryContainer = Color(0xFFD6EBF0),
    secondary = Color(0xFF79BCC9),
    onSecondary = Color(0xFF062127),
    secondaryContainer = Color(0xFF133B44),
    onSecondaryContainer = Color(0xFFD1EEF3),
    tertiary = ScholarEmeraldDark,
    onTertiary = Color(0xFF06290F),
    background = MidnightCanvas,
    onBackground = MidnightInk,
    surface = MidnightCard,
    onSurface = MidnightInk,
    surfaceVariant = MidnightCardHigh,
    onSurfaceVariant = MidnightInkSecondary,
    surfaceContainerLowest = Color(0xFF040F12),
    surfaceContainerLow = Color(0xFF091E23),
    surfaceContainer = MidnightCard,
    surfaceContainerHigh = MidnightCardHigh,
    surfaceContainerHighest = Color(0xFF1B414B),
    outline = MidnightBorder,
    outlineVariant = Color(0xFF15363E),
    error = ScholarCrimsonDark,
    onError = Color(0xFF3E080F),
    errorContainer = ScholarCrimsonDarkContainer,
    onErrorContainer = Color(0xFFFFDADE)
)

val AcademyShapes = Shapes(
    small = RoundedCornerShape(10.dp),
    medium = RoundedCornerShape(16.dp),
    large = RoundedCornerShape(22.dp),
    extraLarge = RoundedCornerShape(28.dp)
)

@Composable
fun AnadkatAcademyTheme(
    darkTheme: Boolean = isSystemInDarkTheme(),
    onSetDark: (Boolean) -> Unit = {},
    content: @Composable () -> Unit
) {
    val colorScheme = if (darkTheme) AcademyDarkColorScheme else AcademyLightColorScheme
    val semanticColors = if (darkTheme) DarkSemanticColors else LightSemanticColors
    val controller = ThemeController(
        isDark = darkTheme,
        onToggle = { onSetDark(!darkTheme) },
        onSetDark = onSetDark
    )

    CompositionLocalProvider(
        LocalSemanticColors provides semanticColors,
        LocalThemeController provides controller
    ) {
        MaterialTheme(
            colorScheme = colorScheme,
            typography = AcademyTypography,
            shapes = AcademyShapes,
            content = content
        )
    }
}

@Composable
fun ThemeModeIconButton(
    modifier: Modifier = Modifier,
    tint: Color = MaterialTheme.colorScheme.onSurface
) {
    val controller = LocalThemeController.current
    IconButton(
        onClick = controller.onToggle,
        modifier = modifier.testTag("theme_mode_toggle")
    ) {
        Icon(
            imageVector = if (controller.isDark) Icons.Rounded.LightMode else Icons.Rounded.DarkMode,
            contentDescription = if (controller.isDark) "Switch to light mode" else "Switch to dark mode",
            tint = tint
        )
    }
}

object AcademyTheme {
    val semantic: SemanticColors
        @Composable get() = LocalSemanticColors.current
}
