package com.example.sovrcore

import androidx.compose.foundation.isolation.IsolatedComposable
import androidx.compose.material3.darkColorScheme
import androidx.compose.material3.lightColorScheme
import androidx.compose.runtime.Composable
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.unit.dp

// Mimic iOS obsidian palette
val ThemeLight = darkColorScheme(
    colorScheme = lightColorScheme(
        primary = Color(0xFF10E0A0), // emerald
        onPrimary = Color(0xFFFFFFFF),
        secondary = Color(0xFFFFFFFF),
        onSecondary = Color(0xFFFFFFFF),
        surface = Color(0xFF0C0F13),
        onSurface = Color(0xFFFFFFFF),
        background = Color(0xFF06080A),
        onBackground = Color(0xFFFFFFFF),
        error = Color(0xFFFF5F5F),
        onError = Color(0xFFFFFFFF),
    )
)

val ThemeDark = darkColorScheme(
    colorScheme = darkColorScheme(
        primary = Color(0xFF10E0A0),
        onPrimary = Color(0xFFFFFFFF),
        secondary = Color(0xFFFFFFFF),
        onSecondary = Color(0xFFFFFFFF),
        surface = Color(0xFF0C0F13),
        onSurface = Color(0xFFFFFFFF),
        background = Color(0xFF06080A),
        onBackground = Color(0xFFFFFFFF),
        error = Color(0xFFFF5F5F),
        onError = Color(0xFFFFFFFF),
    )
)

@Composable
fun SovrApp() {
    // Apply dark theme as iOS uses dark
    setContent {
        MaterialTheme(theme = ThemeDark) {
            // Application composable
            SovrTheme()
        }
    }
}

@Composable
fun SovrTheme() {
    // Could embed custom typography etc, but keep minimal
}

// Extension to apply theme colors to components
private val ColorSchemeDefaults = lightColorScheme(
    primary = Color(0xFF10E0A0),
    secondary = Color(0xFFFFFFFF),
    surface = Color(0xFF0C0F13),
    onSurface = Color(0xFFFFFFFF),
    background = Color(0xFF06080A),
    onBackground = Color(0xFFFFFFFF),
    error = Color(0xFFFF5F5F),
)
