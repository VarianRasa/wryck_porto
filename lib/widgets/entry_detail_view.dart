import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';

import '../models/portfolio_models.dart';
import '../theme/moru_tokens.dart';
import '../theme/editorial_theme.dart';
import '../theme/quiet_editorial_icons.dart';
import '../theme/quiet_editorial_theme.dart';
import '../utils/link_preview.dart';
import 'fade_in_widget.dart';
import 'section_heading.dart';
import 'platform_link_preview.dart';
import 'neumorphic_surface.dart';
import 'neumorphic_controls.dart';
import 'link_preview_dialog.dart';
import 'skill_directory.dart';

class EntryDetailView extends StatelessWidget {
  const EntryDetailView({
    super.key,
    required this.entry,
    required this.language,
    this.sectionAnchorKeys = const {},
  });

  final PortfolioEntry entry;
  final PortfolioLanguage language;
  final Map<String, GlobalKey> sectionAnchorKeys;

  String get _detailTitle {
    if (language == PortfolioLanguage.id) return entry.kind.detailTitle;
    return switch (entry.kind) {
      PortfolioEntryKind.profile => 'Profile Detail',
      PortfolioEntryKind.education => 'Education Detail',
      PortfolioEntryKind.internship => 'Internship Detail',
      PortfolioEntryKind.project => 'Project Detail',
      PortfolioEntryKind.volunteering => 'Volunteering Detail',
      PortfolioEntryKind.skill => 'Skill Detail',
      PortfolioEntryKind.certification => 'Certification Detail',
      PortfolioEntryKind.tools => 'Tools Detail',
      PortfolioEntryKind.language => 'Language Detail',
    };
  }

