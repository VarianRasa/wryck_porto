import 'package:flutter/material.dart';
import 'package:flutter_neumorphic_studio/components/neumorphic/core/core.dart';

import '../theme/moru_tokens.dart';
import '../theme/quiet_editorial_theme.dart';
import 'neumorphic_theme_extension.dart';

/// Compatibility surface tokens for the former raised and recessed widgets.
abstract final class NeumorphicTokens {
  static Color baseColor(BuildContext context) =>
      Theme.of(context).scaffoldBackgroundColor;

  static BoxDecoration decoration(
    BuildContext context, {
    double radius = MoruRadius.panel,
    double depth = 5,
    bool inset = false,
    bool showBorder = true,
    Color? color,
  }) {
    final theme = Theme.of(context);
    final editorial = theme.extension<QuietEditorialTokens>();
    if (editorial != null) {
      return BoxDecoration(
        color: color ?? (inset ? editorial.hover : editorial.surface),
        borderRadius: BorderRadius.circular(2),
        border: showBorder ? Border.all(color: editorial.borderSubtle) : null,
      );
    }

    final tokens = theme.extension<NeumorphicThemeExtension>();
    final colors = MoruTokens.colorsFor(theme.brightness);
    final geometry = _MoruShadowGeometry.forDepth(depth, inset: inset);
    final base =
        color ??
        (inset ? tokens?.insetColor : tokens?.surfaceColor) ??
        (inset ? colors.subtle : colors.surface);
    final style =
        (tokens?.style ??
                (theme.brightness == Brightness.dark
                    ? NeumorphicStyle.dark()
                    : NeumorphicStyle.light()))
            .copyWith(
              distance: geometry.offset,
              blur: geometry.blur,
              borderRadius: radius,
            );
    final shadows = inset
        ? NeumorphicShadowBuilder.buildInset(
            distance: style.distance,
            blur: style.blur,
            lightIntensity: style.lightIntensity,
            darkIntensity: style.darkIntensity,
            lightColor: tokens?.insetLightColor ?? colors.insetLight,
            darkColor: tokens?.insetShadeColor ?? colors.insetShade,
          ).cast<BoxShadow>()
        : <BoxShadow>[
            BoxShadow(
              color: tokens?.shadowLightColor ?? colors.shadowLight,
              offset: Offset(-geometry.offset, -geometry.offset),
              blurRadius: geometry.blur,
            ),
            BoxShadow(
              color: tokens?.shadowShadeColor ?? colors.shadowShade,
              offset: Offset(geometry.offset, geometry.offset),
              blurRadius: geometry.blur,
            ),
          ];

    final boxShape = BorderRadius.circular(radius);

    return BoxDecoration(
      color: base,
      borderRadius: boxShape,
      border: showBorder
          ? Border.all(color: tokens?.rimColor ?? colors.rim)
          : null,
      boxShadow: shadows,
    );
  }
}

class _MoruShadowGeometry {
  const _MoruShadowGeometry({required this.offset, required this.blur});

  final double offset;
  final double blur;

  static _MoruShadowGeometry forDepth(double depth, {required bool inset}) {
    if (inset) return const _MoruShadowGeometry(offset: 2, blur: 5);
    if (depth <= 3) return const _MoruShadowGeometry(offset: 3, blur: 6);
    if (depth <= 6) return const _MoruShadowGeometry(offset: 6, blur: 14);
    return const _MoruShadowGeometry(offset: 8, blur: 20);
  }
}

class NeumorphicSurface extends StatelessWidget {
  const NeumorphicSurface({
    super.key,
    required this.child,
    this.padding = EdgeInsets.zero,
    this.margin = EdgeInsets.zero,
    this.radius = MoruRadius.panel,
    this.depth = 5,
    this.inset = false,
    this.showBorder = true,
    this.color,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final EdgeInsetsGeometry margin;
  final double radius;
  final double depth;
  final bool inset;
  final bool showBorder;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: margin,
      padding: padding,
      decoration: NeumorphicTokens.decoration(
        context,
        radius: radius,
        depth: depth,
        inset: inset,
        showBorder: showBorder,
        color: color,
      ),
      child: child,
    );
  }
}
