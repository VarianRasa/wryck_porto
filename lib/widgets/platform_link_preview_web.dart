import 'dart:js_interop';
import 'dart:math' as math;
import 'dart:ui_web' as ui_web;

import 'package:flutter/material.dart';
import 'package:web/web.dart' as web;

import '../theme/quiet_editorial_icons.dart';
import '../theme/quiet_editorial_theme.dart';
import '../utils/link_preview.dart';

Widget buildPlatformLinkPreview({
  required LinkPreviewInfo info,
  required String label,
  required Color backgroundColor,
}) {
  final source = info.embedUri;
  if (source == null) {
    return _PreviewMessage(
      icon: Icons.visibility_off_outlined,
      message: 'Pratinjau tertanam tidak tersedia untuk link ini.',
      backgroundColor: backgroundColor,
    );
  }

  final viewKey = '${info.type}|$source|$label';
  final viewType = _registeredViews.putIfAbsent(viewKey, () {
    final type = 'portfolio-link-preview-${_registeredViews.length}';
    ui_web.platformViewRegistry.registerViewFactory(type, (int viewId) {
      if (info.type == LinkPreviewType.video) {
        final video = web.HTMLVideoElement()
          ..src = source.toString()
          ..controls = true
          ..playsInline = true
          ..setAttribute('aria-label', label)
          ..setAttribute('preload', 'metadata');
        video.style
          ..width = '100%'
          ..height = '100%'
          ..objectFit = 'contain';
        return video;
      }

      final frame = web.HTMLIFrameElement()
        ..title = label
        ..referrerPolicy = 'no-referrer'
        ..setAttribute('loading', 'lazy');
      if (info.type == LinkPreviewType.website) {
        frame.setAttribute(
          'sandbox',
          'allow-forms allow-modals allow-popups allow-popups-to-escape-sandbox '
              'allow-presentation allow-scripts allow-same-origin',
        );
      } else if (info.type != LinkPreviewType.pdf) {
        final trustedDocument =
            info.type == LinkPreviewType.figma ||
            (info.type == LinkPreviewType.document &&
                (source.host == 'docs.google.com' ||
                    source.host == 'drive.google.com' ||
                    source.host == 'view.officeapps.live.com'));
        frame.setAttribute(
          'sandbox',
          trustedDocument
              ? 'allow-forms allow-popups allow-popups-to-escape-sandbox '
                    'allow-presentation allow-scripts allow-same-origin'
              : 'allow-forms allow-popups allow-popups-to-escape-sandbox '
                    'allow-presentation allow-scripts',
        );
      }
      if (info.type != LinkPreviewType.website) {
        frame.allow = 'fullscreen';
      }
      frame.src = source.toString();
      if (info.type == LinkPreviewType.website) {
        final viewportWidth = info.isMobileWebPreview ? 412.0 : 1920.0;
        final viewportHeight = info.isMobileWebPreview ? 732.0 : 1080.0;
        return _buildScaledFrame(
          frame,
          backgroundColor,
          viewportWidth: viewportWidth,
          viewportHeight: viewportHeight,
        );
      }
      frame.style
        ..border = '0'
        ..width = '100%'
        ..height = '100%';
      return frame;
    });
    return type;
  });
  return ColoredBox(
    color: backgroundColor,
    child: HtmlElementView(viewType: viewType),
  );
}

/// Mounts website previews inside a fixed virtual viewport scaled cleanly
/// to the container (1920x1080 for desktop sites, 412x732 for mobile sites).
web.HTMLElement _buildScaledFrame(
  web.HTMLIFrameElement frame,
  Color backgroundColor, {
  required double viewportWidth,
  required double viewportHeight,
}) {
  final wrapper = web.HTMLDivElement()
    ..setAttribute(
      'data-preview-viewport',
      '${viewportWidth.toInt()}x${viewportHeight.toInt()}',
    );
  wrapper.style
    ..width = '100%'
    ..height = '100%'
    ..overflow = 'hidden'
    ..position = 'relative'
    ..backgroundColor = _cssColor(backgroundColor);

  frame.style
    ..border = '0'
    ..width = '${viewportWidth.toInt()}px'
    ..height = '${viewportHeight.toInt()}px'
    ..position = 'absolute'
    ..top = '0'
    ..left = '0'
    ..transformOrigin = '0 0';

  wrapper.appendChild(frame);

  void updateScale() {
    final rect = wrapper.getBoundingClientRect();
    final width = rect.width;
    final height = rect.height;
    if (width <= 0 || height <= 0) return;
    final scale = math.min(
      width / viewportWidth,
      height / viewportHeight,
    );
    final offsetX = (width - viewportWidth * scale) / 2;
    final offsetY = (height - viewportHeight * scale) / 2;
    frame.style
      ..left = '${offsetX.toStringAsFixed(2)}px'
      ..top = '${offsetY.toStringAsFixed(2)}px'
      ..transform = 'scale(${scale.toStringAsFixed(6)})';
  }

  final observer = web.ResizeObserver(
    ((JSArray<web.ResizeObserverEntry> _, web.ResizeObserver _) {
      updateScale();
    }).toJS,
  );
  observer.observe(wrapper);
  web.window.requestAnimationFrame(((JSNumber _) => updateScale()).toJS);
  return wrapper;
}

String _cssColor(Color color) {
  final argb = color.toARGB32();
  final r = (argb >> 16) & 0xff;
  final g = (argb >> 8) & 0xff;
  final b = argb & 0xff;
  final a = ((argb >> 24) & 0xff) / 255.0;
  return 'rgba($r, $g, $b, ${a.toStringAsFixed(3)})';
}

final Map<String, String> _registeredViews = {};

class _PreviewMessage extends StatelessWidget {
  const _PreviewMessage({
    required this.icon,
    required this.message,
    required this.backgroundColor,
  });

  final IconData icon;
  final String message;
  final Color backgroundColor;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final quietEditorial = theme.extension<QuietEditorialTokens>() != null;
    return ColoredBox(
      color: backgroundColor,
      child: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                quietEditorial ? QuietEditorialIcons.previewUnavailable : icon,
                size: quietEditorial ? 20 : 34,
                color: quietEditorial
                    ? QuietEditorialTokens.of(context).textMuted
                    : theme.colorScheme.primary,
              ),
              const SizedBox(height: 12),
              Text(message, textAlign: TextAlign.center),
            ],
          ),
        ),
      ),
    );
  }
}
