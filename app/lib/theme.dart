import 'package:material_ui/material_ui.dart';

const brandGreen = Color(0xFF0F5A3F);
const liveGreen = Color(0xFF12B76A);
const starAmber = Color(0xFFF5A623);

ThemeData buildTheme() {
  final colors = ColorScheme.fromSeed(
    seedColor: brandGreen,
    primary: brandGreen,
    primaryContainer: const Color(0xFFD5F2E3),
    onPrimaryContainer: const Color(0xFF0A3F2C),
    surface: const Color(0xFFF5FBF8),
  );
  final base = ThemeData(colorScheme: colors);
  TextStyle? bold(TextStyle? s) => s?.copyWith(fontWeight: FontWeight.w700);
  return base.copyWith(
    textTheme: base.textTheme.copyWith(
      headlineMedium: bold(base.textTheme.headlineMedium),
      titleLarge: bold(base.textTheme.titleLarge),
      titleMedium: bold(base.textTheme.titleMedium),
    ),
    cardTheme: CardThemeData(
      color: Colors.white,
      elevation: 0,
      margin: EdgeInsets.zero,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: const BorderSide(color: Color(0xFFD5E5DC)),
      ),
    ),
    chipTheme: const ChipThemeData(shape: StadiumBorder()),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: Colors.white,
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(minimumSize: const Size(64, 48)),
    ),
    navigationBarTheme: const NavigationBarThemeData(
      backgroundColor: Colors.white,
    ),
  );
}
