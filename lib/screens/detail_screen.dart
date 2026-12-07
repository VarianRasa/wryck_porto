import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../controllers/portfolio_controller.dart';
import '../models/portfolio_models.dart';
import '../theme/editorial_theme.dart';
import '../theme/quiet_editorial_icons.dart';
import '../theme/quiet_editorial_theme.dart';
import '../utils/link_preview.dart';
import '../widgets/document_shell.dart';
import '../widgets/entry_detail_view.dart';
import '../widgets/fade_in_widget.dart';
import '../widgets/neumorphic_controls.dart';
import '../widgets/skill_directory.dart';

class DetailScreen extends StatelessWidget {
  const DetailScreen({
    super.key,
    required this.slug,
    required this.controller,
    this.language = PortfolioLanguage.id,
  });

  final String slug;
  final PortfolioController controller;
  final PortfolioLanguage language;

  void _goBack(BuildContext context) {
    final navigator = Navigator.of(context);
    if (navigator.canPop()) {
      navigator.pop();
    } else {
      navigator.pushReplacementNamed('/');
    }
  }

  @override
  Widget build(BuildContext context) {
    final entry = controller.entryBySlug[slug];
    if (entry == null) {
      return _NotFoundDetail(
        slug: slug,
        language: language,
        onBack: () => _goBack(context),
      );
    }
    return _EntryDetail(
      entry: entry,
      language: language,
      onBack: () => _goBack(context),
    );
  }
}

class _EntryDetail extends StatelessWidget {
  const _EntryDetail({
    required this.entry,
    required this.language,
    required this.onBack,
  });

  final PortfolioEntry entry;
  final PortfolioLanguage language;
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    if (theme.extension<QuietEditorialTokens>() != null) {
      return _QuietDetailPage(
        entry: entry,
        language: language,
        onBack: onBack,
        contentBuilder: (anchors) => EntryDetailView(
          entry: entry,
          language: language,
          sectionAnchorKeys: anchors,
        ),
      );
    }

    final colors = theme.extension<EditorialStyle>();
    final editorial = colors != null;
    final detail = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        FadeInSlide(
          child: editorial
              ? OutlinedButton.icon(
                  onPressed: onBack,
                  icon: const Icon(Icons.arrow_back),
                  label: Text(
                    language == PortfolioLanguage.en ? 'Back' : 'Kembali',
                  ),
                )
              : NeumorphicIconButton(
                  tooltip: 'Kembali',
                  onPressed: onBack,
                  icon: Icons.arrow_back,
                ),
        ),
        const SizedBox(height: 16),
        EntryDetailView(entry: entry, language: language),
      ],
    );
    return DocumentShell(
      editorial: editorial,
      liquidColor: entry.kind == PortfolioEntryKind.project
          ? (theme.brightness == Brightness.dark
                ? colors?.lime
                : colors?.accent)
          : colors?.accent,
      child: editorial
          ? Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 960),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  child: detail,
                ),
              ),
            )
          : detail,
    );
  }
}

