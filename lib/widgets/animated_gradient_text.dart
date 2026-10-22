import 'package:flutter/material.dart';

import '../theme/moru_tokens.dart';

class AnimatedGradientText extends StatelessWidget {
  const AnimatedGradientText({
    super.key,
    required this.text,
    this.style,
    this.textAlign,
    this.gradientColors,
    this.duration = const Duration(seconds: 3),
  });

  final String text;
  final TextStyle? style;
  final TextAlign? textAlign;
  final List<Color>? gradientColors;
  final Duration duration;

  @override
  Widget build(BuildContext context) {
    final colors = MoruTokens.colorsFor(Theme.of(context).brightness);
    final gradient = gradientColors ?? [colors.brandHover, colors.brand];

    return ShaderMask(
      blendMode: BlendMode.srcIn,
      shaderCallback: (bounds) => LinearGradient(
        begin: Alignment.centerLeft,
        end: Alignment.centerRight,
        colors: gradient,
      ).createShader(bounds),
      child: Text(text, style: style, textAlign: textAlign),
    );
  }
}
