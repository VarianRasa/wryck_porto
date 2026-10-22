import 'package:flutter/material.dart';

class MoruStatusTokens {
  const MoruStatusTokens({
    required this.text,
    required this.surface,
    required this.border,
  });

  final Color text;
  final Color surface;
  final Color border;
}

class MoruColorTokens {
  const MoruColorTokens({
    required this.canvas,
    required this.surface,
    required this.subtle,
    required this.textPrimary,
    required this.textSecondary,
    required this.border,
    required this.controlBorder,
    required this.brand,
    required this.onBrand,
    required this.brandSoft,
    required this.brandHover,
    required this.brandPressed,
    required this.success,
    required this.warning,
    required this.danger,
    required this.info,
    required this.shadowLight,
    required this.shadowShade,
    required this.insetLight,
    required this.insetShade,
    required this.rim,
  });

  final Color canvas;
  final Color surface;
  final Color subtle;
  final Color textPrimary;
  final Color textSecondary;
  final Color border;
  final Color controlBorder;
  final Color brand;
  final Color onBrand;
  final Color brandSoft;
  final Color brandHover;
  final Color brandPressed;
  final MoruStatusTokens success;
  final MoruStatusTokens warning;
  final MoruStatusTokens danger;
  final MoruStatusTokens info;
  final Color shadowLight;
  final Color shadowShade;
  final Color insetLight;
  final Color insetShade;
  final Color rim;
}

abstract final class MoruTokens {
  static MoruColorTokens colorsFor(Brightness brightness) =>
      brightness == Brightness.dark ? _darkColors : _lightColors;

  static const _lightColors = MoruColorTokens(
    canvas: Color(0xFFEDECEF),
    surface: Color(0xFFF3F2F4),
    subtle: Color(0xFFE5E3E8),
    textPrimary: Color(0xFF20232A),
    textSecondary: Color(0xFF5D6470),
    border: Color(0xFFD3D8E0),
    controlBorder: Color(0xFF7E8693),
    brand: Color(0xFFA82F60),
    onBrand: Color(0xFFFFFFFF),
    brandSoft: Color(0xFFFCE8F0),
    brandHover: Color(0xFF8F254F),
    brandPressed: Color(0xFF74203F),
    success: MoruStatusTokens(
      text: Color(0xFF216447),
      surface: Color(0xFFE4F1E9),
      border: Color(0xFF6C9C80),
    ),
    warning: MoruStatusTokens(
      text: Color(0xFF795011),
      surface: Color(0xFFF5ECD9),
      border: Color(0xFFAC8A4B),
    ),
    danger: MoruStatusTokens(
      text: Color(0xFFAB2F45),
      surface: Color(0xFFF8E6EB),
      border: Color(0xFFC17587),
    ),
    info: MoruStatusTokens(
      text: Color(0xFF245B9B),
      surface: Color(0xFFE4EDF8),
      border: Color(0xFF7093BC),
    ),
    shadowLight: Color(0xE6FFFFFF),
    shadowShade: Color(0x6BAAA2B2),
    insetLight: Color(0xEBFFFFFF),
    insetShade: Color(0x809F96AB),
    rim: Color(0xA6FFFFFF),
  );

  static const _darkColors = MoruColorTokens(
    canvas: Color(0xFF202024),
    surface: Color(0xFF29292F),
    subtle: Color(0xFF1B1B20),
    textPrimary: Color(0xFFF2F4F7),
    textSecondary: Color(0xFFB3BAC5),
    border: Color(0xFF3D444F),
    controlBorder: Color(0xFF8993A2),
    brand: Color(0xFFF1B2CA),
    onBrand: Color(0xFF30131F),
    brandSoft: Color(0xFF34252E),
    brandHover: Color(0xFFF9D0E0),
    brandPressed: Color(0xFFDA95B4),
    success: MoruStatusTokens(
      text: Color(0xFF9BD8B4),
      surface: Color(0xFF20362B),
      border: Color(0xFF5A8E6B),
    ),
    warning: MoruStatusTokens(
      text: Color(0xFFEBCD91),
      surface: Color(0xFF3B311F),
      border: Color(0xFFA58C57),
    ),
    danger: MoruStatusTokens(
      text: Color(0xFFF2A9B7),
      surface: Color(0xFF3B252E),
      border: Color(0xFFA4687B),
    ),
    info: MoruStatusTokens(
      text: Color(0xFFA9CAFA),
      surface: Color(0xFF233248),
      border: Color(0xFF607FA8),
    ),
    shadowLight: Color(0x3377717F),
    shadowShade: Color(0x9909080D),
    insetLight: Color(0x447B7486),
    insetShade: Color(0xA609080D),
    rim: Color(0x29727D8F),
  );
}

abstract final class MoruSpacing {
  static const double xs = 4;
  static const double sm = 8;
  static const double md = 12;
  static const double lg = 16;
  static const double xl = 24;
  static const double xxl = 32;
  static const double xxxl = 48;
  static const double xxxxl = 64;
}

abstract final class MoruRadius {
  static const double control = 14;
  static const double floating = 20;
  static const double panel = 22;
  static const double feature = 28;
}

abstract final class MoruControlSize {
  static const double compact = 36;
  static const double touch = 44;
  static const double choiceRow = 48;
}

abstract final class MoruBreakpoint {
  static const double minimum = 320;
  static const double medium = 600;
  static const double expanded = 840;
  static const double wide = 1200;
  static const double extraLarge = 1600;
  static const double containerMax = 1280;
  static const double readingMax = 980;
}

abstract final class MoruMotion {
  static const fast = Duration(milliseconds: 150);
  static const base = Duration(milliseconds: 220);
  static const entrance = Duration(milliseconds: 280);

  static const Curve enter = Cubic(0.16, 1, 0.3, 1);
  static const Curve exit = Cubic(0.4, 0, 1, 1);
  static const Curve standard = Cubic(0.2, 0, 0, 1);
}
