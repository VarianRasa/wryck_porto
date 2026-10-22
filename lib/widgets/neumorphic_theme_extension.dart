import 'package:flutter/material.dart';
import 'package:flutter_neumorphic_studio/components/neumorphic/core/core.dart';

class NeumorphicThemeExtension
    extends ThemeExtension<NeumorphicThemeExtension> {
  const NeumorphicThemeExtension({
    required this.surfaceColor,
    required this.insetColor,
    required this.outlineColor,
    required this.shadowLightColor,
    required this.shadowShadeColor,
    required this.insetLightColor,
    required this.insetShadeColor,
    required this.rimColor,
    required this.style,
  });

  final Color surfaceColor;
  final Color insetColor;
  final Color outlineColor;
  final Color shadowLightColor;
  final Color shadowShadeColor;
  final Color insetLightColor;
  final Color insetShadeColor;
  final Color rimColor;
  final NeumorphicStyle style;

  @override
  NeumorphicThemeExtension copyWith({
    Color? surfaceColor,
    Color? insetColor,
    Color? outlineColor,
    Color? shadowLightColor,
    Color? shadowShadeColor,
    Color? insetLightColor,
    Color? insetShadeColor,
    Color? rimColor,
    NeumorphicStyle? style,
  }) {
    return NeumorphicThemeExtension(
      surfaceColor: surfaceColor ?? this.surfaceColor,
      insetColor: insetColor ?? this.insetColor,
      outlineColor: outlineColor ?? this.outlineColor,
      shadowLightColor: shadowLightColor ?? this.shadowLightColor,
      shadowShadeColor: shadowShadeColor ?? this.shadowShadeColor,
      insetLightColor: insetLightColor ?? this.insetLightColor,
      insetShadeColor: insetShadeColor ?? this.insetShadeColor,
      rimColor: rimColor ?? this.rimColor,
      style: style ?? this.style,
    );
  }

  @override
  NeumorphicThemeExtension lerp(
    covariant NeumorphicThemeExtension? other,
    double t,
  ) {
    if (other == null) return this;
    return NeumorphicThemeExtension(
      surfaceColor: Color.lerp(surfaceColor, other.surfaceColor, t)!,
      insetColor: Color.lerp(insetColor, other.insetColor, t)!,
      outlineColor: Color.lerp(outlineColor, other.outlineColor, t)!,
      shadowLightColor: Color.lerp(
        shadowLightColor,
        other.shadowLightColor,
        t,
      )!,
      shadowShadeColor: Color.lerp(
        shadowShadeColor,
        other.shadowShadeColor,
        t,
      )!,
      insetLightColor: Color.lerp(insetLightColor, other.insetLightColor, t)!,
      insetShadeColor: Color.lerp(insetShadeColor, other.insetShadeColor, t)!,
      rimColor: Color.lerp(rimColor, other.rimColor, t)!,
      style: NeumorphicStyle.lerp(style, other.style, t),
    );
  }
}
