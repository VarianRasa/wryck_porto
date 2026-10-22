import 'package:flutter/material.dart';

import '../utils/link_preview.dart';
import 'platform_link_preview_native.dart'
    if (dart.library.js_interop) 'platform_link_preview_web.dart'
    as platform;

class PlatformLinkPreview extends StatelessWidget {
  const PlatformLinkPreview({
    super.key,
    required this.info,
    required this.label,
    required this.backgroundColor,
  });

  final LinkPreviewInfo info;
  final String label;
  final Color backgroundColor;

  @override
  Widget build(BuildContext context) => platform.buildPlatformLinkPreview(
    info: info,
    label: label,
    backgroundColor: backgroundColor,
  );
}