  Color _accentColor(BuildContext context) {
    return Theme.of(context).colorScheme.primary;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final quietEditorial = theme.extension<QuietEditorialTokens>() != null;
    final editorial =
        quietEditorial || theme.extension<EditorialStyle>() != null;
    final accent = _accentColor(context);
    final mutedStyle = theme.textTheme.bodyMedium?.copyWith(
      color: quietEditorial
          ? QuietEditorialTokens.of(context).textSecondary
          : theme.colorScheme.onSurfaceVariant,
      height: quietEditorial ? 20 / 14 : 1.6,
    );

    final quietTokens = quietEditorial
        ? QuietEditorialTokens.of(context)
        : null;
    final hasScreenshot =
        entry.previewAssetPath != null && entry.previewAssetPath!.isNotEmpty;
    final hasLiveNonVideoEmbed = entry.mediaItems.any((item) {
      if (item.kind == PortfolioMediaKind.video ||
          item.kind == PortfolioMediaKind.image) {
        return false;
      }
      final uri = item.uri;
      if (uri == null) return false;
      final info = LinkPreviewInfo.fromUri(
        uri,
        contentType: item.contentType,
        fileName: item.fileName,
        mediaKind: item.kind,
      );
      return info.canEmbed && info.type != LinkPreviewType.video;
    });
    final hasGallery = entry.previewItems.isNotEmpty;
    PortfolioMediaItem? standaloneVideoItem;
    if (!hasGallery && !hasScreenshot && hasLiveNonVideoEmbed) {
      for (final item in entry.mediaItems) {
        if (item.kind == PortfolioMediaKind.video) {
          standaloneVideoItem = item;
          break;
        }
      }
    }
    var hasLiveWebFallbackCard = false;
    final inlineMediaItems = hasGallery
        ? entry.mediaItems
              .where((item) {
                if (item.kind == PortfolioMediaKind.image ||
                    item.kind == PortfolioMediaKind.video) {
                  return false;
                }
                final uri = item.uri;
                if (uri == null) return false;
                final info = LinkPreviewInfo.fromUri(
                  uri,
                  contentType: item.contentType,
                  fileName: item.fileName,
                  mediaKind: item.kind,
                );
                if (!info.canEmbed && info.isWebsiteWithPreviewFallback) {
                  hasLiveWebFallbackCard = true;
                  return true;
                }
                return info.canEmbed;
              })
              .toList(growable: false)
        : hasScreenshot
        ? entry.mediaItems
              .where((item) {
                if (item.kind == PortfolioMediaKind.image) {
                  return false;
                }
                if (item.kind == PortfolioMediaKind.video) {
                  return true;
                }
                final uri = item.uri;
                if (uri == null) return false;
                final info = LinkPreviewInfo.fromUri(
                  uri,
                  contentType: item.contentType,
                  fileName: item.fileName,
                  mediaKind: item.kind,
                );
                if (!info.canEmbed && info.isWebsiteWithPreviewFallback) {
                  hasLiveWebFallbackCard = true;
                  return true;
                }
                return info.canEmbed;
              })
              .toList(growable: false)
        : standaloneVideoItem != null
        ? entry.mediaItems
              .where((item) => item != standaloneVideoItem)
              .toList(growable: false)
        : entry.mediaItems;
    final hasEmbeddablePreview = inlineMediaItems.any((item) {
      if (item.kind == PortfolioMediaKind.image ||
          item.kind == PortfolioMediaKind.video) {
        return true;
      }
      final uri = item.uri;
      if (uri == null) return false;
      final info = LinkPreviewInfo.fromUri(
        uri,
        contentType: item.contentType,
        fileName: item.fileName,
        mediaKind: item.kind,
      );
      return info.canEmbed ||
          ((hasScreenshot || hasGallery) && info.isWebsiteWithPreviewFallback);
    });

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (quietEditorial) ...[
          FadeInSlide(
            delay: const Duration(milliseconds: 120),
            child: LayoutBuilder(
              builder: (context, constraints) {
                final titleWidget = Text(
                  entry.titleFor(language),
                  style: QuietEditorialTheme.withWeight(
                    theme.textTheme.displayMedium?.copyWith(
                      fontSize: constraints.maxWidth < 460 ? 18 : 20,
                      height: 1.3,
                      letterSpacing: -0.15,
                      color: quietTokens?.textPrimary,
                    ),
                    FontWeight.w500,
                  ),
                );
                final periodText = entry.period;
                if (periodText == null ||
                    periodText.trim().isEmpty ||
                    constraints.maxWidth < 360) {
                  return titleWidget;
                }
                return Row(
                  crossAxisAlignment: CrossAxisAlignment.baseline,
                  textBaseline: TextBaseline.alphabetic,
                  children: [
                    Expanded(child: titleWidget),
                    const SizedBox(width: 16),
                    Text(
                      periodText,
                      textAlign: TextAlign.right,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: quietTokens?.textMuted,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
          const SizedBox(height: 6),
          FadeInSlide(
            delay: const Duration(milliseconds: 200),
            child: Wrap(
              spacing: 8,
              runSpacing: 4,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Text(
                  _detailTitle,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: quietTokens?.textMuted,
                  ),
                ),
                if (entry.subtitleFor(language) != null &&
                    entry.subtitleFor(language)!.trim().isNotEmpty) ...[
                  Text(
                    '·',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: quietTokens?.textMuted,
                    ),
                  ),
                  Text(
                    entry.subtitleFor(language)!,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: quietTokens?.textSecondary,
                    ),
                  ),
                ],
                if (entry.location != null &&
                    entry.location!.trim().isNotEmpty) ...[
                  Text(
                    '·',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: quietTokens?.textMuted,
                    ),
                  ),
                  Text(
                    entry.location!,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: quietTokens?.textMuted,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ] else ...[
          // Category badge for legacy/Moru surfaces
          FadeInSlide(
            delay: const Duration(milliseconds: 100),
            child: Text(
              _detailTitle,
              style: theme.textTheme.labelMedium?.copyWith(
                color: accent,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          const SizedBox(height: 12),
          FadeInSlide(
            delay: const Duration(milliseconds: 200),
            child: Text(
              entry.titleFor(language),
              style:
                  (editorial
                          ? theme.textTheme.displayMedium
                          : theme.textTheme.headlineMedium)
                      ?.copyWith(
                        fontSize: editorial
                            ? (MediaQuery.sizeOf(context).width < 600 ? 38 : 64)
                            : null,
                        height: editorial ? 1.02 : null,
                        fontWeight: FontWeight.w800,
                        letterSpacing: editorial ? -1.2 : -0.3,
                      ),
            ),
          ),
          const SizedBox(height: 10),
          FadeInSlide(
            delay: const Duration(milliseconds: 300),
            child: _MetadataLine(
              entry: entry,
              language: language,
              accent: accent,
            ),
          ),
        ],
        const SizedBox(height: 24),
        // Summary
        FadeInSlide(
          delay: const Duration(milliseconds: 320),
          child: Text(
            entry.summaryFor(language),
            style: theme.textTheme.bodyLarge?.copyWith(
              fontSize: quietEditorial ? 15 : null,
              height: quietEditorial ? 24 / 15 : 1.65,
              color: quietEditorial
                  ? quietTokens!.textPrimary
                  : theme.colorScheme.onSurface,
            ),
          ),
        ),
        if (quietEditorial &&
            entry.mediaItems.isNotEmpty &&
            hasEmbeddablePreview) ...[
          SectionHeading(
            key: sectionAnchorKeys['live-preview'],
            title: language == PortfolioLanguage.en
                ? 'LIVE PREVIEW'
                : 'PRATINJAU LANGSUNG',
            quietEditorial: true,
          ),
          entry.kind == PortfolioEntryKind.certification
              ? _CertificationPreviewGroups(
                  items: inlineMediaItems,
                  language: language,
                )
              : _InlineMediaPreview(
                  items: inlineMediaItems,
                  language: language,
                  previewAssetPath: entry.previewAssetPath,
                ),
        ],
        if (hasGallery ||
            (entry.previewAssetPath != null &&
                entry.previewAssetPath!.isNotEmpty &&
                !hasLiveWebFallbackCard) ||
            standaloneVideoItem != null) ...[
          SectionHeading(
            key: sectionAnchorKeys['preview'],
            title: language == PortfolioLanguage.en
                ? 'PROJECT PREVIEW'
                : 'PRATINJAU PROYEK',
            quietEditorial: quietEditorial,
          ),
          if (hasGallery)
            _ProjectPreviewGallery(
              key: ValueKey('project-gallery-${entry.slug}'),
              items: entry.previewItems,
              language: language,
            )
          else if (standaloneVideoItem != null && quietEditorial)
            _InlineMediaPreview(
              items: [standaloneVideoItem],
              language: language,
            )
          else
            FadeInSlide(
              delay: const Duration(milliseconds: 400),
              child: Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(
                    quietEditorial ? 2 : (editorial ? 3 : 14),
                  ),
                  border: quietEditorial
                      ? Border.all(color: quietTokens!.borderSubtle)
                      : null,
                ),
                clipBehavior: Clip.antiAlias,
                child: AspectRatio(
                  aspectRatio: 16 / 9,
                  child: Image.asset(
                    entry.previewAssetPath!,
                    fit: BoxFit.cover,
                    alignment: Alignment.topCenter,
                    width: double.infinity,
                    errorBuilder: (context, error, stackTrace) => Container(
                      color: theme.colorScheme.surfaceContainerHighest,
                      child: Center(
                        child: Text(
                          language == PortfolioLanguage.en
                              ? 'Image not found:\n${entry.previewAssetPath}'
                              : 'Gambar tidak ditemukan:\n${entry.previewAssetPath}',
                          textAlign: TextAlign.center,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
        ],
        if (entry.mediaItems.isNotEmpty) ...[
          SectionHeading(
            key: sectionAnchorKeys['media'],
            title: language == PortfolioLanguage.en
                ? 'MEDIA, DOCUMENTS AND LINKS'
                : 'MEDIA, DOKUMEN DAN LINK',
            quietEditorial: quietEditorial,
          ),
          _MediaGallery(
            items: entry.mediaItems,
            language: language,
            accent: accent,
            suppressNetworkImagePreview:
                hasScreenshot || entry.kind == PortfolioEntryKind.certification,
          ),
        ],
        if (entry.detailParagraphsFor(language).isNotEmpty) ...[
          SectionHeading(
            key: sectionAnchorKeys['overview'],
            title: language == PortfolioLanguage.en ? 'OVERVIEW' : 'RINGKASAN',
            quietEditorial: quietEditorial,
          ),
          for (final paragraph in entry.detailParagraphsFor(language))
            FadeInSlide(
              delay: const Duration(milliseconds: 500),
              child: Padding(
                padding: const EdgeInsets.only(bottom: MoruSpacing.md),
                child: Text(
                  paragraph,
                  textAlign: quietEditorial
                      ? TextAlign.start
                      : TextAlign.justify,
                  style: mutedStyle,
                ),
              ),
            ),
        ],
        if (entry.bulletsFor(language).isNotEmpty) ...[
          SectionHeading(
            key: sectionAnchorKeys['contributions'],
            title: language == PortfolioLanguage.en
                ? 'CONTRIBUTIONS AND NOTES'
                : 'KONTRIBUSI DAN CATATAN',
            quietEditorial: quietEditorial,
          ),
          for (int i = 0; i < entry.bulletsFor(language).length; i++)
            FadeInSlide(
              delay: Duration(milliseconds: 500 + i * 80),
              child: _BulletItem(
                text: entry.bulletsFor(language)[i],
                accent: accent,
                style: mutedStyle,
                icon: quietEditorial
                    ? QuietEditorialIcons.bullet
                    : Icons.arrow_right_rounded,
              ),
            ),
        ],
        if (SkillDirectory.groupsForEntry(entry, language)
            case final skillGroups when skillGroups.isNotEmpty) ...[
          SectionHeading(
            key: sectionAnchorKeys['skill-links'],
            title: language == PortfolioLanguage.en
                ? 'OFFICIAL LINKS'
                : 'TAUTAN RESMI',
            quietEditorial: quietEditorial,
          ),
          SkillLinksSection(groups: skillGroups, language: language),
        ],
        if (entry.outcomes.isNotEmpty) ...[
          SectionHeading(
            key: sectionAnchorKeys['outcomes'],
            title: language == PortfolioLanguage.en
                ? 'OUTCOMES'
                : 'HASIL / OUTCOMES',
            quietEditorial: quietEditorial,
          ),
          for (int i = 0; i < entry.outcomes.length; i++)
            FadeInSlide(
              delay: Duration(milliseconds: 500 + i * 80),
              child: _BulletItem(
                text: entry.outcomes[i],
                accent: accent,
                style: mutedStyle,
                icon: quietEditorial
                    ? QuietEditorialIcons.checkCircle
                    : Icons.check_circle_outline_rounded,
              ),
            ),
        ],
        if (entry.learnings.isNotEmpty) ...[
          SectionHeading(
            key: sectionAnchorKeys['learnings'],
            title: language == PortfolioLanguage.en
                ? 'LEARNINGS'
                : 'HAL YANG DIPELAJARI',
            quietEditorial: quietEditorial,
          ),
          for (int i = 0; i < entry.learnings.length; i++)
            FadeInSlide(
              delay: Duration(milliseconds: 500 + i * 80),
              child: _BulletItem(
                text: entry.learnings[i],
                accent: accent,
                style: mutedStyle,
                icon: quietEditorial
                    ? QuietEditorialIcons.idea
                    : Icons.lightbulb_outline_rounded,
              ),
            ),
        ],
        if (entry.tags.isNotEmpty) ...[
          SectionHeading(
            key: sectionAnchorKeys['related'],
            title: language == PortfolioLanguage.en
                ? 'RELATED SKILLS / TOOLS'
                : 'SKILL / TOOLS TERKAIT',
            quietEditorial: quietEditorial,
          ),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final tag in entry.tags)
                if (editorial)
                  Text(
                    '#${tag.replaceAll(' ', '')}',
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  )
                else
                  NeumorphicTag(label: tag),
            ],
          ),
        ],
      ],
    );
  }
}

class _BulletItem extends StatelessWidget {
  const _BulletItem({
    required this.text,
    required this.accent,
    this.style,
    this.icon = Icons.arrow_right_rounded,
  });
  final String text;
  final Color accent;
  final TextStyle? style;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(top: 2),
            child: Icon(icon, size: 18, color: accent),
          ),
          const SizedBox(width: 10),
          Expanded(child: Text(text, style: style)),
        ],
      ),
    );
  }
}

class _InlineMediaPreview extends StatefulWidget {
  const _InlineMediaPreview({
    required this.items,
    required this.language,
    this.previewAssetPath,
  });

  final List<PortfolioMediaItem> items;
  final PortfolioLanguage language;
  final String? previewAssetPath;

  @override
  State<_InlineMediaPreview> createState() => _InlineMediaPreviewState();
}

class _InlineMediaPreviewState extends State<_InlineMediaPreview> {
  String? _selectedKey;
  bool _forceWebsiteEmbed = false;
  bool _isMaximized = false;

  @override
  void initState() {
    super.initState();
    final options = _options;
    if (options.isNotEmpty) _selectedKey = options.first.key;
  }

  @override
  void didUpdateWidget(covariant _InlineMediaPreview oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.items == widget.items) return;
    final options = _options;
    if (!options.any((option) => option.key == _selectedKey)) {
      _selectedKey = options.isEmpty ? null : options.first.key;
    }
  }

  List<_InlinePreviewOption> get _options {
    final options = <_InlinePreviewOption>[];
    for (var index = 0; index < widget.items.length; index++) {
      final item = widget.items[index];
      final localImage =
          item.kind == PortfolioMediaKind.image &&
          !item.url.startsWith('http://') &&
          !item.url.startsWith('https://');
      if (localImage) {
        options.add(
          _InlinePreviewOption(
            item: item,
            info: null,
            localImage: true,
            score: 2,
            order: index,
          ),
        );
        continue;
      }

      final uri = item.uri;
      if (uri == null) continue;
      final info = LinkPreviewInfo.fromUri(
        uri,
        contentType: item.contentType,
        fileName: item.fileName,
        mediaKind: item.kind,
      );
      if (!info.canOpenExternally) continue;
      final hasFallbackPreview =
          widget.previewAssetPath != null &&
          widget.previewAssetPath!.isNotEmpty &&
          info.isWebsiteWithPreviewFallback;
      if (!info.canEmbed &&
          info.type == LinkPreviewType.website &&
          !hasFallbackPreview) {
        continue;
      }
      options.add(
        _InlinePreviewOption(
          item: item,
          info: info,
          localImage: false,
          score: _score(item, info),
          order: index,
        ),
      );
    }
    options.sort((a, b) {
      final byScore = a.score.compareTo(b.score);
      return byScore == 0 ? a.order.compareTo(b.order) : byScore;
    });
    return options;
  }

  int _score(PortfolioMediaItem item, LinkPreviewInfo info) {
    final title = item.title.toLowerCase();
    if (info.type == LinkPreviewType.figma ||
        info.type == LinkPreviewType.pdf ||
        info.type == LinkPreviewType.document) {
      return 0;
    }
    if (info.type == LinkPreviewType.website &&
        (title.contains('live') ||
            title.contains('open app') ||
            title.contains('web app') ||
            title.contains('demo'))) {
      return 0;
    }
    if (info.type == LinkPreviewType.website &&
        !info.sourceUri.host.toLowerCase().contains('github.com')) {
      return 1;
    }
    if (info.type == LinkPreviewType.image ||
        info.type == LinkPreviewType.video) {
      return 2;
    }
    return 3;
  }

  Future<void> _openSource(LinkPreviewInfo? info) async {
    if (info == null || !info.canOpenExternally) return;
    await launchUrl(info.sourceUri, mode: LaunchMode.externalApplication);
  }

  Future<void> _openMaximized(
    LinkPreviewInfo targetInfo,
    PortfolioMediaItem item,
  ) async {
    setState(() => _isMaximized = true);
    try {
      await showLinkPreview(
        context,
        info: targetInfo,
        title: item.title,
        language: widget.language,
        startWebsitePreview: true,
      );
    } finally {
      if (mounted) {
        setState(() => _isMaximized = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final options = _options;
    if (options.isEmpty) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 18),
        child: Text(
          widget.language == PortfolioLanguage.en
              ? 'A preview is not available for this project yet.'
              : 'Pratinjau untuk proyek ini belum tersedia.',
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
            color: QuietEditorialTokens.of(context).textMuted,
          ),
        ),
      );
    }

    final option = options.firstWhere(
      (candidate) => candidate.key == _selectedKey,
      orElse: () => options.first,
    );
    final info = option.info;
    final isEnglish = widget.language == PortfolioLanguage.en;
    final tokens = QuietEditorialTokens.of(context);
    final theme = Theme.of(context);

    return LayoutBuilder(
      builder: (context, constraints) {
        final isNarrow = constraints.maxWidth < 420;
        final isMobilePortrait = info?.type == LinkPreviewType.video;
        final isWidescreen =
            !isMobilePortrait &&
            (info?.type == LinkPreviewType.website ||
                info?.type == LinkPreviewType.figma);
        final height = switch (info?.type) {
          LinkPreviewType.pdf ||
          LinkPreviewType.document => isNarrow ? 360.0 : 430.0,
          LinkPreviewType.image ||
          LinkPreviewType.video => isNarrow ? 230.0 : 300.0,
          _ => isNarrow ? 250.0 : 320.0,
        };
        final useFallbackLauncher =
            info != null &&
            !info.canEmbed &&
            info.isWebsiteWithPreviewFallback &&
            widget.previewAssetPath != null &&
            widget.previewAssetPath!.isNotEmpty &&
            !_forceWebsiteEmbed;
        final activeEmbedInfo =
            info != null && !info.canEmbed && _forceWebsiteEmbed
            ? LinkPreviewInfo.fromUri(
                info.sourceUri,
                contentType: option.item.contentType,
                fileName: option.item.fileName,
                mediaKind: option.item.kind,
                allowBlockedHost: true,
              )
            : info;

        final previewContent =
            option.localImage || info?.type == LinkPreviewType.image
            ? _MediaImagePreview(
                item: option.item,
                language: widget.language,
                quietEditorial: true,
              )
            : useFallbackLauncher
            ? _BlockedWebsiteLiveCard(
                uri: info.sourceUri,
                title: option.item.title,
                screenshotPath: widget.previewAssetPath!,
                language: widget.language,
                onOpenWebsite: () => _openSource(info),
              )
            : activeEmbedInfo?.canEmbed == true
            ? _isMaximized
                  ? ColoredBox(
                      color: tokens.surface,
                      child: Center(
                        child: Padding(
                          padding: const EdgeInsets.all(24),
                          child: Text(
                            isEnglish
                                ? 'Preview opened in maximized view.'
                                : 'Pratinjau dibuka dalam mode perbesar.',
                            textAlign: TextAlign.center,
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: tokens.textMuted,
                            ),
                          ),
                        ),
                      ),
                    )
                  : PlatformLinkPreview(
                      info: activeEmbedInfo!,
                      label: option.item.title,
                      backgroundColor: tokens.surface,
                    )
            : ColoredBox(
                color: tokens.surface,
                child: Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Text(
                      isEnglish
                          ? 'This link cannot be embedded here.'
                          : 'Pratinjau link ini tidak dapat ditampilkan di sini.',
                      textAlign: TextAlign.center,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: tokens.textMuted,
                      ),
                    ),
                  ),
                ),
              );

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (options.length > 1)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Wrap(
                  spacing: 12,
                  runSpacing: 0,
                  children: [
                    for (final candidate in options)
                      TextButton(
                        key: ValueKey('inline-preview-${candidate.key}'),
                        onPressed: () => setState(() {
                          _selectedKey = candidate.key;
                          _forceWebsiteEmbed = false;
                        }),
                        style: ButtonStyle(
                          minimumSize: const WidgetStatePropertyAll(
                            Size(44, 44),
                          ),
                          padding: const WidgetStatePropertyAll(
                            EdgeInsets.symmetric(horizontal: 2),
                          ),
                          foregroundColor: WidgetStatePropertyAll(
                            candidate.key == option.key
                                ? tokens.textPrimary
                                : tokens.textMuted,
                          ),
                          overlayColor: const WidgetStatePropertyAll(
                            Colors.transparent,
                          ),
                        ),
                        child: Text(candidate.item.title),
                      ),
                  ],
                ),
              ),
            if (isMobilePortrait)
              Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 340),
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: tokens.surface,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                        color: tokens.borderSubtle,
                        width: 1.5,
                      ),
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: AspectRatio(
                        key: ValueKey(
                          info?.type == LinkPreviewType.video
                              ? 'inline-preview-video-9-16'
                              : 'inline-preview-aspect-9-16',
                        ),
                        aspectRatio: 9 / 16,
                        child: previewContent,
                      ),
                    ),
                  ),
                ),
              )
            else
              DecoratedBox(
                decoration: BoxDecoration(
                  color: tokens.surface,
                  borderRadius: BorderRadius.circular(2),
                  border: Border.all(color: tokens.borderSubtle),
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(2),
                  child: isWidescreen
                      ? AspectRatio(
                          key: const ValueKey('inline-preview-aspect-16-9'),
                          aspectRatio: 16 / 9,
                          child: previewContent,
                        )
                      : SizedBox(
                          width: double.infinity,
                          height: height,
                          child: previewContent,
                        ),
                ),
              ),
            if (info != null) ...[
              const SizedBox(height: 6),
              Wrap(
                spacing: 12,
                runSpacing: 4,
                crossAxisAlignment: WrapCrossAlignment.center,
                alignment: WrapAlignment.spaceBetween,
                children: [
                  Text(
                    useFallbackLauncher
                        ? (isEnglish
                              ? 'Host blocks framing; click preview to open.'
                              : 'Host membatasi embed; klik pratinjau untuk membuka.')
                        : activeEmbedInfo?.canEmbed == true
                        ? (isEnglish
                              ? 'If the preview is blank, this provider may block embedding.'
                              : 'Jika pratinjau kosong, penyedia mungkin membatasi embed.')
                        : (isEnglish
                              ? 'This link needs to open in a new tab.'
                              : 'Link ini perlu dibuka di tab baru.'),
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: tokens.textMuted,
                    ),
                  ),
                  Wrap(
                    spacing: 12,
                    runSpacing: 4,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      if (!info.canEmbed &&
                          info.isWebsiteWithPreviewFallback &&
                          widget.previewAssetPath != null)
                        TextButton(
                          key: const ValueKey('inline-preview-try-embed'),
                          onPressed: () => setState(
                            () => _forceWebsiteEmbed = !_forceWebsiteEmbed,
                          ),
                          style: QuietEditorialTheme.textLinkStyle(context),
                          child: Text(
                            _forceWebsiteEmbed
                                ? (isEnglish
                                      ? 'Show snapshot'
                                      : 'Tampilkan cuplikan')
                                : (isEnglish ? 'Try embed' : 'Coba embed'),
                          ),
                        ),
                      if (activeEmbedInfo?.canEmbed == true)
                        TextButton.icon(
                          key: const ValueKey('inline-preview-maximize'),
                          onPressed: () =>
                              _openMaximized(activeEmbedInfo!, option.item),
                          style: QuietEditorialTheme.textLinkStyle(context),
                          icon: const Icon(
                            QuietEditorialIcons.maximize,
                            size: 14,
                          ),
                          label: Text(isEnglish ? 'Maximize' : 'Perbesar'),
                        ),
                      if (info.canOpenExternally)
                        TextButton.icon(
                          key: const ValueKey('inline-preview-open-original'),
                          onPressed: () => _openSource(info),
                          style: QuietEditorialTheme.textLinkStyle(context),
                          icon: const Icon(
                            QuietEditorialIcons.externalLink,
                            size: 14,
                          ),
                          label: Text(
                            isEnglish ? 'Open original' : 'Buka sumber',
                          ),
                        ),
                    ],
                  ),
                ],
              ),
            ],
          ],
        );
      },
    );
  }
}

