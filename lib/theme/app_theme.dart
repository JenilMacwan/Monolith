import 'package:material_ui/material_ui.dart';

class AppTheme {
  static const ColorScheme _lightColorScheme = ColorScheme.light(
    primary: Color(0xFF111111),
    onPrimary: Colors.white,
    primaryContainer: Color(0xFFE5E5E5),
    onPrimaryContainer: Color(0xFF111111),
    secondary: Color(0xFF424242),
    onSecondary: Colors.white,
    secondaryContainer: Color(0xFFEEEEEE),
    onSecondaryContainer: Color(0xFF111111),
    surface: Colors.white,
    onSurface: Color(0xFF111111),
    onSurfaceVariant: Color(0xFF6B6B6B),
    surfaceContainerLowest: Colors.white,
    surfaceContainerLow: Color(0xFFF5F5F5),
    surfaceContainer: Color(0xFFEEEEEE),
    surfaceContainerHigh: Color(0xFFE5E5E5),
    surfaceContainerHighest: Color(0xFFE0E0E0),
    outline: Color(0xFFBDBDBD),
    outlineVariant: Color(0xFFE0E0E0),
    error: Color(0xFFD32F2F),
    onError: Colors.white,
  );

  static const ColorScheme _darkColorScheme = ColorScheme.dark(
    primary: Color(0xFFF5F5F5),
    onPrimary: Color(0xFF111111),
    primaryContainer: Color(0xFF2C2C2C),
    onPrimaryContainer: Colors.white,
    secondary: Color(0xFFBDBDBD),
    onSecondary: Color(0xFF111111),
    secondaryContainer: Color(0xFF2E2E2E),
    onSecondaryContainer: Colors.white,
    surface: Color(0xFF121212),
    onSurface: Color(0xFFF5F5F5),
    onSurfaceVariant: Color(0xFFA0A0A0),
    surfaceContainerLowest: Color(0xFF0A0A0A),
    surfaceContainerLow: Color(0xFF1C1C1C),
    surfaceContainer: Color(0xFF222222),
    surfaceContainerHigh: Color(0xFF2A2A2A),
    surfaceContainerHighest: Color(0xFF333333),
    outline: Color(0xFF4A4A4A),
    outlineVariant: Color(0xFF2E2E2E),
    error: Color(0xFFEF5350),
    onError: Color(0xFF111111),
  );

  static ThemeData get light => _buildTheme(_lightColorScheme);

  static ThemeData get dark => _buildTheme(_darkColorScheme);

  static ThemeData _buildTheme(ColorScheme colorScheme) {
    return ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: colorScheme.surface,
      appBarTheme: AppBarTheme(
        backgroundColor: colorScheme.surface,
        foregroundColor: colorScheme.onSurface,
        surfaceTintColor: Colors.transparent,
        titleTextStyle: TextStyle(
          color: colorScheme.onSurface,
          fontSize: 25,
          fontWeight: FontWeight.bold,
        ),
      ),
      dividerTheme: DividerThemeData(
        color: colorScheme.outlineVariant,
      ),
      cardTheme: CardThemeData(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
        ),
      ),
    );
  }
}
