import 'package:flutter/material.dart';

import '../theme/moru_tokens.dart';
import 'neumorphic_surface.dart';

/// Kept as a compatibility wrapper for existing callers; the visual treatment
/// is now a shared neumorphic surface rather than blurred glass.
class GlassContainer extends StatelessWidget {
  const GlassContainer({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(MoruSpacing.lg),
    this.borderRadius = MoruRadius.floating,
    this.blur = 12.0,
    this.opacity,
    this.borderColor,
    this.gradient,
    this.neonGlow = false,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final double borderRadius;
  final double blur;
  final double? opacity;
  final Color? borderColor;
  final Gradient? gradient;
  final bool neonGlow;

  @override
  Widget build(BuildContext context) {
    return NeumorphicSurface(
      padding: padding,
      radius: borderRadius,
      depth: 5,
      child: child,
    );
  }
}
