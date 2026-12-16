import 'package:material_ui/material_ui.dart';

abstract final class Brand {
  static const deepBlue = Color(0xFF142C54);
  static const midnightBlue = Color(0xFF081630);
  static const gold = Color(0xFFD4AF37);
  static const antiqueGold = Color(0xFFA98736);
  static const ivory = Color(0xFFFFF8E8);
  static const cream = Color(0xFFEDE0C5);
}

enum AppThemeChoice {
  royal('రాయల్ భైరవ'),
  grantha('ప్రాచీన గ్రంథ'),
  midnight('అర్ధరాత్రి సాధన');

  const AppThemeChoice(this.label);
  final String label;
}

ThemeData buildTheme(AppThemeChoice choice) {
  final (background, card, heading, body, brightness) = switch (choice) {
    AppThemeChoice.royal => (
      Brand.midnightBlue,
      Brand.deepBlue,
      Brand.gold,
      Brand.ivory,
      Brightness.dark,
    ),
    AppThemeChoice.grantha => (
      Brand.cream,
      Brand.ivory,
      const Color(0xFF6B4E12),
      const Color(0xFF3A2414),
      Brightness.light,
    ),
    AppThemeChoice.midnight => (
      const Color(0xFF12101F),
      const Color(0xFF221F33),
      const Color(0xFFB99B55),
      const Color(0xFFE4DECF),
      Brightness.dark,
    ),
  };
  final scheme =
      ColorScheme.fromSeed(
        seedColor: Brand.gold,
        brightness: brightness,
      ).copyWith(
        primary: heading,
        onPrimary: background,
        surface: background,
        onSurface: body,
      );
  const fallback = ['NotoSerifTelugu', 'NotoSerifDevanagari'];
  final base = ThemeData(
    colorScheme: scheme,
    fontFamily: 'NotoSerifTelugu',
    fontFamilyFallback: fallback,
    scaffoldBackgroundColor: background,
  );
  TextStyle headingStyle(double size) => TextStyle(
    color: heading,
    fontSize: size,
    height: 1.5,
    fontWeight: FontWeight.w600,
    fontFamily: 'Cinzel',
    fontFamilyFallback: fallback,
  );
  return base.copyWith(
    textTheme: base.textTheme
        .apply(bodyColor: body, displayColor: body)
        .copyWith(
          headlineSmall: headingStyle(22),
          titleLarge: headingStyle(19),
          titleMedium: headingStyle(16),
        ),
    appBarTheme: AppBarTheme(
      backgroundColor: background,
      foregroundColor: heading,
      centerTitle: true,
      titleTextStyle: headingStyle(18),
    ),
    cardTheme: CardThemeData(
      color: card,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: const BorderSide(color: Brand.antiqueGold, width: 0.8),
      ),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: Brand.gold,
        foregroundColor: Brand.midnightBlue,
      ),
    ),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: card,
      indicatorColor: heading.withValues(alpha: 0.25),
    ),
  );
}
