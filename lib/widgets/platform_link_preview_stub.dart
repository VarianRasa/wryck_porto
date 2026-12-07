import 'package:flutter/material.dart';

import '../theme/quiet_editorial_icons.dart';
import '../theme/quiet_editorial_theme.dart';
import '../utils/link_preview.dart';

Widget buildPlatformLinkPreview({
  required LinkPreviewInfo info,
  required String label,
  required Color backgroundColor,
}) {
  return Builder(
    builder: (context) {
      final quietEditorial =
          Theme.of(context).extension<QuietEditorialTokens>() != null;
      return ColoredBox(
        color: backgroundColor,
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  quietEditorial
                      ? QuietEditorialIcons.externalLink
                      : Icons.open_in_browser_rounded,
                  size: quietEditorial ? 20 : 34,
                ),
                const SizedBox(height: 12),
                Text(
                  'Pratinjau link tersedia di web.',
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
        ),
      );
    },
  );
}
