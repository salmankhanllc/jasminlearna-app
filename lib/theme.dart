import 'package:flutter/material.dart';

import 'widgets/anim.dart';

/// JasminLearna premium palette — deep navy, warm ivory, rich gold.
/// Executed like a modern flagship dashboard: gradients, soft shadows,
/// generous radii and confident spacing.
class JLColors {
  static const navy = Color(0xFF102B46);
  static const navyDeep = Color(0xFF081A2C);
  static const navyDark = Color(0xFF0B1F33);
  static const navySoft = Color(0xFF1B3A5C);
  static const gold = Color(0xFFC9A227);
  static const goldBright = Color(0xFFE3B93E);
  static const goldLight = Color(0xFFE9CE8C);
  static const ivory = Color(0xFFF7F4EC);
  static const paper = Color(0xFFFFFFFF);
  static const ink = Color(0xFF1D2A38);
  static const muted = Color(0xFF5A6B7E);
  static const line = Color(0xFFE9E2D2);
}

/// Signature gradients.
class JLGradients {
  /// Hero / header: deep navy with a slow light sweep.
  static const navyHero = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF16334F), Color(0xFF0B1F33), Color(0xFF081A2C)],
    stops: [0.0, 0.55, 1.0],
  );

  /// Primary gold action.
  static const goldButton = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFFF0D488), Color(0xFFD9AE3A), Color(0xFFB98F1F)],
    stops: [0.0, 0.55, 1.0],
  );

  /// Photo overlay: transparent at top, navy at the bottom for text.
  static const photoShade = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [Color(0x00081A2C), Color(0xB3081A2C), Color(0xF2081A2C)],
    stops: [0.35, 0.75, 1.0],
  );
}

/// Soft, layered shadow used by premium cards.
const List<BoxShadow> kCardShadow = [
  BoxShadow(color: Color(0x140B1F33), blurRadius: 18, offset: Offset(0, 8)),
  BoxShadow(color: Color(0x0A0B1F33), blurRadius: 4, offset: Offset(0, 2)),
];

/// Standard premium card decoration.
BoxDecoration premiumCard({Color color = JLColors.paper, double radius = 20}) {
  return BoxDecoration(
    color: color,
    borderRadius: BorderRadius.circular(radius),
    border: Border.all(color: JLColors.line),
    boxShadow: kCardShadow,
  );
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
    pageTransitionsTheme: const PageTransitionsTheme(
      builders: {
        TargetPlatform.android: FadeUpwardsPageTransitionsBuilder(),
      },
    ),
    appBarTheme: const AppBarTheme(
      backgroundColor: Colors.transparent,
      foregroundColor: Colors.white,
      elevation: 0,
      centerTitle: false,
    ),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: Colors.white,
      elevation: 0,
      height: 66,
      indicatorColor: JLColors.navy,
      labelTextStyle: WidgetStateProperty.resolveWith((states) {
        final selected = states.contains(WidgetState.selected);
        return TextStyle(
          fontSize: 11.5,
          fontWeight: FontWeight.w700,
          color: selected ? JLColors.navy : JLColors.muted,
        );
      }),
      iconTheme: WidgetStateProperty.resolveWith((states) {
        final selected = states.contains(WidgetState.selected);
        return IconThemeData(
          color: selected ? JLColors.goldLight : JLColors.muted,
          size: 23,
        );
      }),
    ),
    cardTheme: CardThemeData(
      color: JLColors.paper,
      elevation: 3,
      shadowColor: const Color(0x220B1F33),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: const BorderSide(color: JLColors.line),
      ),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: JLColors.navy,
        foregroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
        textStyle: const TextStyle(fontWeight: FontWeight.w700),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: JLColors.navy,
        side: const BorderSide(color: JLColors.navy),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
        textStyle: const TextStyle(fontWeight: FontWeight.w700),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: Colors.white,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: Color(0xFFCBD5E1)),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: Color(0xFFCBD5E1)),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: JLColors.gold, width: 1.8),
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
        fontSize: 22,
      ),
      titleMedium: TextStyle(fontWeight: FontWeight.w700, color: JLColors.navy),
      bodyMedium: TextStyle(color: JLColors.ink, height: 1.45),
      bodySmall: TextStyle(color: JLColors.muted, height: 1.4),
    ),
  );
}

/// The primary call to action — a gold gradient pill with a press effect.
class GoldButton extends StatelessWidget {
  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  const GoldButton(this.label, {super.key, this.onPressed, this.icon});

  @override
  Widget build(BuildContext context) {
    return Pressable(
      onTap: onPressed,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 14),
        decoration: BoxDecoration(
          gradient: JLGradients.goldButton,
          borderRadius: BorderRadius.circular(14),
          boxShadow: const [
            BoxShadow(
              color: Color(0x4DC9A227),
              blurRadius: 14,
              offset: Offset(0, 6),
            ),
          ],
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon ?? Icons.arrow_forward, size: 18, color: JLColors.navyDark),
            const SizedBox(width: 8),
            Text(
              label,
              style: const TextStyle(
                fontWeight: FontWeight.w800,
                color: JLColors.navyDark,
                fontSize: 15,
              ),
            ),
          ],
        ),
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
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(width: 22, height: 2, color: JLColors.gold),
        const SizedBox(width: 8),
        Text(
          text.toUpperCase(),
          style: const TextStyle(
            color: JLColors.gold,
            fontWeight: FontWeight.w800,
            fontSize: 11.5,
            letterSpacing: 1.8,
          ),
        ),
      ],
    );
  }
}
