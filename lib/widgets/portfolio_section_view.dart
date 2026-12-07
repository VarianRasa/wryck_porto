import 'package:flutter/material.dart';
import 'package:flutter/gestures.dart';

import '../models/portfolio_models.dart';
import '../theme/moru_tokens.dart';
import '../theme/editorial_theme.dart';
import 'motion.dart';
import 'neumorphic_surface.dart';

class PortfolioSectionView extends StatefulWidget {
  const PortfolioSectionView({
    super.key,
    required this.section,
    this.language = PortfolioLanguage.id,
    this.entriesOverride,
    this.showIntro = true,
  });

  final PortfolioSection section;
  final PortfolioLanguage language;
  final List<PortfolioEntry>? entriesOverride;
  final bool showIntro;

  const PortfolioSectionView.withEntries({
    super.key,
    required this.section,
    required this.language,
    required this.entriesOverride,
    this.showIntro = true,
  });

  @override
  State<PortfolioSectionView> createState() => _PortfolioSectionViewState();
}

class _PortfolioSectionViewState extends State<PortfolioSectionView> {
  String? _selectedTouchPreviewSlug;
  String? _hoveredProjectSlug;
  String? _focusedProjectSlug;

  void _setProjectEmphasis(String? slug, {required bool focused}) {
    setState(() {
      if (focused) {
        _focusedProjectSlug = slug;
      } else {
        _hoveredProjectSlug = slug;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final entries = widget.entriesOverride ?? const <PortfolioEntry>[];
    final editorial = Theme.of(context).extension<EditorialStyle>() != null;
    final activeProjectSlug = [
      _hoveredProjectSlug,
      _focusedProjectSlug,
      _selectedTouchPreviewSlug,
    ].firstWhere(
      (slug) =>
          slug != null &&
          entries.any(
            (entry) =>
                entry.kind == PortfolioEntryKind.project && entry.slug == slug,
          ),
      orElse: () => null,
    );
    final editorialDimColor = Theme.of(context).brightness == Brightness.dark
        ? const Color(0xff8d9088)
        : const Color(0xff656660);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (widget.showIntro)
          _SectionIntro(
            section: widget.section,
            entries: entries,
            language: widget.language,
          ),
        if (entries.isEmpty)
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Text(
              widget.language == PortfolioLanguage.en
                  ? 'No entries are available in this section yet.'
                  : 'Belum ada isi pada bagian ini.',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
          )
        else
          for (final entry in entries)
            _EditorialEntry(
              key: ValueKey('portfolio-editorial-entry-${entry.slug}'),
              entry: entry,
              language: widget.language,
              editorial: editorial,
              dimmed: editorial &&
                  entry.kind == PortfolioEntryKind.project &&
                  activeProjectSlug != null &&
                  activeProjectSlug != entry.slug,
              dimColor: editorialDimColor,
              onProjectHoverChange: editorial &&
                      entry.kind == PortfolioEntryKind.project
                  ? (active) => _setProjectEmphasis(
                      active ? entry.slug : null,
                      focused: false,
                    )
                  : null,
              onProjectFocusChange: editorial &&
                      entry.kind == PortfolioEntryKind.project
                  ? (active) => _setProjectEmphasis(
                      active ? entry.slug : null,
                      focused: true,
                    )
                  : null,
              touchPreviewSelected: _selectedTouchPreviewSlug == entry.slug,
              onRequestTouchPreview: () {
                setState(() => _selectedTouchPreviewSlug = entry.slug);
              },
              onOpen: () {
                final prefix = entry.kind == PortfolioEntryKind.project
                    ? '/projects/'
                    : '/detail/';
                final langQuery = widget.language == PortfolioLanguage.en
                    ? '?lang=en'
                    : '';
                Navigator.of(
                  context,
                ).pushNamed('$prefix${entry.slug}$langQuery');
              },
            ),
      ],
    );
  }
}

class _SectionIntro extends StatelessWidget {
  const _SectionIntro({
    required this.section,
    required this.entries,
    required this.language,
  });

  final PortfolioSection section;
  final List<PortfolioEntry> entries;
  final PortfolioLanguage language;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(
        top: MoruSpacing.xxxxl,
        bottom: MoruSpacing.xl,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Expanded(
            child: Text(
              section.titleFor(language).toUpperCase(),
              style: theme.textTheme.labelSmall?.copyWith(
                color: theme.colorScheme.primary,
                letterSpacing: 1.8,
              ),
            ),
          ),
          if (entries.isNotEmpty)
            Text(
              entries.length.toString().padLeft(2, '0'),
              style: theme.textTheme.displaySmall?.copyWith(
                color: theme.colorScheme.onSurface.withValues(alpha: 0.18),
                fontWeight: FontWeight.w700,
              ),
            ),
        ],
      ),
    );
  }
}

class _EditorialEntry extends StatefulWidget {
  const _EditorialEntry({
    super.key,
    required this.entry,
    required this.language,
    required this.touchPreviewSelected,
    required this.onRequestTouchPreview,
    required this.onOpen,
    this.onProjectHoverChange,
    this.onProjectFocusChange,
    this.dimmed = false,
    this.dimColor,
    this.editorial = false,
  });

