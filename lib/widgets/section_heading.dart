import 'package:flutter/material.dart';

import '../theme/moru_tokens.dart';

class SectionHeading extends StatelessWidget {
  const SectionHeading({super.key, required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final style = theme.textTheme.labelLarge?.copyWith(
      color: theme.colorScheme.primary,
    );
    return LayoutBuilder(
      builder: (context, constraints) {
        final measure = TextPainter(
          text: TextSpan(text: title, style: style),
          textDirection: Directionality.of(context),
          textScaler: MediaQuery.textScalerOf(context),
        )..layout();
        final stacked =
            measure.width + MoruSpacing.lg + 36 > constraints.maxWidth;
        final heading = Text(title, style: style);
        return Padding(
          padding: const EdgeInsets.only(
            top: MoruSpacing.xxxl,
            bottom: MoruSpacing.xl,
          ),
          child: stacked
              ? Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    heading,
                    const SizedBox(height: MoruSpacing.sm),
                    Divider(height: 1, thickness: 1, color: theme.dividerColor),
                  ],
                )
              : Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    heading,
                    const SizedBox(width: MoruSpacing.lg),
                    Expanded(
                      child: Divider(
                        height: 1,
                        thickness: 1,
                        color: theme.dividerColor,
                      ),
                    ),
                  ],
                ),
        );
      },
    );
  }
}
