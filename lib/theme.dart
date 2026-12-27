import 'package:material_ui/material_ui.dart';

const _terracotta = Color(0xFFA8482C);

/// Warm and homey: terracotta on cream, or on dark brown at night.
ThemeData homeTheme(Brightness brightness) {
  final light = brightness == Brightness.light;
  final colors =
      ColorScheme.fromSeed(
        seedColor: _terracotta,
        brightness: brightness,
      ).copyWith(
        primary: light ? _terracotta : const Color(0xFFFFB59D),
        onPrimary: light ? Colors.white : const Color(0xFF561F0C),
        primaryContainer: light
            ? const Color(0xFFFBDFC4)
            : const Color(0xFF6B3A22),
        onPrimaryContainer: light
            ? const Color(0xFF3A0B00)
            : const Color(0xFFFFDBCF),
        // Selected chips and tonal buttons. The generated colour is pink.
        secondaryContainer: light
            ? const Color(0xFFFBDFC4)
            : const Color(0xFF6B3A22),
        onSecondaryContainer: light
            ? const Color(0xFF3A0B00)
            : const Color(0xFFFFDBCF),
        surface: light ? const Color(0xFFFFF8F1) : const Color(0xFF1E1612),
        surfaceContainerLowest: light ? Colors.white : const Color(0xFF17100D),
        surfaceContainerLow: light ? Colors.white : const Color(0xFF2A201B),
        surfaceContainer: light
            ? const Color(0xFFFBEBDD)
            : const Color(0xFF30251F),
        surfaceContainerHigh: light
            ? const Color(0xFFF7E4D3)
            : const Color(0xFF3A2E27),
        surfaceContainerHighest: light
            ? const Color(0xFFF2DCC8)
            : const Color(0xFF453831),
        onSurface: light ? const Color(0xFF2B1D16) : const Color(0xFFF3E4DA),
        onSurfaceVariant: light
            ? const Color(0xFF5E4A3F)
            : const Color(0xFFD9C3B6),
      );
  final round = RoundedRectangleBorder(borderRadius: BorderRadius.circular(20));
  return ThemeData(
    colorScheme: colors,
    fontFamily: 'NotoSans',
    scaffoldBackgroundColor: colors.surface,
    cardTheme: CardThemeData(
      color: colors.surfaceContainerLow,
      surfaceTintColor: Colors.transparent,
      elevation: 1,
      margin: const EdgeInsets.symmetric(vertical: 6),
      shape: round,
    ),
    inputDecorationTheme: InputDecorationThemeData(
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
    ),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: colors.surfaceContainer,
      indicatorColor: colors.primaryContainer,
    ),
  );
}