  final PortfolioEntry entry;
  final PortfolioLanguage language;
  final bool touchPreviewSelected;
  final VoidCallback onRequestTouchPreview;
  final VoidCallback onOpen;
  final ValueChanged<bool>? onProjectHoverChange;
  final ValueChanged<bool>? onProjectFocusChange;
  final bool dimmed;
  final Color? dimColor;
  final bool editorial;

  @override
  State<_EditorialEntry> createState() => _EditorialEntryState();
}

class _EditorialEntryState extends State<_EditorialEntry> {
  bool _hovered = false;
  bool _focused = false;
  PointerDeviceKind? _tapKind;

  bool get _previewVisible =>
      _hovered || _focused || widget.touchPreviewSelected;

  Widget _previewCard(
    BuildContext context,
    ThemeData theme,
    String title,
    String summary,
  ) {
    final colors = theme.extension<EditorialStyle>();
    final accent = colors?.lime ?? theme.colorScheme.primary;
    final foreground = widget.editorial
        ? const Color(0xfff4f4ed)
        : theme.colorScheme.onSurface;
    final secondaryForeground = widget.editorial
        ? const Color(0xffb4b8a5)
        : theme.colorScheme.onSurfaceVariant;
    final background = widget.editorial
        ? colors!.darkOlive
        : theme.colorScheme.surfaceContainerHighest;
    final period = widget.entry.period?.trim();

    return Semantics(
      container: true,
      label: widget.language == PortfolioLanguage.en
          ? 'Entry preview'
          : 'Pratinjau entri',
      value: '$title. $summary',
      child: ExcludeSemantics(
        child: Container(
          key: ValueKey('portfolio-entry-preview-${widget.entry.slug}'),
          width: double.infinity,
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: background,
            border: Border(left: BorderSide(color: accent, width: 3)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                widget.language == PortfolioLanguage.en
                    ? 'ENTRY PREVIEW'
                    : 'RINGKASAN ENTRI',
                style: theme.textTheme.labelSmall?.copyWith(
                  color: accent,
                  letterSpacing: 1.2,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                title,
                style: theme.textTheme.titleMedium?.copyWith(
                  color: foreground,
                  fontWeight: FontWeight.w700,
                ),
              ),
              if (period != null && period.isNotEmpty) ...[
                const SizedBox(height: 4),
                Text(
                  period,
                  style: theme.textTheme.labelMedium?.copyWith(
                    color: secondaryForeground,
                  ),
                ),
              ],
              const SizedBox(height: 10),
              Text(
                summary,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: foreground,
                  height: 1.5,
                ),
              ),
              if (widget.entry.tags.isNotEmpty) ...[
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  runSpacing: 6,
                  children: [
                    for (final tag in widget.entry.tags.take(4))
                      Text(
                        tag,
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: secondaryForeground,
                        ),
                      ),
                  ],
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final accent = theme.colorScheme.primary;
    final title = widget.entry.titleFor(widget.language);
    final summary = widget.entry.summaryFor(widget.language);
    final isProject = widget.entry.kind == PortfolioEntryKind.project;
    final previewVisible = _previewVisible;
    final dimColor = widget.dimColor ?? theme.colorScheme.onSurfaceVariant;
    final titleColor = widget.dimmed
        ? dimColor
        : previewVisible && widget.editorial && isProject
        ? theme.colorScheme.onSurface
        : previewVisible
        ? accent
        : theme.colorScheme.onSurface;
    final metadataColor = widget.dimmed
        ? dimColor
        : theme.colorScheme.onSurfaceVariant;
    final narrowText = MediaQuery.textScalerOf(context).scale(16) > 24;

    return Padding(
      padding: const EdgeInsets.only(bottom: MoruSpacing.md),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final beside =
              constraints.hasBoundedWidth &&
              constraints.maxWidth >= 1040 &&
              !narrowText;
          final previewVisible = _previewVisible;
          final preview = _previewCard(context, theme, title, summary);
          final duration = motionDuration(context, MoruMotion.base);

          Widget entryTile() => Material(
            color: Colors.transparent,
            child: InkWell(
              key: ValueKey('portfolio-entry-${widget.entry.slug}'),
              onTapDown: (details) => _tapKind = details.kind,
              onTap: () {
                final tapKind = _tapKind;
                _tapKind = null;
                if (tapKind == PointerDeviceKind.touch &&
                    !widget.touchPreviewSelected) {
                  widget.onRequestTouchPreview();
                  return;
                }
                widget.onOpen();
              },
              onFocusChange: (focused) {
                setState(() => _focused = focused);
                widget.onProjectFocusChange?.call(focused);
              },
              borderRadius: BorderRadius.circular(widget.editorial ? 0 : 14),
              child: ExcludeSemantics(
                child: AnimatedContainer(
                  key: ValueKey('portfolio-entry-surface-${widget.entry.slug}'),
                  duration: duration,
                  padding: const EdgeInsets.all(MoruSpacing.lg),
                  decoration: widget.editorial
                      ? BoxDecoration(
                          color: previewVisible && !isProject
                              ? accent.withValues(alpha: .07)
                              : Colors.transparent,
                          border: Border(
                            bottom: BorderSide(color: theme.dividerColor),
                          ),
                        )
                      : NeumorphicTokens.decoration(
                          context,
                          radius: 14,
                          depth: previewVisible ? 7 : 4,
                          showBorder: true,
                          color: previewVisible
                              ? Color.lerp(
                                  theme.scaffoldBackgroundColor,
                                  accent,
                                  theme.brightness == Brightness.dark
                                      ? 0.12
                                      : 0.07,
                                )
                              : theme.scaffoldBackgroundColor,
                        ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            LayoutBuilder(
                              builder: (context, constraints) {
                                final narrow =
                                    constraints.maxWidth <
                                    MoruBreakpoint.medium;
                                final titleWidget = Text(
                                  title,
                                  style: theme.textTheme.titleMedium?.copyWith(
                                    fontWeight: FontWeight.w700,
                                    color: titleColor,
                                  ),
                                );
                                final period = widget.entry.period == null
                                    ? null
                                    : Text(
                                        widget.entry.period!,
                                        textAlign: narrow
                                            ? TextAlign.left
                                            : TextAlign.right,
                                        style: theme.textTheme.labelSmall
                                            ?.copyWith(
                                              color: metadataColor,
                                              letterSpacing: 0,
                                            ),
                                      );
                                if (narrow) {
                                  return Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      titleWidget,
                                      if (period != null) ...[
                                        const SizedBox(height: 4),
                                        period,
                                      ],
                                    ],
                                  );
                                }
                                return Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Expanded(child: titleWidget),
                                    ?period,
                                  ],
                                );
                              },
                            ),
                            if (widget.entry.subtitleFor(widget.language) !=
                                null) ...[
                              const SizedBox(height: 4),
                              Text(
                                widget.entry.subtitleFor(widget.language)!,
                                style: theme.textTheme.bodySmall?.copyWith(
                                  color: widget.dimmed
                                      ? dimColor
                                      : widget.editorial && isProject
                                      ? theme.colorScheme.onSurfaceVariant
                                      : accent,
                                  fontStyle: FontStyle.italic,
                                ),
                              ),
                            ],
                            const SizedBox(height: 8),
                            Text(
                              summary,
                              style: theme.textTheme.bodyMedium?.copyWith(
                                color: widget.dimmed
                                    ? dimColor
                                    : theme.colorScheme.onSurfaceVariant,
                                height: 1.5,
                              ),
                              maxLines: 3,
                              overflow: TextOverflow.ellipsis,
                            ),
                            if (widget.entry.tags.isNotEmpty) ...[
                              const SizedBox(height: MoruSpacing.md),
                              Wrap(
                                spacing: 6,
                                runSpacing: 6,
                                children: [
                                  for (final tag in widget.entry.tags.take(5))
                                    Text(
                                      '#${tag.replaceAll(' ', '')}',
                                      style: theme.textTheme.labelSmall
                                          ?.copyWith(
                                            color: widget.dimmed
                                                ? dimColor
                                                : theme.colorScheme.onSurfaceVariant,
                                          ),
                                    ),
                                ],
                              ),
                            ],
                          ],
                        ),
                      ),
                      const SizedBox(width: 14),
                      Icon(
                        Icons.arrow_outward_rounded,
                        size: 19,
                        color: previewVisible
                            ? accent
                            : theme.colorScheme.onSurfaceVariant,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          );

          return MouseRegion(
            onEnter: (_) {
              setState(() => _hovered = true);
              widget.onProjectHoverChange?.call(true);
            },
            onExit: (_) {
              setState(() => _hovered = false);
              widget.onProjectHoverChange?.call(false);
            },
            cursor: SystemMouseCursors.click,
            child: Semantics(
              container: true,
              button: true,
              label: title,
              value: summary,
              hint: widget.language == PortfolioLanguage.en
                  ? 'Tap once to preview, tap again to open details.'
                  : 'Ketuk sekali untuk pratinjau, ketuk lagi untuk membuka detail.',
              expanded: previewVisible,
              child: beside
                  ? Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(child: entryTile()),
                        AnimatedContainer(
                          duration: duration,
                          curve: Curves.easeOutCubic,
                          width: previewVisible ? 300 : 0,
                          child: previewVisible
                              ? Padding(
                                  padding: const EdgeInsets.only(left: 14),
                                  child: preview,
                                )
                              : null,
                        ),
                      ],
                    )
                  : Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        entryTile(),
                        AnimatedSize(
                          duration: duration,
                          curve: Curves.easeOutCubic,
                          alignment: Alignment.topCenter,
                          child: previewVisible
                              ? Padding(
                                  padding: const EdgeInsets.only(top: 10),
                                  child: preview,
                                )
                              : const SizedBox.shrink(),
                        ),
                      ],
                    ),
            ),
          );
        },
      ),
    );
  }
}
