import 'package:flutter/material.dart';

import '../models/portfolio_models.dart';
import '../theme/moru_tokens.dart';
import '../theme/quiet_editorial_theme.dart';
import 'external_action_link.dart';

class ContactBar extends StatelessWidget {
  const ContactBar({
    super.key,
    required this.actions,
    this.alignment = WrapAlignment.center,
  });

  final List<ContactAction> actions;
  final WrapAlignment alignment;

  @override
  Widget build(BuildContext context) {
    final quietEditorial =
        Theme.of(context).extension<QuietEditorialTokens>() != null;
    return Wrap(
      alignment: alignment,
      spacing: quietEditorial ? 8 : MoruSpacing.md,
      runSpacing: quietEditorial ? 2 : MoruSpacing.sm,
      children: [
        for (final action in actions)
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 260),
            child: ExternalActionLink(action: action),
          ),
      ],
    );
  }
}
