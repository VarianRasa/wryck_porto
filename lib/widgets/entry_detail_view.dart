import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../models/portfolio_models.dart';
import '../theme/moru_tokens.dart';
import '../theme/editorial_theme.dart';
import '../utils/link_preview.dart';
import 'fade_in_widget.dart';
import 'section_heading.dart';
import 'neumorphic_surface.dart';
import 'neumorphic_controls.dart';
import 'link_preview_dialog.dart';

class EntryDetailView extends StatelessWidget {
  const EntryDetailView({
    super.key,
    required this.entry,
    required this.language,
  });

  final PortfolioEntry entry;
  final PortfolioLanguage language;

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
    final colors = MoruTokens.colorsFor(theme.brightness);
    final editorial = theme.extension<EditorialStyle>() != null;
    final accent = _accentColor(context);
    final mutedStyle = theme.textTheme.bodyMedium?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
      height: 1.6,
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Category badge
        FadeInSlide(
          delay: const Duration(milliseconds: 100),
          child: Container(
            padding: const EdgeInsets.symmetric(
              horizontal: MoruSpacing.md,
              vertical: MoruSpacing.xs,
            ),
            decoration: editorial
                ? BoxDecoration(
                    border: Border(
                      bottom: BorderSide(color: theme.dividerColor),
                    ),
                  )
                : BoxDecoration(
                    color: colors.brandSoft,
                    border: Border.all(color: colors.border),
                    borderRadius: BorderRadius.circular(MoruRadius.control),
                  ),
            child: Text(
              _detailTitle,
              style: theme.textTheme.bodySmall?.copyWith(color: accent),
            ),
          ),
        ),
        const SizedBox(height: 12),
        // Title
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
        const SizedBox(height: 24),
        // Summary
        FadeInSlide(
          delay: const Duration(milliseconds: 400),
          child: Container(
            padding: const EdgeInsets.all(MoruSpacing.lg),
            decoration: editorial
                ? BoxDecoration(
                    border: Border(
                      top: BorderSide(color: theme.dividerColor),
                      bottom: BorderSide(color: theme.dividerColor),
                    ),
                  )
                : NeumorphicTokens.decoration(
                    context,
                    radius: 16,
                    depth: 3,
                    inset: true,
                    showBorder: true,
                  ),
            child: Text(
              entry.summaryFor(language),
              style: theme.textTheme.bodyLarge?.copyWith(height: 1.7),
            ),
          ),
        ),
        if (entry.previewAssetPath != null &&
            entry.previewAssetPath!.isNotEmpty) ...[
          SectionHeading(
            title: language == PortfolioLanguage.en
                ? 'PROJECT PREVIEW'
                : 'PRATINJAU PROYEK',
          ),
          FadeInSlide(
            delay: const Duration(milliseconds: 500),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(editorial ? 3 : 14),
              child: Image.asset(
                entry.previewAssetPath!,
                fit: BoxFit.cover,
                width: double.infinity,
                errorBuilder: (context, error, stackTrace) => Container(
                  height: 200,
                  width: double.infinity,
                  color: theme.colorScheme.surfaceContainerHighest,
                  child: Center(
                    child: Text(
                      'Gambar tidak ditemukan:\n${entry.previewAssetPath}',
                      textAlign: TextAlign.center,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
        if (entry.mediaItems.isNotEmpty) ...[
          SectionHeading(
            title: language == PortfolioLanguage.en
                ? 'MEDIA, DOCUMENTS AND LINKS'
                : 'MEDIA, DOKUMEN DAN LINK',
          ),
          _MediaGallery(
            items: entry.mediaItems,
            language: language,
            accent: accent,
          ),
        ],
        if (entry.detailParagraphsFor(language).isNotEmpty) ...[
          const SectionHeading(title: 'OVERVIEW'),
          for (final paragraph in entry.detailParagraphsFor(language))
            FadeInSlide(
              delay: const Duration(milliseconds: 500),
              child: Padding(
                padding: const EdgeInsets.only(bottom: MoruSpacing.md),
                child: Text(
                  paragraph,
                  textAlign: TextAlign.justify,
                  style: mutedStyle,
                ),
              ),
            ),
        ],
        if (entry.bulletsFor(language).isNotEmpty) ...[
          SectionHeading(
            title: language == PortfolioLanguage.en
                ? 'CONTRIBUTIONS AND NOTES'
                : 'KONTRIBUSI DAN CATATAN',
          ),
          for (int i = 0; i < entry.bulletsFor(language).length; i++)
            FadeInSlide(
              delay: Duration(milliseconds: 500 + i * 80),
              child: _BulletItem(
                text: entry.bulletsFor(language)[i],
                accent: accent,
                style: mutedStyle,
              ),
            ),
        ],
        if (entry.outcomes.isNotEmpty) ...[
          SectionHeading(
            title: language == PortfolioLanguage.en
                ? 'OUTCOMES'
                : 'HASIL / OUTCOMES',
          ),
          for (int i = 0; i < entry.outcomes.length; i++)
            FadeInSlide(
              delay: Duration(milliseconds: 500 + i * 80),
              child: _BulletItem(
                text: entry.outcomes[i],
                accent: accent,
                style: mutedStyle,
                icon: Icons.check_circle_outline_rounded,
              ),
            ),
        ],
        if (entry.learnings.isNotEmpty) ...[
          SectionHeading(
            title: language == PortfolioLanguage.en
                ? 'LEARNINGS'
                : 'HAL YANG DIPELAJARI',
          ),
          for (int i = 0; i < entry.learnings.length; i++)
            FadeInSlide(
              delay: Duration(milliseconds: 500 + i * 80),
              child: _BulletItem(
                text: entry.learnings[i],
                accent: accent,
                style: mutedStyle,
                icon: Icons.lightbulb_outline_rounded,
              ),
            ),
        ],
        if (entry.tags.isNotEmpty) ...[
          SectionHeading(
            title: language == PortfolioLanguage.en
                ? 'RELATED SKILLS / TOOLS'
                : 'SKILL / TOOLS TERKAIT',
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

class _MediaGallery extends StatelessWidget {
  const _MediaGallery({
    required this.items,
    required this.language,
    required this.accent,
  });

  final List<PortfolioMediaItem> items;
  final PortfolioLanguage language;
  final Color accent;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final isNarrow = constraints.maxWidth < MoruBreakpoint.medium;
        final fullWidth = isNarrow || items.length == 1;
        final editorial = Theme.of(context).extension<EditorialStyle>() != null;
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
  });

  final PortfolioMediaItem item;
  final PortfolioLanguage language;
  final Color accent;
  final bool editorial;

  @override
  State<_MediaCard> createState() => _MediaCardState();
}

class _MediaCardState extends State<_MediaCard> {
  bool _hovered = false;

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
    );
  }

  bool get _isImage => widget.item.kind == PortfolioMediaKind.image;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return MouseRegion(
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      cursor: SystemMouseCursors.click,
      child: InkWell(
        onTap: _open,
        borderRadius: BorderRadius.circular(
          widget.editorial ? 0 : MoruRadius.control,
        ),
        child: AnimatedContainer(
          duration: MoruMotion.base,
          curve: MoruMotion.standard,
          decoration: widget.editorial
              ? BoxDecoration(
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
              if (_isImage) _MediaImagePreview(item: widget.item),
              Padding(
                padding: const EdgeInsets.all(MoruSpacing.lg),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: MoruControlSize.compact,
                      height: MoruControlSize.compact,
                      decoration: BoxDecoration(
                        color: widget.editorial
                            ? widget.accent.withValues(alpha: .08)
                            : MoruTokens.colorsFor(theme.brightness).brandSoft,
                        borderRadius: BorderRadius.circular(
                          widget.editorial ? 2 : MoruRadius.control,
                        ),
                      ),
                      child: Icon(
                        _mediaKindIcon(widget.item.kind),
                        color: widget.accent,
                        size: 20,
                      ),
                    ),
                    const SizedBox(width: MoruSpacing.md),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            widget.item.kind.labelFor(widget.language),
                            style: theme.textTheme.labelSmall?.copyWith(
                              color: widget.accent,
                            ),
                          ),
                          const SizedBox(height: 3),
                          Text(
                            widget.item.title,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.titleMedium,
                          ),
                          if (widget.item.description != null) ...[
                            const SizedBox(height: 6),
                            Text(
                              widget.item.description!,
                              maxLines: 3,
                              overflow: TextOverflow.ellipsis,
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: theme.colorScheme.onSurfaceVariant,
                                height: 1.4,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                    Icon(
                      Icons.open_in_new_rounded,
                      color: _hovered
                          ? widget.accent
                          : theme.colorScheme.onSurfaceVariant,
                      size: 18,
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
  const _MediaImagePreview({required this.item});

  final PortfolioMediaItem item;

  @override
  Widget build(BuildContext context) {
    final isNetwork =
        item.url.startsWith('http://') || item.url.startsWith('https://');
    final theme = Theme.of(context);
    final image = isNetwork
        ? Image.network(
            item.url,
            fit: BoxFit.cover,
            width: double.infinity,
            errorBuilder: (context, error, stackTrace) =>
                _BrokenMediaPreview(theme: theme),
          )
        : Image.asset(
            item.url,
            fit: BoxFit.cover,
            width: double.infinity,
            errorBuilder: (context, error, stackTrace) =>
                _BrokenMediaPreview(theme: theme),
          );

    return ClipRRect(
      borderRadius: const BorderRadius.vertical(
        top: Radius.circular(MoruRadius.control),
      ),
      child: AspectRatio(aspectRatio: 16 / 9, child: image),
    );
  }
}

class _BrokenMediaPreview extends StatelessWidget {
  const _BrokenMediaPreview({required this.theme});

  final ThemeData theme;

  @override
  Widget build(BuildContext context) {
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
    final parts = [
      if (entry.subtitleFor(language) != null) entry.subtitleFor(language)!,
      if (entry.period != null) entry.period!,
      if (entry.location != null) entry.location!,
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
              style: TextStyle(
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