class _InlinePreviewOption {
  const _InlinePreviewOption({
    required this.item,
    required this.info,
    required this.localImage,
    required this.score,
    required this.order,
  });

  final PortfolioMediaItem item;
  final LinkPreviewInfo? info;
  final bool localImage;
  final int score;
  final int order;

  String get key => '${item.kind.name}:${item.url}:${item.title}';
}

class _BlockedWebsiteLiveCard extends StatelessWidget {
  const _BlockedWebsiteLiveCard({
    required this.uri,
    required this.title,
    required this.screenshotPath,
    required this.language,
    required this.onOpenWebsite,
  });

  final Uri uri;
  final String title;
  final String screenshotPath;
  final PortfolioLanguage language;
  final VoidCallback onOpenWebsite;

  @override
  Widget build(BuildContext context) {
    final tokens = QuietEditorialTokens.of(context);
    final theme = Theme.of(context);
    final isEnglish = language == PortfolioLanguage.en;
    final hostLabel = uri.host.isEmpty ? uri.toString() : uri.host;

    return Semantics(
      button: true,
      link: true,
      label: '$title (${uri.toString()})',
      child: MouseRegion(
        cursor: SystemMouseCursors.click,
        child: InkWell(
          key: const ValueKey('blocked-website-live-card'),
          onTap: onOpenWebsite,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 7,
                ),
                decoration: BoxDecoration(
                  color: tokens.surface,
                  border: Border(
                    bottom: BorderSide(color: tokens.borderSubtle),
                  ),
                ),
                child: Row(
                  children: [
                    Icon(
                      QuietEditorialIcons.link,
                      size: 13,
                      color: tokens.textMuted,
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        hostLabel,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: tokens.textPrimary,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      isEnglish ? 'Open app' : 'Buka web',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: tokens.textMuted,
                      ),
                    ),
                    const SizedBox(width: 4),
                    Icon(
                      QuietEditorialIcons.externalLink,
                      size: 12,
                      color: tokens.textMuted,
                    ),
                  ],
                ),
              ),
              Expanded(
                child: Image.asset(
                  screenshotPath,
                  fit: BoxFit.cover,
                  alignment: Alignment.topCenter,
                  width: double.infinity,
                  errorBuilder: (context, error, stackTrace) => Center(
                    child: Text(
                      isEnglish
                          ? 'Open $hostLabel in a new tab.'
                          : 'Buka $hostLabel di tab baru.',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: tokens.textMuted,
                      ),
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

class _CertificationPreviewGroups extends StatelessWidget {
  const _CertificationPreviewGroups({
    required this.items,
    required this.language,
  });

  final List<PortfolioMediaItem> items;
  final PortfolioLanguage language;

  bool get _isEnglish => language == PortfolioLanguage.en;

  LinkPreviewInfo? _previewFor(PortfolioMediaItem item) {
    final uri = item.uri;
    if (uri == null) return null;
    final info = LinkPreviewInfo.fromUri(
      uri,
      contentType: item.contentType,
      fileName: item.fileName,
      mediaKind: item.kind,
    );
    return info.canEmbed ? info : null;
  }

  List<Widget> _buildStackedTiles(
    List<(PortfolioMediaItem, LinkPreviewInfo)> entries,
    Color dividerColor,
    double height,
  ) {
    return [
      for (var i = 0; i < entries.length; i++) ...[
        if (i > 0) ...[
          const SizedBox(height: 20),
          Divider(height: 1, thickness: 1, color: dividerColor),
          const SizedBox(height: 20),
        ],
        _CertificatePreviewTile(
          item: entries[i].$1,
          info: entries[i].$2,
          height: height,
          language: language,
          onOpenExternal: () => _openUrl(entries[i].$1.url),
        ),
      ],
    ];
  }

  Future<void> _openUrl(String rawUrl) async {
    final uri = Uri.tryParse(rawUrl);
    if (uri == null) return;
    await launchUrl(uri, mode: LaunchMode.externalApplication);
  }

  @override
  Widget build(BuildContext context) {
    final tokens = QuietEditorialTokens.of(context);
    final theme = Theme.of(context);

    final bnspItems = <(PortfolioMediaItem, LinkPreviewInfo)>[];
    final ibmCertificates = <(PortfolioMediaItem, LinkPreviewInfo)>[];
    final ibmCredentials = <(PortfolioMediaItem, LinkPreviewInfo)>[];
    final otherItems = <(PortfolioMediaItem, LinkPreviewInfo)>[];
    PortfolioMediaItem? ibmFolderItem;

    for (final item in items) {
      final lowerTitle = item.title.toLowerCase();
      if (item.kind == PortfolioMediaKind.link && lowerTitle.contains('ibm')) {
        ibmFolderItem ??= item;
        continue;
      }
      final info = _previewFor(item);
      if (info == null) continue;
      if (lowerTitle.contains('bnsp')) {
        bnspItems.add((item, info));
      } else if (lowerTitle.contains('ibm') ||
          lowerTitle.contains('hacktiv8')) {
        if (item.kind == PortfolioMediaKind.image) {
          ibmCredentials.add((item, info));
        } else {
          ibmCertificates.add((item, info));
        }
      } else {
        otherItems.add((item, info));
      }
    }

    if (bnspItems.isEmpty &&
        ibmCertificates.isEmpty &&
        ibmCredentials.isEmpty &&
        otherItems.isEmpty) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 18),
        child: Text(
          _isEnglish
              ? 'No certificate previews are available yet.'
              : 'Pratinjau sertifikat belum tersedia.',
          style: theme.textTheme.bodySmall?.copyWith(color: tokens.textMuted),
        ),
      );
    }

    final hasIbmSection =
        ibmCertificates.isNotEmpty || ibmCredentials.isNotEmpty;
    final folderUrl = ibmFolderItem?.url;

    return LayoutBuilder(
      builder: (context, constraints) {
        final isNarrow = constraints.maxWidth < 420;
        final textScale = MediaQuery.textScalerOf(context).scale(1.0);
        final twoColCredentials =
            constraints.maxWidth >= 480 && textScale <= 1.3;
        final bnspHeight = isNarrow ? 340.0 : 430.0;
        final ibmCertificateHeight = isNarrow ? 290.0 : 380.0;
        final badgeHeight = isNarrow ? 250.0 : 265.0;

        return Column(
          key: const ValueKey('certification-preview-groups'),
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (bnspItems.isNotEmpty) ...[
              _CertificationIssuerHeader(
                key: const ValueKey('certification-issuer-bnsp'),
                title: 'BNSP',
                subtitle: _isEnglish
                    ? '${bnspItems.length} competency certificate'
                    : '${bnspItems.length} sertifikat kompetensi',
              ),
              const SizedBox(height: 12),
              ..._buildStackedTiles(bnspItems, tokens.borderSubtle, bnspHeight),
            ],
            if (bnspItems.isNotEmpty && hasIbmSection) ...[
              const SizedBox(height: 28),
              Divider(
                key: const ValueKey('certification-issuer-divider'),
                height: 1,
                thickness: 1,
                color: tokens.borderSubtle,
              ),
              const SizedBox(height: 24),
            ],
            if (hasIbmSection) ...[
              _CertificationIssuerHeader(
                key: const ValueKey('certification-issuer-ibm'),
                title: 'IBM SkillsBuild & Hacktiv8',
                subtitle: _isEnglish
                    ? '${ibmCertificates.length} certificates · ${ibmCredentials.length} badges'
                    : '${ibmCertificates.length} sertifikat · ${ibmCredentials.length} lencana & milestone',
                actionLabel: folderUrl == null
                    ? null
                    : (_isEnglish ? 'Open folder' : 'Buka folder'),
                onAction: folderUrl == null ? null : () => _openUrl(folderUrl),
              ),
              const SizedBox(height: 16),
              ..._buildStackedTiles(
                ibmCertificates,
                tokens.borderSubtle,
                ibmCertificateHeight,
              ),
              if (ibmCertificates.isNotEmpty && ibmCredentials.isNotEmpty) ...[
                const SizedBox(height: 24),
                Divider(height: 1, thickness: 1, color: tokens.borderSubtle),
                const SizedBox(height: 20),
              ],
              if (ibmCredentials.isNotEmpty) ...[
                Text(
                  _isEnglish
                      ? 'Badges & Hacktiv8 milestone'
                      : 'Lencana & milestone Hacktiv8',
                  style: QuietEditorialTheme.withWeight(
                    theme.textTheme.titleSmall?.copyWith(
                      color: tokens.textSecondary,
                    ),
                    FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 16,
                  runSpacing: 20,
                  children: [
                    for (final pair in ibmCredentials)
                      SizedBox(
                        width: twoColCredentials
                            ? (constraints.maxWidth - 16) / 2
                            : constraints.maxWidth,
                        child: _CertificatePreviewTile(
                          item: pair.$1,
                          info: pair.$2,
                          height: badgeHeight,
                          language: language,
                          compact: twoColCredentials,
                          onOpenExternal: () => _openUrl(pair.$1.url),
                        ),
                      ),
                  ],
                ),
              ],
            ],
            if (otherItems.isNotEmpty) ...[
              const SizedBox(height: 24),
              Divider(height: 1, thickness: 1, color: tokens.borderSubtle),
              const SizedBox(height: 20),
              ..._buildStackedTiles(
                otherItems,
                tokens.borderSubtle,
                ibmCertificateHeight,
              ),
            ],
          ],
        );
      },
    );
  }
}

class _CertificationIssuerHeader extends StatelessWidget {
  const _CertificationIssuerHeader({
    super.key,
    required this.title,
    required this.subtitle,
    this.actionLabel,
    this.onAction,
  });

  final String title;
  final String subtitle;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final tokens = QuietEditorialTokens.of(context);
    final theme = Theme.of(context);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: QuietEditorialTheme.withWeight(
                  theme.textTheme.titleMedium?.copyWith(
                    color: tokens.textPrimary,
                    fontSize: 15,
                  ),
                  FontWeight.w500,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                subtitle,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: tokens.textMuted,
                ),
              ),
            ],
          ),
        ),
        if (actionLabel != null && onAction != null)
          TextButton.icon(
            onPressed: onAction,
            style: QuietEditorialTheme.textLinkStyle(context),
            icon: const Icon(QuietEditorialIcons.externalLink, size: 13),
            label: Text(actionLabel!),
          ),
      ],
    );
  }
}