class _NotFoundDetail extends StatelessWidget {
  const _NotFoundDetail({
    required this.slug,
    required this.language,
    required this.onBack,
  });
  final String slug;
  final PortfolioLanguage language;
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    if (theme.extension<QuietEditorialTokens>() != null) {
      return _QuietDetailPage(
        entry: null,
        language: language,
        onBack: onBack,
        contentBuilder: (_) => Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              language == PortfolioLanguage.en
                  ? 'Content not found'
                  : 'Konten tidak ditemukan',
              style: theme.textTheme.headlineMedium,
            ),
            const SizedBox(height: 10),
            Text(
              language == PortfolioLanguage.en
                  ? 'No portfolio details are available for "$slug".'
                  : 'Tidak ada detail portofolio untuk "$slug".',
              style: theme.textTheme.bodyLarge,
            ),
          ],
        ),
      );
    }

    final colors = theme.extension<EditorialStyle>();
    final editorial = colors != null;
    return DocumentShell(
      editorial: editorial,
      liquidColor: colors?.muted,
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 960),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                editorial
                    ? OutlinedButton.icon(
                        onPressed: onBack,
                        icon: const Icon(Icons.arrow_back),
                        label: Text(
                          language == PortfolioLanguage.en ? 'Back' : 'Kembali',
                        ),
                      )
                    : NeumorphicIconButton(
                        tooltip: 'Kembali',
                        onPressed: onBack,
                        icon: Icons.arrow_back,
                      ),
                const SizedBox(height: 24),
                Text(
                  language == PortfolioLanguage.en
                      ? 'Content not found'
                      : 'Konten tidak ditemukan',
                  style: theme.textTheme.headlineSmall,
                ),
                const SizedBox(height: 10),
                Text(
                  language == PortfolioLanguage.en
                      ? 'No portfolio details are available for "$slug".'
                      : 'Tidak ada detail portofolio untuk "$slug".',
                  style: theme.textTheme.bodyLarge,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _QuietDetailPage extends StatefulWidget {
  const _QuietDetailPage({
    required this.entry,
    required this.language,
    required this.onBack,
    required this.contentBuilder,
  });

  final PortfolioEntry? entry;
  final PortfolioLanguage language;
  final VoidCallback onBack;
  final Widget Function(Map<String, GlobalKey> anchors) contentBuilder;

  @override
  State<_QuietDetailPage> createState() => _QuietDetailPageState();
}

class _QuietDetailPageState extends State<_QuietDetailPage> {
  final ScrollController _scrollController = ScrollController();
  late final List<(String, String)> _tocEntries;
  late final Map<String, GlobalKey> _anchorKeys;

  @override
  void initState() {
    super.initState();
    final entry = widget.entry;
    if (entry == null) {
      _tocEntries = const [];
      _anchorKeys = const {};
      return;
    }
    final english = widget.language == PortfolioLanguage.en;
    final sections = <(String, String)>[];
    final hasScreenshot =
        entry.previewAssetPath != null && entry.previewAssetPath!.isNotEmpty;
    final hasVideoDemo =
        !hasScreenshot &&
        entry.mediaItems.any((item) => item.kind == PortfolioMediaKind.video) &&
        entry.mediaItems.any((item) {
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
    var hasLiveWebFallbackCard = false;
    if (entry.mediaItems.any((item) {
      if (hasScreenshot && item.kind == PortfolioMediaKind.image) {
        return false;
      }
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
      if (!info.canEmbed && hasScreenshot && info.isWebsiteWithPreviewFallback) {
        hasLiveWebFallbackCard = true;
        return true;
      }
      return info.canEmbed;
    })) {
      sections.add((
        english ? 'Live preview' : 'Pratinjau langsung',
        'live-preview',
      ));
    }
    if ((hasScreenshot && !hasLiveWebFallbackCard) || hasVideoDemo) {
      sections.add((
        english ? 'Project preview' : 'Pratinjau proyek',
        'preview',
      ));
    }
    if (entry.mediaItems.isNotEmpty) {
      sections.add((
        english ? 'Media, documents and links' : 'Media, dokumen dan link',
        'media',
      ));
    }
    if (entry.detailParagraphsFor(widget.language).isNotEmpty) {
      sections.add((english ? 'Overview' : 'Ringkasan', 'overview'));
    }
    if (entry.bulletsFor(widget.language).isNotEmpty) {
      sections.add((
        english ? 'Contributions and notes' : 'Kontribusi dan catatan',
        'contributions',
      ));
    }
    if (SkillDirectory.hasLinksForEntry(entry, widget.language)) {
      sections.add((
        english ? 'Official links' : 'Tautan resmi',
        'skill-links',
      ));
    }
    if (entry.outcomes.isNotEmpty) {
      sections.add((english ? 'Outcomes' : 'Hasil / outcomes', 'outcomes'));
    }
    if (entry.learnings.isNotEmpty) {
      sections.add((
        english ? 'Learnings' : 'Hal yang dipelajari',
        'learnings',
      ));
    }
    if (entry.tags.isNotEmpty) {
      sections.add((
        english ? 'Related skills / tools' : 'Skill / tools terkait',
        'related',
      ));
    }
    _tocEntries = sections;
    _anchorKeys = {for (final (_, id) in sections) id: GlobalKey()};
  }

  void _scrollToAnchor(String id) {
    final anchorContext = _anchorKeys[id]?.currentContext;
    if (anchorContext == null) return;
    final scrollable = Scrollable.maybeOf(anchorContext);
    final position = scrollable?.position;
    final anchorBox = anchorContext.findRenderObject();
    final scrollBox = position?.context.storageContext.findRenderObject();
    if (position == null ||
        anchorBox is! RenderBox ||
        scrollBox is! RenderBox) {
      return;
    }
    final localOffset = anchorBox.localToGlobal(
      Offset.zero,
      ancestor: scrollBox,
    );
    final width = MediaQuery.sizeOf(context).width;
    final inset = width >= 1200 ? 80.0 : 32.0;
    final targetOffset = (position.pixels + localOffset.dy - inset).clamp(
      0.0,
      position.maxScrollExtent,
    );
    position.animateTo(
      targetOffset,
      duration: MediaQuery.disableAnimationsOf(context)
          ? Duration.zero
          : const Duration(milliseconds: 180),
      curve: Curves.easeOutCubic,
    );
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final tokens = QuietEditorialTokens.of(context);
    return Scaffold(
      backgroundColor: tokens.canvas,
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final isDesktop =
                constraints.maxWidth >= 1200 && _tocEntries.isNotEmpty;
            final horizontalPadding = constraints.maxWidth < 480 ? 24.0 : 32.0;
            if (isDesktop) {
              return _buildDesktop(context, constraints, tokens);
            }
            return SingleChildScrollView(
              key: const ValueKey('quiet-detail-scroll'),
              controller: _scrollController,
              padding: EdgeInsets.fromLTRB(
                horizontalPadding,
                32,
                horizontalPadding,
                48,
              ),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 550),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      TextButton.icon(
                        key: const ValueKey('quiet-detail-back'),
                        onPressed: widget.onBack,
                        icon: const Icon(QuietEditorialIcons.back),
                        label: Text(
                          widget.language == PortfolioLanguage.en
                              ? 'Index'
                              : 'Kembali',
                        ),
                      ),
                      if (_tocEntries.isNotEmpty) ...[
                        const SizedBox(height: 16),
                        _buildToc(context, tokens, horizontal: true),
                      ],
                      const SizedBox(height: 24),
                      widget.contentBuilder(_anchorKeys),
                      const SizedBox(height: 32),
                      TextButton(
                        onPressed: widget.onBack,
                        child: Text(
                          widget.language == PortfolioLanguage.en
                              ? '← Back to index'
                              : '← Kembali ke indeks',
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildDesktop(
    BuildContext context,
    BoxConstraints constraints,
    QuietEditorialTokens tokens,
  ) {
    const articleWidth = 580.0;
    const asideWidth = 200.0;
    final asideLeft = (constraints.maxWidth - 1280.0)
        .clamp(24.0, 80.0)
        .toDouble();
    final tocAvailable = math.max(120.0, constraints.maxHeight - 96);
    return Stack(
      children: [
        SingleChildScrollView(
          key: const ValueKey('quiet-detail-scroll'),
          controller: _scrollController,
          padding: const EdgeInsets.fromLTRB(24, 80, 24, 64),
          child: Center(
            child: SizedBox(
              width: articleWidth,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  widget.contentBuilder(_anchorKeys),
                  const SizedBox(height: 40),
                  Divider(height: 1, color: tokens.borderSubtle),
                  const SizedBox(height: 16),
                  TextButton(
                    onPressed: widget.onBack,
                    style: QuietEditorialTheme.textLinkStyle(context),
                    child: Text(
                      widget.language == PortfolioLanguage.en
                          ? '← Back to index'
                          : '← Kembali ke indeks',
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        Positioned(
          left: asideLeft,
          top: 70,
          child: SizedBox(
            width: asideWidth,
            height: tocAvailable,
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  TextButton.icon(
                    key: const ValueKey('quiet-detail-back'),
                    onPressed: widget.onBack,
                    style: QuietEditorialTheme.textLinkStyle(context),
                    icon: const Icon(QuietEditorialIcons.back, size: 15),
                    label: Text(
                      widget.language == PortfolioLanguage.en
                          ? 'Index'
                          : 'Kembali',
                    ),
                  ),
                  const SizedBox(height: 16),
                  _buildToc(context, tokens, horizontal: false),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildToc(
    BuildContext context,
    QuietEditorialTokens tokens, {
    required bool horizontal,
  }) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          widget.language == PortfolioLanguage.en
              ? 'On this page'
              : 'Di halaman ini',
          style: theme.textTheme.labelMedium?.copyWith(color: tokens.textMuted),
        ),
        const SizedBox(height: 4),
        Wrap(
          direction: horizontal ? Axis.horizontal : Axis.vertical,
          spacing: horizontal ? 12 : 0,
          runSpacing: horizontal ? 2 : 0,
          children: [
            for (final (label, id) in _tocEntries)
              TextButton(
                key: ValueKey('quiet-toc-$id'),
                onPressed: () => _scrollToAnchor(id),
                style: ButtonStyle(
                  alignment: Alignment.centerLeft,
                  padding: WidgetStatePropertyAll(
                    EdgeInsets.symmetric(
                      horizontal: 0,
                      vertical: horizontal ? 4 : 3,
                    ),
                  ),
                  minimumSize: const WidgetStatePropertyAll(Size.zero),
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  visualDensity: VisualDensity.compact,
                  overlayColor: const WidgetStatePropertyAll(
                    Colors.transparent,
                  ),
                  foregroundColor: WidgetStateProperty.resolveWith<Color?>((
                    states,
                  ) {
                    if (states.contains(WidgetState.hovered) ||
                        states.contains(WidgetState.focused) ||
                        states.contains(WidgetState.pressed)) {
                      return tokens.textPrimary;
                    }
                    return tokens.textMuted;
                  }),
                ),
                child: Text(label),
              ),
          ],
        ),
      ],
    );
  }
}
