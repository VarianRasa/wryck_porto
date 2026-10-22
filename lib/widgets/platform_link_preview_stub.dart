import 'package:flutter/material.dart';

import '../utils/link_preview.dart';

Widget buildPlatformLinkPreview({
  required LinkPreviewInfo info,
  required String label,
  required Color backgroundColor,
}) => ColoredBox(
  color: backgroundColor,
  child: Center(
    child: Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.open_in_browser_rounded, size: 34),
          const SizedBox(height: 12),
          Text('Pratinjau link tersedia di web.', textAlign: TextAlign.center),
        ],
      ),
    ),
  ),
);
