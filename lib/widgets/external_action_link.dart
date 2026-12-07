import 'package:flutter/material.dart';
import 'package:posthog_flutter/posthog_flutter.dart';
import 'package:url_launcher/url_launcher.dart';

import '../models/portfolio_models.dart';
import '../theme/moru_tokens.dart';
import '../theme/quiet_editorial_icons.dart';
import '../theme/quiet_editorial_theme.dart';
import '../utils/link_preview.dart';
import 'link_preview_dialog.dart';
import 'motion.dart';
import 'neumorphic_surface.dart';

class ExternalActionLink extends StatefulWidget {
  const ExternalActionLink({super.key, required this.action});

  final ContactAction action;
  @override
  State<ExternalActionLink> createState() => _ExternalActionLinkState();
}

class _ExternalActionLinkState extends State<ExternalActionLink> {
  bool _isHovered = false;
  bool _isFocused = false;

  Uri? _targetUri() {
    final uri = widget.action.uri;
    final label = widget.action.label.toLowerCase();

    if (label == 'telepon') {
      final rawPhone = widget.action.value.trim().isNotEmpty
          ? widget.action.value
          : uri?.toString() ?? '';
      final normalized = rawPhone.replaceAll(RegExp(r'[^0-9+]'), '');
      if (normalized.isEmpty) return uri;

      final whatsappNumber = normalized
          .replaceFirst(RegExp(r'^\+'), '')
          .replaceFirst(RegExp(r'^0'), '62');
      return Uri.parse('https://wa.me/$whatsappNumber');
    }

    if (label == 'email') {
      final rawEmail = widget.action.value.trim().isNotEmpty
          ? widget.action.value
          : uri?.path ?? '';
      final email = rawEmail.replaceFirst('mailto:', '').trim();
      if (email.isEmpty) return uri;

      return Uri.https('mail.google.com', '/mail/', {
        'view': 'cm',
        'fs': '1',
        'to': email,
      });
    }

    return uri;
  }

  Future<void> _open(BuildContext context) async {
    final uri = _targetUri();
    if (uri == null) return;
    await Posthog().capture(
      eventName: 'contact_action_opened',
      properties: {'contact_method': widget.action.label.toLowerCase()},
    );
    if (!context.mounted) return;
    final isNativeContact = const {
      'email',
      'telepon',
    }.contains(widget.action.label.toLowerCase());
    final preview = LinkPreviewInfo.fromUri(uri);
    if (!isNativeContact && preview.type != LinkPreviewType.external) {
      await showLinkPreview(
        context,
        info: preview,
        title: widget.action.label,
        language: PortfolioLanguage.id,
      );
      return;
    }

    final messenger = ScaffoldMessenger.maybeOf(context);
    var opened = false;
    try {
      opened = await launchUrl(uri, mode: LaunchMode.platformDefault);
    } catch (_) {
      opened = false;
    }
    if (!opened && messenger != null) {
      messenger.showSnackBar(
        SnackBar(content: Text('Tidak dapat membuka ${widget.action.label}.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final quietTokens = theme.extension<QuietEditorialTokens>();
    final quietEditorial = quietTokens != null;
    final highlighted = _isHovered || _isFocused;
    final hasAction = _targetUri() != null;

    final child = MouseRegion(
      onEnter: hasAction ? (_) => setState(() => _isHovered = true) : null,
      onExit: hasAction ? (_) => setState(() => _isHovered = false) : null,
      cursor: hasAction ? SystemMouseCursors.click : SystemMouseCursors.basic,
      child: AnimatedContainer(
        duration: motionDuration(context, MoruMotion.base),
        padding: quietEditorial
            ? const EdgeInsets.symmetric(vertical: 3)
            : const EdgeInsets.symmetric(
                horizontal: MoruSpacing.md,
                vertical: MoruSpacing.sm,
              ),
        decoration: quietEditorial
            ? const BoxDecoration()
            : NeumorphicTokens.decoration(
                context,
                radius: MoruRadius.control,
                depth: _isHovered ? 2 : 3,
                inset: _isHovered,
                color: _isHovered
                    ? Color.lerp(
                        theme.scaffoldBackgroundColor,
                        theme.colorScheme.primary,
                        0.06,
                      )
                    : theme.scaffoldBackgroundColor,
              ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (quietEditorial)
              Icon(
                QuietEditorialIcons.contactAction(widget.action.label),
                size: 13,
                color: highlighted
                    ? quietTokens.textPrimary
                    : quietTokens.textMuted,
              )
            else
              Container(
                padding: const EdgeInsets.all(MoruSpacing.xs),
                decoration: BoxDecoration(
                  color: theme.colorScheme.primaryContainer,
                  borderRadius: BorderRadius.circular(MoruRadius.control),
                ),
                child: Icon(
                  widget.action.icon,
                  size: 14,
                  color: theme.colorScheme.primary,
                ),
              ),
            SizedBox(width: quietEditorial ? 6 : MoruSpacing.sm),
            Flexible(
              child: AnimatedDefaultTextStyle(
                duration: motionDuration(context, MoruMotion.fast),
                curve: Curves.easeOutCubic,
                style:
                    (quietEditorial
                            ? QuietEditorialTheme.withWeight(
                                theme.textTheme.bodySmall,
                                FontWeight.w400,
                              )!
                            : theme.textTheme.bodySmall!.copyWith(
                                fontWeight: _isHovered
                                    ? FontWeight.w600
                                    : FontWeight.w500,
                              ))
                        .copyWith(
                          color: quietEditorial
                              ? hasAction
                                    ? highlighted
                                          ? quietTokens.textPrimary
                                          : quietTokens.textSecondary
                                    : quietTokens.textMuted
                              : hasAction
                              ? theme.colorScheme.primary
                              : theme.colorScheme.onSurface,
                        ),
                child: Text(
                  widget.action.value,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ),
          ],
        ),
      ),
    );

    if (!hasAction) {
      return Semantics(
        label: '${widget.action.label}: ${widget.action.value}',
        child: child,
      );
    }

    return Semantics(
      link: true,
      label: '${widget.action.label}: ${widget.action.value}',
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () => _open(context),
          onFocusChange: (focused) => setState(() => _isFocused = focused),
          focusColor: Colors.transparent,
          hoverColor: Colors.transparent,
          splashColor: Colors.transparent,
          borderRadius: quietEditorial
              ? BorderRadius.zero
              : BorderRadius.circular(MoruRadius.control),
          child: child,
        ),
      ),
    );
  }
}
