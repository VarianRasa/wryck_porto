import 'package:flutter/material.dart';

import 'quiet_editorial_theme.dart';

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
  static MoruColorTokens colorsFor(Brightness brightness) {
    final tokens = QuietEditorialTokens.forBrightness(brightness);

    MoruStatusTokens status(QuietEditorialStatusTokens status) =>
        MoruStatusTokens(
          text: status.text,
          surface: status.surface,
          border: status.border,
        );

    return MoruColorTokens(
      canvas: tokens.canvas,
      surface: tokens.surface,
      subtle: tokens.hover,
      textPrimary: tokens.textPrimary,
      textSecondary: tokens.textSecondary,
      border: tokens.borderSubtle,
      controlBorder: tokens.borderStrong,
      brand: tokens.textPrimary,
      onBrand: tokens.canvas,
      brandSoft: tokens.hover,
      brandHover: tokens.textSecondary,
      brandPressed: tokens.textPrimary,
      success: status(tokens.success),
      warning: status(tokens.warning),
      danger: status(tokens.danger),
      info: status(tokens.info),
      shadowLight: Colors.transparent,
      shadowShade: Colors.transparent,
      insetLight: Colors.transparent,
      insetShade: Colors.transparent,
      rim: tokens.borderSubtle,
    );
  }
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
