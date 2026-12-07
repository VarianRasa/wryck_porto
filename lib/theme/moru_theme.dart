import 'package:flutter/material.dart';
import 'package:flutter_neumorphic_studio/components/neumorphic/core/core.dart';
import 'package:google_fonts/google_fonts.dart';

import '../widgets/neumorphic_theme_extension.dart';
import 'moru_tokens.dart';
import 'quiet_editorial_theme.dart';

abstract final class MoruTheme {
  static TextStyle codeTextStyle({required Color color}) =>
      GoogleFonts.jetBrainsMono(color: color);

  static ThemeData build(Brightness brightness) {
    final theme = QuietEditorialTheme.build(brightness);
    final colors = MoruTokens.colorsFor(brightness);
    final flatStyle = NeumorphicStyle(
      distance: 0,
      blur: 0,
      lightIntensity: 0,
      darkIntensity: 0,
      borderRadius: MoruRadius.panel,
    );

    return theme.copyWith(
      extensions: <ThemeExtension<dynamic>>[
        QuietEditorialTokens.forBrightness(brightness),
        NeumorphicThemeExtension(
          surfaceColor: colors.surface,
          insetColor: colors.subtle,
          outlineColor: colors.border,
          shadowLightColor: Colors.transparent,
          shadowShadeColor: Colors.transparent,
          insetLightColor: Colors.transparent,
          insetShadeColor: Colors.transparent,
          rimColor: colors.rim,
          style: flatStyle,
        ),
      ],
    );
  }
}
