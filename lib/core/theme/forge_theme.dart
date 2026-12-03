import 'package:flutter/material.dart';

class ForgePalette {
  static const bg = Color(0xFF120E0B);
  static const surface = Color(0xFF1C1613);
  static const surfaceHigh = Color(0xFF26201B);
  static const overlay = Color(0xFF31281F);
  static const ember = Color(0xFFFFA23E);
  static const emberDeep = Color(0xFFE07B1F);
  static const copper = Color(0xFFC8763A);
  static const molten = Color(0xFFFF6B35);
  static const success = Color(0xFF8FD87D);
  static const warning = Color(0xFFFFC857);
  static const danger = Color(0xFFFF5D5D);
  static const info = Color(0xFF6FB7FF);
  static const textHigh = Color(0xFFF5EDE4);
  static const textMid = Color(0xFFC9BBAE);
  static const textLow = Color(0xFF8A7D70);
  static const outline = Color(0xFF5A4C3F);
  static const outlineVariant = Color(0xFF3A3128);
  static const primaryContainer = Color(0xFF4A2E14);
  static const onPrimaryContainer = Color(0xFFFFDDB0);
}

class ForgeTheme {
  static ThemeData dark() {
    const scheme = ColorScheme.dark(
      primary: ForgePalette.ember,
      onPrimary: Color(0xFF2A1608),
      primaryContainer: ForgePalette.primaryContainer,
      onPrimaryContainer: ForgePalette.onPrimaryContainer,
      secondary: ForgePalette.copper,
      onSecondary: Color(0xFF2A1608),
      surface: ForgePalette.surface,
      onSurface: ForgePalette.textHigh,
      surfaceContainerHighest: ForgePalette.surfaceHigh,
      error: ForgePalette.danger,
      onError: Color(0xFF2A0808),
      outline: ForgePalette.outline,
      outlineVariant: ForgePalette.outlineVariant,
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: ForgePalette.bg,
      canvasColor: ForgePalette.bg,
      appBarTheme: const AppBarTheme(
        backgroundColor: ForgePalette.bg,
        foregroundColor: ForgePalette.textHigh,
        elevation: 0,
        centerTitle: false,
        titleTextStyle: TextStyle(
          color: ForgePalette.textHigh,
          fontSize: 24,
          fontWeight: FontWeight.w700,
          letterSpacing: 0.5,
        ),
      ),
      cardTheme: CardThemeData(
        color: ForgePalette.surface,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: const BorderSide(color: ForgePalette.outlineVariant),
        ),
        margin: const EdgeInsets.only(bottom: 8),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: ForgePalette.surfaceHigh,
        selectedColor: ForgePalette.primaryContainer,
        disabledColor: ForgePalette.surface,
        labelStyle: const TextStyle(color: ForgePalette.textMid, fontSize: 13),
        secondaryLabelStyle: const TextStyle(color: ForgePalette.textHigh),
        side: const BorderSide(color: ForgePalette.outlineVariant),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        showCheckmark: true,
        checkmarkColor: ForgePalette.ember,
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: ForgePalette.ember,
          foregroundColor: const Color(0xFF2A1608),
          disabledBackgroundColor: ForgePalette.surfaceHigh,
          disabledForegroundColor: ForgePalette.textLow,
          padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 20),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          textStyle: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: ForgePalette.ember,
          foregroundColor: const Color(0xFF2A1608),
          disabledBackgroundColor: ForgePalette.surfaceHigh,
          disabledForegroundColor: ForgePalette.textLow,
          elevation: 0,
          padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 20),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          textStyle: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(foregroundColor: ForgePalette.ember),
      ),
      iconTheme: const IconThemeData(color: ForgePalette.textMid),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: ForgePalette.surface,
        indicatorColor: ForgePalette.primaryContainer,
        labelTextStyle: const WidgetStatePropertyAll(
          TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
        ),
        iconTheme: WidgetStateProperty.resolveWith(
          (states) => IconThemeData(
            color: states.contains(WidgetState.selected)
                ? ForgePalette.ember
                : ForgePalette.textLow,
          ),
        ),
      ),
      progressIndicatorTheme: const ProgressIndicatorThemeData(
        color: ForgePalette.ember,
        linearTrackColor: ForgePalette.surfaceHigh,
      ),
      sliderTheme: SliderThemeData(
        activeTrackColor: ForgePalette.ember,
        inactiveTrackColor: ForgePalette.surfaceHigh,
        thumbColor: ForgePalette.ember,
        overlayColor: ForgePalette.ember.withValues(alpha: 0.15),
        valueIndicatorColor: ForgePalette.emberDeep,
        valueIndicatorTextStyle: const TextStyle(color: Color(0xFF2A1608)),
      ),
      scrollbarTheme: ScrollbarThemeData(
        thumbColor: WidgetStatePropertyAll(ForgePalette.ember.withValues(alpha: 0.55)),
        trackColor: const WidgetStatePropertyAll(ForgePalette.surfaceHigh),
        thickness: const WidgetStatePropertyAll(6),
        radius: const Radius.circular(3),
        thumbVisibility: const WidgetStatePropertyAll(true),
      ),
      listTileTheme: const ListTileThemeData(
        iconColor: ForgePalette.textMid,
        textColor: ForgePalette.textHigh,
        subtitleTextStyle: TextStyle(color: ForgePalette.textMid, fontSize: 13),
      ),
      dividerTheme: const DividerThemeData(color: ForgePalette.outlineVariant),
      textTheme: const TextTheme(
        bodyMedium: TextStyle(color: ForgePalette.textHigh),
        bodySmall: TextStyle(color: ForgePalette.textMid),
        titleMedium:
            TextStyle(color: ForgePalette.textHigh, fontWeight: FontWeight.w700),
        titleSmall:
            TextStyle(color: ForgePalette.ember, fontWeight: FontWeight.w700),
        labelMedium: TextStyle(color: ForgePalette.textHigh),
        labelSmall: TextStyle(color: ForgePalette.textMid),
      ),
      snackBarTheme: const SnackBarThemeData(
        backgroundColor: ForgePalette.overlay,
        contentTextStyle: TextStyle(color: ForgePalette.textHigh),
      ),
    );
  }
}