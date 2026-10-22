import 'package:flutter/material.dart';

import '../utils/link_preview.dart';

Widget buildPlatformLinkPreview({
  required LinkPreviewInfo info,
  required String label,
  required Color backgroundColor,
}) => ColoredBox(
  color: backgroundColor,
  child: Center(child: Text('Pratinjau link tersedia di Flutter Web.')),
);
