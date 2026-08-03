import 'package:flutter/material.dart';

class AppTheme {
  static const primary = Color(0xFF66FF00);
  static const secondary = Color(0xFF00E5FF);
  static const accent = Color(0xFFFF2BD6);
  static const background = Color(0xFF060914);
  static const surface = Color(0xFF0E1424);
  static const surfaceHigh = Color(0xFF151E33);

  static ThemeData get light {
    const scheme = ColorScheme.dark(
      primary: primary,
      onPrimary: Color(0xFF071006),
      primaryContainer: Color(0xFF183B12),
      onPrimaryContainer: Color(0xFFC9FFB0),
      secondary: secondary,
      onSecondary: Color(0xFF001014),
      secondaryContainer: Color(0xFF073B45),
      onSecondaryContainer: Color(0xFFB7F7FF),
      tertiary: accent,
      onTertiary: Color(0xFF180014),
      error: Color(0xFFFF5577),
      onError: Color(0xFF1D0006),
      surface: surface,
      onSurface: Color(0xFFF1F5FF),
      onSurfaceVariant: Color(0xFFAAB5CC),
      outline: Color(0xFF34425F),
      outlineVariant: Color(0xFF202B42),
      shadow: Colors.black,
    );

    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      colorScheme: scheme,
      scaffoldBackgroundColor: background,
      fontFamily: 'Roboto',
      textTheme: const TextTheme(
        displayMedium: TextStyle(letterSpacing: -1.4),
        headlineSmall: TextStyle(letterSpacing: -.35),
        titleLarge: TextStyle(letterSpacing: -.2),
        bodyLarge: TextStyle(height: 1.45),
        bodyMedium: TextStyle(height: 1.4),
        labelLarge: TextStyle(fontWeight: FontWeight.w800, letterSpacing: .25),
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: background,
        foregroundColor: Color(0xFFF1F5FF),
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        centerTitle: false,
        titleTextStyle: TextStyle(
          color: Color(0xFFF1F5FF),
          fontSize: 19,
          fontWeight: FontWeight.w800,
          letterSpacing: .2,
        ),
      ),
      cardTheme: CardThemeData(
        color: surface,
        elevation: 0,
        margin: const EdgeInsets.symmetric(vertical: 6),
        shadowColor: secondary.withValues(alpha: .08),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
          side: const BorderSide(color: Color(0xFF202E49)),
        ),
      ),
      dividerColor: const Color(0xFF202B42),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: surfaceHigh,
        hintStyle: const TextStyle(color: Color(0xFF7E8AA5)),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 16,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: Color(0xFF2A3855)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: secondary, width: 1.5),
        ),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size(0, 54),
          backgroundColor: primary,
          foregroundColor: const Color(0xFF071006),
          disabledBackgroundColor: const Color(0xFF202A3D),
          disabledForegroundColor: const Color(0xFF68748C),
          textStyle: const TextStyle(
            fontWeight: FontWeight.w900,
            letterSpacing: .35,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size(0, 52),
          foregroundColor: const Color(0xFFDDE6F8),
          side: const BorderSide(color: Color(0xFF34425F)),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        height: 70,
        backgroundColor: const Color(0xFF090E1A),
        indicatorColor: primary.withValues(alpha: .16),
        surfaceTintColor: Colors.transparent,
        labelTextStyle: WidgetStateProperty.resolveWith(
          (states) => TextStyle(
            color: states.contains(WidgetState.selected)
                ? primary
                : const Color(0xFF7E8AA5),
            fontSize: 11,
            fontWeight: states.contains(WidgetState.selected)
                ? FontWeight.w800
                : FontWeight.w600,
          ),
        ),
        iconTheme: WidgetStateProperty.resolveWith(
          (states) => IconThemeData(
            color: states.contains(WidgetState.selected)
                ? primary
                : const Color(0xFF7E8AA5),
          ),
        ),
      ),
      progressIndicatorTheme: const ProgressIndicatorThemeData(
        color: secondary,
        linearTrackColor: Color(0xFF1C263B),
      ),
      snackBarTheme: const SnackBarThemeData(
        backgroundColor: surfaceHigh,
        contentTextStyle: TextStyle(color: Color(0xFFF1F5FF)),
      ),
    );
  }
}
