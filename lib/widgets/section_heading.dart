import 'package:flutter/material.dart';

import '../theme/moru_tokens.dart';

class SectionHeading extends StatelessWidget {
  const SectionHeading({super.key, required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(
        top: MoruSpacing.xxxl,
        bottom: MoruSpacing.xl,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Text(
            title,
            style: theme.textTheme.labelLarge?.copyWith(
              color: theme.colorScheme.primary,
            ),
          ),
          const SizedBox(width: MoruSpacing.lg),
          Expanded(
            child: Divider(height: 1, thickness: 1, color: theme.dividerColor),
          ),
        ],
      ),
    );
  }
}
