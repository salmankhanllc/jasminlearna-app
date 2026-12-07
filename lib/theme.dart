import 'package:flutter/material.dart';

/// JasminLearna brand palette — deep navy, ivory, restrained gold.
class JLColors {
  static const navy = Color(0xFF102B46);
  static const navyDark = Color(0xFF0B1F33);
  static const gold = Color(0xFFC9A227);
  static const goldLight = Color(0xFFE9CE8C);
  static const ivory = Color(0xFFFAF8F3);
  static const paper = Color(0xFFFFFFFF);
  static const ink = Color(0xFF1D2A38);
  static const muted = Color(0xFF5A6B7E);
  static const line = Color(0xFFE5DFD2);
}

ThemeData buildJLTheme() {
  final scheme = ColorScheme.fromSeed(
    seedColor: JLColors.navy,
    primary: JLColors.navy,
    secondary: JLColors.gold,
    surface: JLColors.ivory,
  );
  return ThemeData(
    useMaterial3: true,
    colorScheme: scheme,
    scaffoldBackgroundColor: JLColors.ivory,
    appBarTheme: const AppBarTheme(
      backgroundColor: JLColors.navy,
      foregroundColor: Colors.white,
      elevation: 0,
      centerTitle: false,
    ),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: JLColors.navy,
      indicatorColor: Colors.white.withValues(alpha: 0.14),
      labelTextStyle: WidgetStateProperty.resolveWith((states) {
        final selected = states.contains(WidgetState.selected);
        return TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w600,
          color: selected ? JLColors.goldLight : const Color(0xFFC7D3E3),
        );
      }),
      iconTheme: WidgetStateProperty.resolveWith((states) {
        final selected = states.contains(WidgetState.selected);
        return IconThemeData(
          color: selected ? JLColors.goldLight : const Color(0xFFC7D3E3),
        );
      }),
    ),
    cardTheme: CardThemeData(
      color: JLColors.paper,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: const BorderSide(color: JLColors.line),
      ),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: JLColors.navy,
        foregroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 13),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: JLColors.navy,
        side: const BorderSide(color: JLColors.navy),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 13),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: Colors.white,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: Color(0xFFCBD5E1)),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: Color(0xFFCBD5E1)),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: JLColors.navy, width: 1.6),
      ),
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
    ),
    textTheme: const TextTheme(
      headlineMedium: TextStyle(
        fontFamily: 'serif',
        fontWeight: FontWeight.w700,
        color: JLColors.navy,
        height: 1.15,
      ),
      titleLarge: TextStyle(
        fontFamily: 'serif',
        fontWeight: FontWeight.w700,
        color: JLColors.navy,
      ),
      titleMedium: TextStyle(fontWeight: FontWeight.w700, color: JLColors.navy),
      bodyMedium: TextStyle(color: JLColors.ink, height: 1.45),
      bodySmall: TextStyle(color: JLColors.muted, height: 1.4),
    ),
  );
}

/// Gold button used for the primary call to action.
class GoldButton extends StatelessWidget {
  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  const GoldButton(this.label, {super.key, this.onPressed, this.icon});

  @override
  Widget build(BuildContext context) {
    return FilledButton.icon(
      onPressed: onPressed,
      icon: Icon(icon ?? Icons.arrow_forward, size: 18),
      label: Text(label),
      style: FilledButton.styleFrom(
        backgroundColor: JLColors.gold,
        foregroundColor: JLColors.navyDark,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 13),
        textStyle: const TextStyle(fontWeight: FontWeight.w700),
      ),
    );
  }
}

/// Small gold eyebrow label used above headings.
class Eyebrow extends StatelessWidget {
  final String text;
  const Eyebrow(this.text, {super.key});

  @override
  Widget build(BuildContext context) {
    return Text(
      text.toUpperCase(),
      style: const TextStyle(
        color: JLColors.gold,
        fontWeight: FontWeight.w700,
        fontSize: 12,
        letterSpacing: 1.6,
      ),
    );
  }
}
