import 'package:google_fonts/google_fonts.dart';
import 'package:material_ui/material_ui.dart';

class AppTheme {
  AppTheme._();

  // Fallback seed color when OS dynamic color (Material You) is unavailable or disabled.
  static const Color fallbackSeed = Color(0xFF1B6B52);

  static ThemeData buildTheme({
    required Brightness brightness,
    ColorScheme? dynamicScheme,
    bool useAmoled = false,
  }) {
    final baseScheme = dynamicScheme ??
        ColorScheme.fromSeed(
          seedColor: fallbackSeed,
          brightness: brightness,
        );

    final isAmoledDark = brightness == Brightness.dark && useAmoled;

    // Pure OLED black surfaces while keeping Material You dynamic accents vivid.
    final colorScheme = isAmoledDark
        ? baseScheme.copyWith(
            surface: const Color(0xFF000000),
            surfaceContainerLowest: const Color(0xFF000000),
            surfaceContainerLow: const Color(0xFF0A0C0B),
            surfaceContainer: const Color(0xFF101312),
            surfaceContainerHigh: const Color(0xFF171B19),
            surfaceContainerHighest: const Color(0xFF202523),
            outlineVariant: baseScheme.outlineVariant.withValues(alpha: 0.45),
          )
        : baseScheme;

    final baseText = brightness == Brightness.dark
        ? Typography.material2021().white
        : Typography.material2021().black;

    final cairoTextTheme = GoogleFonts.cairoTextTheme(baseText).apply(
      bodyColor: colorScheme.onSurface,
      displayColor: colorScheme.onSurface,
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      brightness: brightness,
      textTheme: cairoTextTheme,
      scaffoldBackgroundColor:
          isAmoledDark ? const Color(0xFF000000) : colorScheme.surface,
      appBarTheme: AppBarTheme(
        backgroundColor:
            isAmoledDark ? const Color(0xFF000000) : colorScheme.surface,
        surfaceTintColor: Colors.transparent,
        foregroundColor: colorScheme.onSurface,
        elevation: 0,
        scrolledUnderElevation: isAmoledDark ? 0 : 1,
        centerTitle: false,
        titleTextStyle: cairoTextTheme.titleLarge?.copyWith(
          fontWeight: FontWeight.w700,
          color: colorScheme.onSurface,
        ),
      ),
      cardTheme: CardThemeData(
        elevation: 0,
        color: colorScheme.surfaceContainerLow,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(28),
          side: isAmoledDark
              ? BorderSide(
                  color: colorScheme.outlineVariant.withValues(alpha: 0.35),
                  width: 0.8,
                )
              : BorderSide.none,
        ),
        margin: EdgeInsets.zero,
      ),
      chipTheme: ChipThemeData(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
        ),
        side: BorderSide(color: colorScheme.outlineVariant),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(22),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
          textStyle: cairoTextTheme.labelLarge?.copyWith(
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: colorScheme.surfaceContainerHigh,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(28),
          borderSide: isAmoledDark
              ? BorderSide(
                  color: colorScheme.outlineVariant.withValues(alpha: 0.35),
                )
              : BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(28),
          borderSide: isAmoledDark
              ? BorderSide(
                  color: colorScheme.outlineVariant.withValues(alpha: 0.35),
                )
              : BorderSide.none,
        ),
        contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: isAmoledDark
            ? colorScheme.surfaceContainerHighest
            : colorScheme.inverseSurface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
      ),
    );
  }

  /// Uthmani/Quranic typography helper using Amiri with graceful fallback.
  static TextStyle quranTextStyle(
    BuildContext context, {
    double fontSize = 26,
    Color? color,
    double height = 2.05,
    FontWeight fontWeight = FontWeight.w400,
    Color? backgroundColor,
  }) {
    final scheme = Theme.of(context).colorScheme;
    return GoogleFonts.amiri(
      fontSize: fontSize,
      height: height,
      fontWeight: fontWeight,
      color: color ?? scheme.onSurface,
      backgroundColor: backgroundColor,
    );
  }
}
