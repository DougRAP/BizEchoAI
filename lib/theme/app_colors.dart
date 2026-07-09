import 'package:flutter/material.dart';

/// BizEcho AI color palette.
///
/// Primary teal, soft sage accents, gentle navy text on warm cream
/// backgrounds. Calm-app-meets-Stripe: soft, approachable, never harsh.
class AppColors {
  AppColors._();

  // Brand
  static const Color primary = Color(0xFF00BFA5); // teal
  static const Color primaryDark = Color(0xFF009E88); // pressed / gradient end
  static const Color primaryLight = Color(0xFF5DF2D6); // gradient start / glow
  static const Color primarySoft = Color(0xFFE0F7F2); // tinted chips / fills

  // Sage accents
  static const Color sage = Color(0xFF8FB39B);
  static const Color sageSoft = Color(0xFFEAF2EA);

  // Backgrounds
  static const Color background = Color(0xFFFBF9F5); // warm cream
  static const Color surface = Color(0xFFFFFFFF); // cards
  static const Color surfaceAlt = Color(0xFFF4F1EB); // subtle inset areas

  // Text (soft navy family) — tuned to clear WCAG AA on cream/white.
  static const Color textPrimary = Color(0xFF2A3B4C);
  static const Color textSecondary = Color(0xFF54606E); // ~5.8:1 on cream
  static const Color textMuted = Color(0xFF5A6672); // ~5.5:1 on cream
  static const Color onPrimary = Color(0xFFFFFFFF);

  // Deep teal for teal-colored TEXT/links on light surfaces (brand #00BFA5
  // is too light for AA as text). Fills/buttons keep the bright brand teal.
  static const Color tealText = Color(0xFF00806E); // ~4.6:1 on cream/white

  // Lines & dividers
  static const Color border = Color(0xFFECE8E1);
  static const Color divider = Color(0xFFEFECE5);

  // Semantic
  static const Color star = Color(0xFFFFC24B); // rating amber
  static const Color success = Color(0xFF3FB98E);
  static const Color warning = Color(0xFFF2A24B);
  static const Color error = Color(0xFFE57373);

  // Platform brand tints (kept soft to fit the calm palette)
  static const Color instagram = Color(0xFFE1467C);
  static const Color facebook = Color(0xFF3B5998);
  static const Color google = Color(0xFF4285F4);

  // Gradients
  static const LinearGradient tealGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF23D5B8), primary],
  );

  static const LinearGradient heroGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF2FDCC0), Color(0xFF00A98F)],
  );

  // Soft shadow used across cards
  static List<BoxShadow> get softShadow => [
    BoxShadow(
      color: const Color(0xFF2A3B4C).withValues(alpha: 0.06),
      blurRadius: 24,
      offset: const Offset(0, 8),
    ),
  ];

  static List<BoxShadow> get subtleShadow => [
    BoxShadow(
      color: const Color(0xFF2A3B4C).withValues(alpha: 0.04),
      blurRadius: 14,
      offset: const Offset(0, 4),
    ),
  ];
}
