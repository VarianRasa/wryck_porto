import 'package:flutter/material.dart';

import '../theme/moru_tokens.dart';
import '../theme/quiet_editorial_theme.dart';

class SectionHeading extends StatelessWidget {
  const SectionHeading({
    super.key,
    required this.title,
    this.quietEditorial = false,
  });

  final String title;
  final bool quietEditorial;

  String _sentenceCase(String value) {
    final normalized = value.trim().toLowerCase();
    if (normalized.isEmpty) return normalized;
    return '${normalized[0].toUpperCase()}${normalized.substring(1)}';
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final quiet = theme.extension<QuietEditorialTokens>();
    if (quietEditorial && quiet != null) {
      return Padding(
        padding: const EdgeInsets.only(top: 26, bottom: 8),
        child: Semantics(
          header: true,
          child: Text(
            _sentenceCase(title),
            style: QuietEditorialTheme.withWeight(
              theme.textTheme.titleMedium?.copyWith(color: quiet.textPrimary),
              FontWeight.w500,
            ),
          ),
        ),
      );
    }
    final style = theme.textTheme.labelLarge?.copyWith(
      color: quiet?.textSecondary ?? theme.colorScheme.primary,
      letterSpacing: quiet == null ? null : 0.4,
      fontWeight: quiet == null ? null : FontWeight.w600,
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
