import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../models/task_category.dart';
import '../models/task_priority.dart';

/// Paleta de marca Meta (referencia para extensiones semánticas).
class TrakioPalette {
  static const darkText = Color(0xFF0D1F2D); // WCAG High Contrast
  static const lightSeed = Color(0xFF2292A4);
  static const lightSecondary = Color(0xFF379392);
  static const lightAccent = Color(0xFF8DBF09);
  static const lightBackground = Color(0xFFF5EFED);

  static const darkPrimary = Color(0xFF44B4C1);
  static const darkSecondary = Color(0xFF339985);
  static const darkTertiary = Color(0xFF4C2D86);
  static const darkBackground = Color(0xFF000000);
  static const darkSurface = Color(0xFF1A1C1E);
}

class AppColors {
  static const notificationBell = Color(0xFFFFC107);
  static const checkboxPending = Color(0xFFE85D5D);

  static Color priorityColor(TaskPriority priority) {
    switch (priority) {
      case TaskPriority.alta:
        return const Color(0xFFFF6B6B);
      case TaskPriority.media:
        return const Color(0xFFE8C547);
      case TaskPriority.baja:
        return const Color(0xFF5CB87A);
    }
  }

  static Color priorityBackground(TaskPriority priority, ColorScheme scheme) {
    switch (priority) {
      case TaskPriority.alta:
        return priorityColor(priority).withValues(alpha: 0.22);
      case TaskPriority.media:
        return priorityColor(priority).withValues(alpha: 0.18);
      case TaskPriority.baja:
        return priorityColor(priority).withValues(alpha: 0.16);
    }
  }

  static Color categoryColor(TaskCategory category, ColorScheme scheme) {
    switch (category) {
      case TaskCategory.trabajo:
        return scheme.primary;
      case TaskCategory.personal:
        return scheme.tertiary;
      case TaskCategory.estudio:
        return scheme.secondary;
      case TaskCategory.urgente:
        return scheme.error;
    }
  }
}

class AppTheme {
  static TextTheme _textTheme(Brightness brightness) {
    final base = GoogleFonts.quicksandTextTheme(
      ThemeData(brightness: brightness).textTheme,
    );
    return base;
  }

  static ThemeData light() {
    final colorScheme = ColorScheme.fromSeed(
      seedColor: TrakioPalette.lightSeed,
      brightness: Brightness.light,
      primary: TrakioPalette.lightSeed,
      secondary: TrakioPalette.lightSecondary,
      tertiary: TrakioPalette.lightAccent,
      surface: TrakioPalette.lightBackground,
      onSurface: TrakioPalette.darkText,
      onSurfaceVariant: const Color(0xFF45474E),
    ).copyWith(
      onPrimary: TrakioPalette.lightBackground,
      onSecondary: TrakioPalette.darkText,
    );

    return _buildTheme(colorScheme, TrakioPalette.lightBackground);
  }

  static ThemeData dark() {
    final colorScheme = ColorScheme.fromSeed(
      seedColor: TrakioPalette.darkPrimary,
      brightness: Brightness.dark,
      primary: TrakioPalette.darkPrimary,
      secondary: TrakioPalette.darkSecondary,
      tertiary: TrakioPalette.darkTertiary,
      surface: TrakioPalette.darkSurface,
      onSurface: const Color(0xFFE2E2E6),
    ).copyWith(
      surfaceContainerHighest: TrakioPalette.darkSurface,
      onPrimary: TrakioPalette.darkBackground,
    );

    return _buildTheme(colorScheme, TrakioPalette.darkBackground);
  }

  static ThemeData _buildTheme(ColorScheme colorScheme, Color scaffoldColor) {
    final textTheme = _textTheme(colorScheme.brightness);

    return ThemeData(
      useMaterial3: true,
      brightness: colorScheme.brightness,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: scaffoldColor,
      textTheme: textTheme.copyWith(
        headlineLarge: textTheme.headlineLarge?.copyWith(
          color: colorScheme.primary,
          fontWeight: FontWeight.w800,
          fontSize: 28,
          letterSpacing: -0.8,
        ),
        titleLarge: textTheme.titleLarge?.copyWith(
          color: colorScheme.onSurface,
          fontWeight: FontWeight.w600,
          fontSize: 17,
        ),
        titleMedium: textTheme.titleMedium?.copyWith(
          color: colorScheme.onSurface,
          fontWeight: FontWeight.w500,
          fontSize: 15,
        ),
        bodyLarge: textTheme.bodyLarge?.copyWith(
          color: colorScheme.onSurface,
          fontSize: 15,
        ),
        bodyMedium: textTheme.bodyMedium?.copyWith(
          color: colorScheme.onSurface.withValues(alpha: 0.72),
          fontSize: 13,
        ),
        labelSmall: textTheme.labelSmall?.copyWith(
          color: colorScheme.onSurface.withValues(alpha: 0.55),
          fontSize: 11,
          fontWeight: FontWeight.w600,
          letterSpacing: 0.6,
        ),
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        titleTextStyle: textTheme.titleLarge?.copyWith(
          color: colorScheme.onSurface,
          fontWeight: FontWeight.w600,
          fontSize: 17,
        ),
        iconTheme: IconThemeData(color: colorScheme.onSurface, size: 22),
      ),
      cardTheme: CardThemeData(
        color: colorScheme.surfaceContainerHighest,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(
            color: colorScheme.outline.withValues(alpha: 0.35),
            width: 0.6,
          ),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: colorScheme.surfaceContainerHighest.withValues(alpha: 0.65),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: colorScheme.outline),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: colorScheme.outline.withValues(alpha: 0.6)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: colorScheme.primary, width: 2),
        ),
        labelStyle: TextStyle(
          color: colorScheme.onSurface.withValues(alpha: 0.72),
          fontSize: 13,
        ),
        hintStyle: TextStyle(
          color: colorScheme.onSurface.withValues(alpha: 0.45),
        ),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: colorScheme.surfaceContainerHighest,
        selectedColor: colorScheme.primary.withValues(alpha: 0.22),
        labelStyle: TextStyle(
          color: colorScheme.onSurface,
          fontWeight: FontWeight.w500,
          fontSize: 13,
        ),
        side: BorderSide(color: colorScheme.outline.withValues(alpha: 0.5)),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
      ),
      navigationBarTheme: NavigationBarThemeData(
        height: 72,
        elevation: 0,
        backgroundColor: colorScheme.surfaceContainerHighest,
        indicatorColor: colorScheme.primary.withValues(alpha: 0.22),
        indicatorShape: const StadiumBorder(),
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return GoogleFonts.quicksand(
            fontSize: 12,
            fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
            color: selected
                ? colorScheme.primary
                : colorScheme.onSurface.withValues(alpha: 0.65),
          );
        }),
        iconTheme: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return IconThemeData(
            color: selected
                ? colorScheme.primary
                : colorScheme.onSurface.withValues(alpha: 0.65),
            size: 24,
          );
        }),
      ),
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return colorScheme.onPrimary;
          }
          return colorScheme.onSurface.withValues(alpha: 0.55);
        }),
        trackColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return colorScheme.primary;
          }
          return colorScheme.outline.withValues(alpha: 0.5);
        }),
      ),
      dividerColor: colorScheme.outline.withValues(alpha: 0.35),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: colorScheme.primary,
          foregroundColor: colorScheme.onPrimary,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      ),
    );
  }
}
