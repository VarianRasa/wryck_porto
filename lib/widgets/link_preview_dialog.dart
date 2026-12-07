import 'package:flutter/material.dart';
import 'package:pointer_interceptor/pointer_interceptor.dart';
import 'package:url_launcher/url_launcher.dart';

import '../models/portfolio_models.dart';
import '../theme/moru_tokens.dart';
import '../theme/quiet_editorial_icons.dart';
import '../theme/quiet_editorial_theme.dart';
import '../utils/link_preview.dart';
import 'platform_link_preview.dart';

Future<void> showLinkPreview(
  BuildContext context, {
  required LinkPreviewInfo info,
  required String title,
  required PortfolioLanguage language,
  bool startWebsitePreview = false,
}) async {
  await showDialog<void>(
    context: context,
    barrierDismissible: true,
    builder: (context) => _LinkPreviewDialog(
      info: info,
      title: title,
      language: language,
      startWebsitePreview: startWebsitePreview,
    ),
  );
}

class _LinkPreviewDialog extends StatefulWidget {
  const _LinkPreviewDialog({
    required this.info,
    required this.title,
    required this.language,
    this.startWebsitePreview = false,
  });

  final LinkPreviewInfo info;
  final String title;
  final PortfolioLanguage language;
  final bool startWebsitePreview;

  @override
  State<_LinkPreviewDialog> createState() => _LinkPreviewDialogState();
}

class _LinkPreviewDialogState extends State<_LinkPreviewDialog> {
  late bool _showWebsitePreview;

  @override
  void initState() {
    super.initState();
    _showWebsitePreview = widget.startWebsitePreview;
  }

