import 'package:flutter/material.dart';
import 'app_colors.dart';

// Espelho exato de Theme.kt — SolidarizeAppTheme
// Light/Dark equivalentes ao LightColorScheme e DarkColorScheme do Kotlin
abstract class AppTheme {
  static ThemeData get light => ThemeData(
        useMaterial3: true,
        fontFamily: 'Nunito',
        scaffoldBackgroundColor: lightBackground,
        colorScheme: const ColorScheme.light(
          primary: lightPrimary,
          onPrimary: lightOnPrimary,
          secondary: lightSecondary,
          onSecondary: lightOnSecondary,
          tertiary: lightTertiary,
          onTertiary: lightOnTertiary,
          // surface cobre os campos background e surface do Compose
          surface: lightSurface,
          onSurface: lightOnSurface,
          surfaceContainerHighest: lightBackground,
        ),
        typography: Typography.material2021(),
      );

  static ThemeData get dark => ThemeData(
        useMaterial3: true,
        fontFamily: 'Nunito',
        scaffoldBackgroundColor: darkBackground,
        colorScheme: const ColorScheme.dark(
          primary: darkPrimary,
          onPrimary: darkOnPrimary,
          secondary: darkSecondary,
          onSecondary: darkOnSecondary,
          tertiary: darkTertiary,
          onTertiary: darkOnTertiary,
          surface: darkSurface,
          onSurface: darkOnSurface,
          surfaceContainerHighest: darkBackground,
        ),
        typography: Typography.material2021(),
      );
}