class _CertificatePreviewTile extends StatelessWidget {
  const _CertificatePreviewTile({
    required this.item,
    required this.info,
    required this.height,
    required this.language,
    required this.onOpenExternal,
    this.compact = false,
  });

  final PortfolioMediaItem item;
  final LinkPreviewInfo info;
  final double height;
  final PortfolioLanguage language;
  final VoidCallback onOpenExternal;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final tokens = QuietEditorialTokens.of(context);
    final theme = Theme.of(context);
    final isEnglish = language == PortfolioLanguage.en;
    final openLabel = isEnglish ? 'Open' : 'Buka';
    final compactHeaderMinHeight = compact
        ? 38.0 * MediaQuery.textScalerOf(context).scale(1.0)
        : 0.0;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ConstrainedBox(
          constraints: BoxConstraints(minHeight: compactHeaderMinHeight),
          child: Row(
            crossAxisAlignment: compact
                ? CrossAxisAlignment.start
                : CrossAxisAlignment.center,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item.title,
                      maxLines: compact ? 2 : 3,
                      overflow: TextOverflow.ellipsis,
                      style: QuietEditorialTheme.withWeight(
                        theme.textTheme.titleSmall?.copyWith(
                          color: tokens.textPrimary,
                        ),
                        FontWeight.w500,
                      ),
                    ),
                    if (!compact &&
                        item.description != null &&
                        item.description!.trim().isNotEmpty) ...[
                      const SizedBox(height: 2),
                      Text(
                        item.description!,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: tokens.textMuted,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(width: 8),
              TextButton.icon(
                onPressed: onOpenExternal,
                style: QuietEditorialTheme.textLinkStyle(context),
                icon: const Icon(QuietEditorialIcons.externalLink, size: 13),
                label: Text(openLabel),
              ),
            ],
          ),
        ),
        const SizedBox(height: 8),
        DecoratedBox(
          decoration: BoxDecoration(
            color: tokens.surface,
            borderRadius: BorderRadius.circular(2),
            border: Border.all(color: tokens.borderSubtle),
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(2),
            child: SizedBox(
              width: double.infinity,
              height: height,
              child: PlatformLinkPreview(
                info: info,
                label: item.title,
                backgroundColor: tokens.surface,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _MediaGallery extends StatelessWidget {
  const _MediaGallery({
    required this.items,
    required this.language,
    required this.accent,
    this.suppressNetworkImagePreview = false,
  });

  final List<PortfolioMediaItem> items;
  final PortfolioLanguage language;
  final Color accent;
  final bool suppressNetworkImagePreview;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final isNarrow = constraints.maxWidth < MoruBreakpoint.medium;
        final fullWidth = isNarrow || items.length == 1;
        final theme = Theme.of(context);
        final quietEditorial = theme.extension<QuietEditorialTokens>() != null;
        final editorial =
            quietEditorial || theme.extension<EditorialStyle>() != null;
        return Wrap(
          spacing: MoruSpacing.md,
          runSpacing: MoruSpacing.md,
          children: [
            for (final item in items)
              SizedBox(
                width: fullWidth
                    ? constraints.maxWidth
                    : (constraints.maxWidth - MoruSpacing.md) / 2,
                child: _MediaCard(
                  item: item,
                  language: language,
                  accent: accent,
                  editorial: editorial,
                  quietEditorial: quietEditorial,
                  suppressNetworkImagePreview: suppressNetworkImagePreview,
                ),
              ),
          ],
        );
      },
    );
  }
}

class _MediaCard extends StatefulWidget {
  const _MediaCard({
    required this.item,
    required this.language,
    required this.accent,
    required this.editorial,
    required this.quietEditorial,
    this.suppressNetworkImagePreview = false,
  });

  final PortfolioMediaItem item;
  final PortfolioLanguage language;
  final Color accent;
  final bool editorial;
  final bool quietEditorial;
  final bool suppressNetworkImagePreview;

  @override
  State<_MediaCard> createState() => _MediaCardState();
}

class _MediaCardState extends State<_MediaCard> {
  bool _hovered = false;
  bool _focused = false;

  Future<void> _open() async {
    final uri = widget.item.uri;
    if (uri == null) return;
    final preview = LinkPreviewInfo.fromUri(
      uri,
      contentType: widget.item.contentType,
      fileName: widget.item.fileName,
      mediaKind: widget.item.kind,
    );
    if (preview.type == LinkPreviewType.external) {
      if (preview.canOpenExternally) {
        await launchUrl(uri, mode: LaunchMode.platformDefault);
      }
      return;
    }
    if (!mounted) return;
    await showLinkPreview(
      context,
      info: preview,
      title: widget.item.title,
      language: widget.language,
      startWebsitePreview: preview.canEmbed,
    );
  }

  bool get _isImage => widget.item.kind == PortfolioMediaKind.image;

  bool get _shouldShowThumbnail {
    if (!_isImage) return false;
    if (widget.quietEditorial &&
        widget.suppressNetworkImagePreview &&
        (widget.item.url.startsWith('http://') ||
            widget.item.url.startsWith('https://'))) {
      return false;
    }
    return true;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final quietTokens = theme.extension<QuietEditorialTokens>();
    final emphasized = _hovered || _focused;

    return MouseRegion(
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      cursor: SystemMouseCursors.click,
      child: InkWell(
        onTap: _open,
        onFocusChange: (focused) => setState(() => _focused = focused),
        focusColor: Colors.transparent,
        hoverColor: Colors.transparent,
        splashColor: Colors.transparent,
        borderRadius: BorderRadius.circular(
          widget.editorial ? 0 : MoruRadius.control,
        ),
        child: AnimatedContainer(
          duration: MediaQuery.disableAnimationsOf(context)
              ? Duration.zero
              : MoruMotion.base,
          curve: MoruMotion.standard,
          decoration: widget.editorial
              ? widget.quietEditorial
                    ? BoxDecoration(
                        color: Colors.transparent,
                        borderRadius: BorderRadius.circular(_focused ? 3 : 0),
                        border: _focused && quietTokens != null
                            ? Border.all(color: quietTokens.focus, width: 1.5)
                            : Border(
                                bottom: BorderSide(color: theme.dividerColor),
                              ),
                      )
                    : BoxDecoration(
                        color: _hovered
                            ? widget.accent.withValues(alpha: .06)
                            : Colors.transparent,
                        border: Border(
                          top: BorderSide(color: theme.dividerColor),
                          bottom: BorderSide(color: theme.dividerColor),
                        ),
                      )
              : NeumorphicTokens.decoration(
                  context,
                  radius: MoruRadius.control,
                  depth: _hovered ? 7 : 4,
                  color: _hovered
                      ? Color.lerp(
                          theme.scaffoldBackgroundColor,
                          widget.accent,
                          0.08,
                        )
                      : theme.scaffoldBackgroundColor,
                ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (_shouldShowThumbnail)
                _MediaImagePreview(
                  item: widget.item,
                  language: widget.language,
                  quietEditorial: widget.quietEditorial,
                ),
              Padding(
                padding: widget.editorial
                    ? EdgeInsets.symmetric(
                        vertical: widget.quietEditorial ? 10 : 12,
                      )
                    : const EdgeInsets.all(MoruSpacing.lg),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (!widget.editorial) ...[
                      Container(
                        width: MoruControlSize.compact,
                        height: MoruControlSize.compact,
                        decoration: BoxDecoration(
                          color: MoruTokens.colorsFor(
                            theme.brightness,
                          ).brandSoft,
                          borderRadius: BorderRadius.circular(
                            MoruRadius.control,
                          ),
                        ),
                        child: Icon(
                          _mediaKindIcon(widget.item.kind),
                          color: widget.accent,
                          size: 20,
                        ),
                      ),
                      const SizedBox(width: MoruSpacing.md),
                    ],
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            widget.item.kind.labelFor(widget.language),
                            style: theme.textTheme.labelSmall?.copyWith(
                              color: widget.quietEditorial
                                  ? quietTokens!.textMuted
                                  : widget.accent,
                            ),
                          ),
                          const SizedBox(height: 3),
                          AnimatedDefaultTextStyle(
                            duration: MediaQuery.disableAnimationsOf(context)
                                ? Duration.zero
                                : const Duration(milliseconds: 140),
                            style:
                                (widget.quietEditorial
                                        ? QuietEditorialTheme.withWeight(
                                            theme.textTheme.bodyMedium,
                                            FontWeight.w400,
                                          )!
                                        : theme.textTheme.titleMedium!.copyWith(
                                            fontWeight: FontWeight.w400,
                                          ))
                                    .copyWith(
                                      color: widget.quietEditorial
                                          ? emphasized
                                                ? quietTokens!.textPrimary
                                                : quietTokens!.textSecondary
                                          : theme.colorScheme.onSurface,
                                      fontWeight: FontWeight.w400,
                                      decoration:
                                          widget.quietEditorial && emphasized
                                          ? TextDecoration.underline
                                          : TextDecoration.none,
                                      decorationThickness: 0.55,
                                      decorationColor: quietTokens?.textPrimary,
                                    ),
                            child: Text(
                              widget.item.title,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          if (widget.item.description != null) ...[
                            const SizedBox(height: 6),
                            Text(
                              widget.item.description!,
                              maxLines: 3,
                              overflow: TextOverflow.ellipsis,
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: widget.quietEditorial
                                    ? quietTokens!.textSecondary
                                    : theme.colorScheme.onSurfaceVariant,
                                height: 1.4,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                    Icon(
                      widget.quietEditorial
                          ? QuietEditorialIcons.externalLink
                          : Icons.open_in_new_rounded,
                      color: widget.quietEditorial
                          ? emphasized
                                ? quietTokens!.textPrimary
                                : quietTokens!.textMuted
                          : _hovered
                          ? widget.accent
                          : theme.colorScheme.onSurfaceVariant,
                      size: widget.quietEditorial ? 14 : 18,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _MediaImagePreview extends StatelessWidget {
  const _MediaImagePreview({
    required this.item,
    required this.language,
    required this.quietEditorial,
  });

  final PortfolioMediaItem item;
  final PortfolioLanguage language;
  final bool quietEditorial;

  @override
  Widget build(BuildContext context) {
    final isNetwork =
        item.url.startsWith('http://') || item.url.startsWith('https://');
    final theme = Theme.of(context);
    Widget errorFallback(
      BuildContext context,
      Object error,
      StackTrace? stack,
    ) => _BrokenMediaPreview(
      theme: theme,
      language: language,
      quietEditorial: quietEditorial,
    );
    final image = isNetwork
        ? Image.network(
            item.url,
            fit: BoxFit.cover,
            width: double.infinity,
            errorBuilder: errorFallback,
          )
        : Image.asset(
            item.url,
            fit: BoxFit.cover,
            width: double.infinity,
            errorBuilder: errorFallback,
          );

    return ClipRRect(
      borderRadius: quietEditorial
          ? BorderRadius.zero
          : const BorderRadius.vertical(
              top: Radius.circular(MoruRadius.control),
            ),
      child: AspectRatio(aspectRatio: 16 / 9, child: image),
    );
  }
}

class _BrokenMediaPreview extends StatelessWidget {
  const _BrokenMediaPreview({
    required this.theme,
    required this.language,
    required this.quietEditorial,
  });

  final ThemeData theme;
  final PortfolioLanguage language;
  final bool quietEditorial;

  @override
  Widget build(BuildContext context) {
    final quietTokens = theme.extension<QuietEditorialTokens>();
    if (quietEditorial && quietTokens != null) {
      return Container(
        color: quietTokens.canvas,
        alignment: Alignment.center,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              QuietEditorialIcons.image,
              size: 18,
              color: quietTokens.textMuted,
            ),
            const SizedBox(height: 6),
            Text(
              language == PortfolioLanguage.en
                  ? 'Preview unavailable'
                  : 'Pratinjau tidak tersedia',
              style: theme.textTheme.bodySmall?.copyWith(
                color: quietTokens.textMuted,
              ),
            ),
          ],
        ),
      );
    }
    return Container(
      color: theme.colorScheme.surfaceContainerHighest,
      alignment: Alignment.center,
      child: Icon(
        Icons.broken_image_outlined,
        color: theme.colorScheme.onSurfaceVariant,
      ),
    );
  }
}

IconData _mediaKindIcon(PortfolioMediaKind kind) {
  return switch (kind) {
    PortfolioMediaKind.image => Icons.image_outlined,
    PortfolioMediaKind.video => Icons.play_circle_outline_rounded,
    PortfolioMediaKind.document => Icons.description_outlined,
    PortfolioMediaKind.link => Icons.link_rounded,
  };
}

class _MetadataLine extends StatelessWidget {
  const _MetadataLine({
    required this.entry,
    required this.language,
    required this.accent,
  });
  final PortfolioEntry entry;
  final PortfolioLanguage language;
  final Color accent;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final quietEditorial = theme.extension<QuietEditorialTokens>() != null;
    final parts = [
      if (entry.subtitleFor(language) != null) entry.subtitleFor(language)!,
      if (entry.period != null) entry.period!,
      if (entry.location != null) entry.location!,
      if (entry.kind == PortfolioEntryKind.project) ...entry.categories,
    ];
    if (parts.isEmpty) return const SizedBox.shrink();

    return Wrap(
      spacing: 8,
      runSpacing: 6,
      children: [
        for (int i = 0; i < parts.length; i++) ...[
          if (i > 0)
            Text(
              '·',
              style: quietEditorial
                  ? QuietEditorialTheme.withWeight(
                      theme.textTheme.bodySmall?.copyWith(
                        color: accent.withValues(alpha: 0.5),
                      ),
                      FontWeight.w400,
                    )
                  : TextStyle(
                      color: accent.withValues(alpha: 0.5),
                      fontWeight: FontWeight.bold,
                    ),
            ),
          Text(
            parts[i],
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
              fontStyle: FontStyle.italic,
            ),
          ),
        ],
      ],
    );
  }
}

/// Big stage + horizontal thumbnail strip gallery for the PROJECT PREVIEW
/// section. Image items use bundled asset paths; video items use absolute
/// https URLs (classified by [LinkPreviewInfo]) and render through
/// [PlatformLinkPreview] only for the active item.
class _ProjectPreviewGallery extends StatefulWidget {
  const _ProjectPreviewGallery({
    super.key,
    required this.items,
    required this.language,
  });

  final List<PortfolioMediaItem> items;
  final PortfolioLanguage language;

  @override
  State<_ProjectPreviewGallery> createState() => _ProjectPreviewGalleryState();
}

class _PreviousGalleryItemIntent extends Intent {
  const _PreviousGalleryItemIntent();
}

class _NextGalleryItemIntent extends Intent {
  const _NextGalleryItemIntent();
}

class _ProjectPreviewGalleryState extends State<_ProjectPreviewGallery> {
  int _index = 0;
  final ScrollController _thumbScrollController = ScrollController();
  static const double _thumbWidth = 128;
  static const double _thumbSpacing = 8;

  @override
  void didUpdateWidget(covariant _ProjectPreviewGallery oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (_index >= widget.items.length) {
      _index = widget.items.isEmpty ? 0 : widget.items.length - 1;
    }
  }

  @override
  void dispose() {
    _thumbScrollController.dispose();
    super.dispose();
  }

  bool get _isEnglish => widget.language == PortfolioLanguage.en;

  void _goTo(int index) {
    if (widget.items.isEmpty) return;
    final next =
        ((index % widget.items.length) + widget.items.length) %
        widget.items.length;
    setState(() => _index = next);
    _scrollThumbIntoView(next);
  }

  void _scrollThumbIntoView(int index) {
    if (!_thumbScrollController.hasClients) return;
    final disableAnimations =
        MediaQuery.maybeOf(context)?.disableAnimations ?? false;
    final itemExtent = _thumbWidth + _thumbSpacing;
    final target =
        (index * itemExtent) -
        (_thumbScrollController.position.viewportDimension / 2) +
        (_thumbWidth / 2);
    final clamped = target.clamp(
      _thumbScrollController.position.minScrollExtent,
      _thumbScrollController.position.maxScrollExtent,
    );
    if (disableAnimations) {
      _thumbScrollController.jumpTo(clamped);
    } else {
      _thumbScrollController.animateTo(
        clamped,
        duration: const Duration(milliseconds: 250),
        curve: Curves.easeOut,
      );
    }
  }

  String _itemLabel(PortfolioMediaItem item) {
    final title = item.title.trim();
    if (title.isNotEmpty) return title;
    final segment = item.url.split('/').last;
    return segment.isEmpty ? item.url : segment;
  }

  Widget _stageContent(
    BuildContext context,
    PortfolioMediaItem item,
    QuietEditorialTokens tokens,
  ) {
    if (item.kind == PortfolioMediaKind.video) {
      final uri = item.uri;
      final info = uri == null
          ? null
          : LinkPreviewInfo.fromUri(
              uri,
              contentType: item.contentType,
              fileName: item.fileName,
              mediaKind: item.kind,
            );
      if (info != null && info.canEmbed) {
        return ClipRRect(
          borderRadius: BorderRadius.circular(2),
          child: PlatformLinkPreview(
            info: info,
            label: _itemLabel(item),
            backgroundColor: tokens.surface,
          ),
        );
      }
      return _galleryError(context, item, tokens);
    }

    final isNetwork =
        item.url.startsWith('http://') || item.url.startsWith('https://');
    final image = isNetwork
        ? Image.network(
            item.url,
            fit: BoxFit.contain,
            width: double.infinity,
            height: double.infinity,
            errorBuilder: (context, error, stackTrace) =>
                _galleryError(context, item, tokens),
          )
        : Image.asset(
            item.url,
            fit: BoxFit.contain,
            width: double.infinity,
            height: double.infinity,
            errorBuilder: (context, error, stackTrace) =>
                _galleryError(context, item, tokens),
          );
    return image;
  }

  Widget _galleryError(
    BuildContext context,
    PortfolioMediaItem item,
    QuietEditorialTokens tokens,
  ) {
    return ColoredBox(
      color: tokens.surface,
      child: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Text(
            _isEnglish
                ? 'Image not found:\n${item.url}'
                : 'Gambar tidak ditemukan:\n${item.url}',
            textAlign: TextAlign.center,
            style: Theme.of(
              context,
            ).textTheme.bodySmall?.copyWith(color: tokens.textMuted),
          ),
        ),
      ),
    );
  }

  Widget _thumbImage(PortfolioMediaItem item, QuietEditorialTokens tokens) {
    final isNetwork =
        item.url.startsWith('http://') || item.url.startsWith('https://');
    final image = isNetwork
        ? Image.network(
            item.url,
            fit: BoxFit.cover,
            width: double.infinity,
            height: double.infinity,
            errorBuilder: (context, error, stackTrace) => ColoredBox(
              color: tokens.surface,
              child: const Center(
                child: Icon(Icons.broken_image_outlined, size: 18),
              ),
            ),
          )
        : Image.asset(
            item.url,
            fit: BoxFit.cover,
            width: double.infinity,
            height: double.infinity,
            errorBuilder: (context, error, stackTrace) => ColoredBox(
              color: tokens.surface,
              child: const Center(
                child: Icon(Icons.broken_image_outlined, size: 18),
              ),
            ),
          );
    return image;
  }

  Widget _videoThumb(String posterUrl, QuietEditorialTokens tokens) {
    final isNetwork =
        posterUrl.startsWith('http://') || posterUrl.startsWith('https://');
    return isNetwork
        ? Image.network(
            posterUrl,
            fit: BoxFit.cover,
            width: double.infinity,
            height: double.infinity,
            errorBuilder: (context, error, stackTrace) => ColoredBox(
              color: tokens.surface,
              child: const Center(
                child: Icon(Icons.videocam_outlined, size: 18),
              ),
            ),
          )
        : Image.asset(
            posterUrl,
            fit: BoxFit.cover,
            width: double.infinity,
            height: double.infinity,
            errorBuilder: (context, error, stackTrace) => ColoredBox(
              color: tokens.surface,
              child: const Center(
                child: Icon(Icons.videocam_outlined, size: 18),
              ),
            ),
          );
  }

  @override
  Widget build(BuildContext context) {
    final items = widget.items;
    if (items.isEmpty) return const SizedBox.shrink();
    final tokens = QuietEditorialTokens.of(context);
    final theme = Theme.of(context);
    final index = _index.clamp(0, items.length - 1);
    final active = items[index];
    final hasMultiple = items.length > 1;

    final stage = Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(2),
        border: Border.all(color: tokens.borderSubtle),
        color: tokens.surface,
      ),
      clipBehavior: Clip.antiAlias,
      child: AspectRatio(
        key: const ValueKey('project-gallery-stage'),
        aspectRatio: 16 / 9,
        child: Stack(
          fit: StackFit.expand,
          children: [
            GestureDetector(
              onHorizontalDragEnd: hasMultiple
                  ? (details) {
                      if (details.primaryVelocity != null &&
                          details.primaryVelocity! < -200) {
                        _goTo(index + 1);
                      } else if (details.primaryVelocity != null &&
                          details.primaryVelocity! > 200) {
                        _goTo(index - 1);
                      }
                    }
                  : null,
              child: _stageContent(context, active, tokens),
            ),
            if (hasMultiple)
              Positioned(
                left: 8,
                top: 0,
                bottom: 0,
                child: Center(
                  child: _GalleryArrowButton(
                    key: const ValueKey('project-gallery-prev'),
                    icon: Icons.chevron_left,
                    tooltip: _isEnglish ? 'Previous' : 'Sebelumnya',
                    onPressed: () => _goTo(index - 1),
                    tokens: tokens,
                  ),
                ),
              ),
            if (hasMultiple)
              Positioned(
                right: 8,
                top: 0,
                bottom: 0,
                child: Center(
                  child: _GalleryArrowButton(
                    key: const ValueKey('project-gallery-next'),
                    icon: Icons.chevron_right,
                    tooltip: _isEnglish ? 'Next' : 'Berikutnya',
                    onPressed: () => _goTo(index + 1),
                    tokens: tokens,
                  ),
                ),
              ),
          ],
        ),
      ),
    );

    return FocusableActionDetector(
      shortcuts: const {
        SingleActivator(LogicalKeyboardKey.arrowLeft):
            _PreviousGalleryItemIntent(),
        SingleActivator(LogicalKeyboardKey.arrowRight):
            _NextGalleryItemIntent(),
      },
      actions: {
        _PreviousGalleryItemIntent: CallbackAction<_PreviousGalleryItemIntent>(
          onInvoke: (_) {
            _goTo(index - 1);
            return null;
          },
        ),
        _NextGalleryItemIntent: CallbackAction<_NextGalleryItemIntent>(
          onInvoke: (_) {
            _goTo(index + 1);
            return null;
          },
        ),
      },
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          stage,
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: Semantics(
                  label: _itemLabel(active),
                  child: Text(
                    _itemLabel(active),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: tokens.textSecondary,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Text(
                '${index + 1} / ${items.length}',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: tokens.textMuted,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
            ],
          ),
          if (hasMultiple) ...[
            const SizedBox(height: 10),
            SizedBox(
              height: 76,
              child: ListView.separated(
                controller: _thumbScrollController,
                scrollDirection: Axis.horizontal,
                itemCount: items.length,
                separatorBuilder: (context, _) =>
                    const SizedBox(width: _thumbSpacing),
                itemBuilder: (context, thumbIndex) {
                  final item = items[thumbIndex];
                  final isActive = thumbIndex == index;
                  final isVideo = item.kind == PortfolioMediaKind.video;
                  final poster = item.description;
                  final label = _itemLabel(item);
                  final thumbChild = isVideo
                      ? (poster != null && poster.trim().isNotEmpty
                            ? _videoThumb(poster, tokens)
                            : ColoredBox(
                                color: tokens.surface,
                                child: const Center(
                                  child: Icon(
                                    Icons.play_circle_outline,
                                    size: 28,
                                  ),
                                ),
                              ))
                      : _thumbImage(item, tokens);
                  return Semantics(
                    button: true,
                    selected: isActive,
                    label: label,
                    child: Tooltip(
                      message: label,
                      child: InkWell(
                        key: ValueKey('project-gallery-thumb-$thumbIndex'),
                        onTap: () => _goTo(thumbIndex),
                        child: SizedBox(
                          width: _thumbWidth,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Expanded(
                                child: DecoratedBox(
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(2),
                                    border: Border.all(
                                      color: isActive
                                          ? tokens.focus
                                          : tokens.borderSubtle,
                                      width: isActive ? 2 : 1,
                                    ),
                                  ),
                                  child: ClipRRect(
                                    borderRadius: BorderRadius.circular(2),
                                    child: isActive
                                        ? thumbChild
                                        : Opacity(
                                            opacity: 0.45,
                                            child: ColorFiltered(
                                              colorFilter:
                                                  const ColorFilter.matrix(
                                                    <double>[
                                                      0.2126,
                                                      0.7152,
                                                      0.0722,
                                                      0,
                                                      0,
                                                      0.2126,
                                                      0.7152,
                                                      0.0722,
                                                      0,
                                                      0,
                                                      0.2126,
                                                      0.7152,
                                                      0.0722,
                                                      0,
                                                      0,
                                                      0,
                                                      0,
                                                      0,
                                                      1,
                                                      0,
                                                    ],
                                                  ),
                                              child: thumbChild,
                                            ),
                                          ),
                                  ),
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                isVideo
                                    ? (_isEnglish
                                          ? 'Video · $label'
                                          : 'Video · $label')
                                    : label,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                textAlign: TextAlign.center,
                                style: theme.textTheme.labelSmall?.copyWith(
                                  color: isActive
                                      ? tokens.textPrimary
                                      : tokens.textMuted,
                                  fontWeight: isActive
                                      ? FontWeight.w600
                                      : FontWeight.w400,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _GalleryArrowButton extends StatelessWidget {
  const _GalleryArrowButton({
    super.key,
    required this.icon,
    required this.tooltip,
    required this.onPressed,
    required this.tokens,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback onPressed;
  final QuietEditorialTokens tokens;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: tokens.surface.withValues(alpha: 0.88),
      shape: const CircleBorder(side: BorderSide(color: Colors.transparent)),
      child: IconButton(
        icon: Icon(icon, size: 22),
        color: tokens.textPrimary,
        tooltip: tooltip,
        onPressed: onPressed,
        constraints: const BoxConstraints(minWidth: 44, minHeight: 44),
      ),
    );
  }
}