  Future<void> _openSource(BuildContext context) async {
    if (!widget.info.canOpenExternally) return;
    final messenger = ScaffoldMessenger.maybeOf(context);
    final opened = await launchUrl(
      widget.info.sourceUri,
      mode: LaunchMode.externalApplication,
    );
    if (!opened && context.mounted && messenger != null) {
      messenger.showSnackBar(
        SnackBar(
          content: Text(
            widget.language == PortfolioLanguage.en
                ? 'Could not open this link.'
                : 'Tidak dapat membuka link ini.',
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final info = widget.info;
    final title = widget.title;
    final language = widget.language;
    final isEnglish = language == PortfolioLanguage.en;
    final isNarrow = MediaQuery.sizeOf(context).width < MoruBreakpoint.expanded;
    final theme = Theme.of(context);
    final quietEditorial = theme.extension<QuietEditorialTokens>() != null;
    final background = theme.colorScheme.surface;
    final isWebsiteFallback = info.type == LinkPreviewType.website;
    final message = isWebsiteFallback
        ? (isEnglish
              ? 'Some websites block embedded previews. Open link to view the full page.'
              : 'Sebagian situs memblokir pratinjau tertanam. Buka link untuk melihat halaman.')
        : info.canEmbed
        ? (isEnglish
              ? 'If the preview does not load, the provider may block embedding. Open the original link in a new tab.'
              : 'Jika pratinjau tidak tampil, provider mungkin memblokir embed. Buka link asli di tab baru.')
        : info.canOpenExternally
        ? (isEnglish
              ? 'This link cannot be previewed safely here. Open it in a new tab instead.'
              : 'Link ini tidak dapat dipratinjau dengan aman di sini. Buka link di tab baru.')
        : (isEnglish
              ? 'This link uses an unsupported or unsafe URL scheme.'
              : 'Skema URL ini tidak didukung atau tidak aman.');

    return Dialog(
      backgroundColor: background,
      surfaceTintColor: Colors.transparent,
      insetPadding: EdgeInsets.all(isNarrow ? 0 : MoruSpacing.xl),
      clipBehavior: Clip.antiAlias,
      child: SizedBox(
        width: isNarrow
            ? double.infinity
            : MediaQuery.sizeOf(context).width - MoruSpacing.xl * 2,
        height: isNarrow
            ? double.infinity
            : MediaQuery.sizeOf(context).height - MoruSpacing.xl * 2,
        child: SafeArea(
          child: Column(
            children: [
              PointerInterceptor(
                child: Padding(
                  padding: EdgeInsets.symmetric(
                    horizontal: isNarrow ? MoruSpacing.md : MoruSpacing.xl,
                    vertical: MoruSpacing.md,
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: quietEditorial
                              ? QuietEditorialTheme.withWeight(
                                  theme.textTheme.titleMedium,
                                  FontWeight.w500,
                                )
                              : theme.textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.w700,
                                ),
                        ),
                      ),
                      if (info.canOpenExternally) ...[
                        const SizedBox(width: MoruSpacing.sm),
                        TextButton.icon(
                          onPressed: () => _openSource(context),
                          style: quietEditorial
                              ? QuietEditorialTheme.textLinkStyle(context)
                              : null,
                          icon: Icon(
                            quietEditorial
                                ? QuietEditorialIcons.externalLink
                                : Icons.open_in_new_rounded,
                            size: 18,
                          ),
                          label: Text(isEnglish ? 'Open link' : 'Buka link'),
                        ),
                      ],
                      IconButton(
                        tooltip: isEnglish
                            ? 'Close preview'
                            : 'Tutup pratinjau',
                        onPressed: () => Navigator.of(context).pop(),
                        icon: Icon(
                          quietEditorial
                              ? QuietEditorialIcons.clear
                              : Icons.close_rounded,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              Divider(height: 1, color: theme.dividerColor),
              if (isWebsiteFallback && info.canEmbed)
                PointerInterceptor(
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: TextButton.icon(
                      onPressed: () => setState(
                        () => _showWebsitePreview = !_showWebsitePreview,
                      ),
                      icon: Icon(
                        _showWebsitePreview
                            ? quietEditorial
                                  ? QuietEditorialIcons.back
                                  : Icons.arrow_back_rounded
                            : quietEditorial
                            ? QuietEditorialIcons.preview
                            : Icons.visibility_outlined,
                      ),
                      label: Text(
                        _showWebsitePreview
                            ? (isEnglish
                                  ? 'Back to link details'
                                  : 'Kembali ke info link')
                            : (isEnglish
                                  ? 'Try embedded preview'
                                  : 'Coba pratinjau tertanam'),
                      ),
                    ),
                  ),
                ),
              Expanded(
                child: isWebsiteFallback && !_showWebsitePreview
                    ? _WebsitePreviewCard(
                        info: info,
                        title: title,
                        language: language,
                      )
                    : info.canEmbed
                    ? _PreviewContent(
                        info: info,
                        title: title,
                        backgroundColor: background,
                      )
                    : PointerInterceptor(
                        child: Center(
                          child: Padding(
                            padding: const EdgeInsets.all(MoruSpacing.xxl),
                            child: Text(
                              message,
                              textAlign: TextAlign.center,
                              style: theme.textTheme.bodyLarge,
                            ),
                          ),
                        ),
                      ),
              ),
              PointerInterceptor(
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(
                    horizontal: MoruSpacing.lg,
                    vertical: MoruSpacing.sm,
                  ),
                  color: theme.colorScheme.surface,
                  child: Text(
                    message,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurface,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _WebsitePreviewCard extends StatelessWidget {
  const _WebsitePreviewCard({
    required this.info,
    required this.title,
    required this.language,
  });

  final LinkPreviewInfo info;
  final String title;
  final PortfolioLanguage language;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final quietEditorial = theme.extension<QuietEditorialTokens>() != null;
    final isEnglish = language == PortfolioLanguage.en;
    final sourceUri = info.sourceUri;
    final displayUri = Uri(
      scheme: sourceUri.scheme,
      host: sourceUri.host,
      port: sourceUri.hasPort ? sourceUri.port : null,
      path: sourceUri.path,
    );
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 520),
        child: Container(
          margin: const EdgeInsets.all(MoruSpacing.lg),
          padding: const EdgeInsets.all(MoruSpacing.xl),
          decoration: BoxDecoration(
            color: theme.colorScheme.surface,
            borderRadius: BorderRadius.circular(MoruRadius.feature),
            border: Border.all(color: theme.colorScheme.outlineVariant),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(
                quietEditorial
                    ? QuietEditorialIcons.globe
                    : Icons.language_rounded,
                size: quietEditorial ? 20 : 30,
                color: quietEditorial
                    ? QuietEditorialTokens.of(context).textMuted
                    : theme.colorScheme.primary,
              ),
              const SizedBox(height: MoruSpacing.md),
              Text(
                title,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.titleLarge,
              ),
              const SizedBox(height: MoruSpacing.sm),
              Text(
                info.sourceUri.host,
                style: theme.textTheme.titleSmall?.copyWith(
                  color: theme.colorScheme.primary,
                ),
              ),
              const SizedBox(height: MoruSpacing.xs),
              Text(
                displayUri.toString(),
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: MoruSpacing.md),
              Text(
                isEnglish
                    ? 'The destination may prevent its page from appearing inside another site.'
                    : 'Situs tujuan mungkin mencegah halamannya tampil di dalam situs lain.',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PreviewContent extends StatelessWidget {
  const _PreviewContent({
    required this.info,
    required this.title,
    required this.backgroundColor,
  });

  final LinkPreviewInfo info;
  final String title;
  final Color backgroundColor;

  @override
  Widget build(BuildContext context) {
    if (info.type == LinkPreviewType.image) {
      return ColoredBox(
        color: backgroundColor,
        child: Center(
          child: InteractiveViewer(
            minScale: 0.5,
            maxScale: 5,
            child: Image.network(
              info.sourceUri.toString(),
              fit: BoxFit.contain,
              errorBuilder: (context, error, stackTrace) =>
                  const Center(child: Text('Image preview is unavailable.')),
            ),
          ),
        ),
      );
    }
    return PlatformLinkPreview(
      info: info,
      label: title,
      backgroundColor: backgroundColor,
    );
  }
}
