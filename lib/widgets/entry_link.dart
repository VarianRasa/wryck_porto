import 'dart:async';

import 'package:flutter/material.dart';
import 'package:posthog_flutter/posthog_flutter.dart';

import '../models/portfolio_models.dart';
import '../theme/moru_tokens.dart';
import 'motion.dart';
import 'neumorphic_surface.dart';

class EntryLink extends StatefulWidget {
  const EntryLink({
    super.key,
    required this.entry,
    this.compact = false,
    this.language = PortfolioLanguage.id,
  });

  final PortfolioEntry entry;
  final bool compact;
  final PortfolioLanguage language;

  const EntryLink.withLanguage({
    super.key,
    required this.entry,
    required this.language,
    this.compact = false,
  });

  @override
  State<EntryLink> createState() => _EntryLinkState();
}

class _EntryLinkState extends State<EntryLink> {
  bool _isHovered = false;

  Color _accentColor(BuildContext context) {
    return Theme.of(context).colorScheme.primary;
  }

  void _open(BuildContext context) {
    final capture = Posthog().capture(
      eventName: 'portfolio_entry_opened',
      properties: {
        'entry_slug': widget.entry.slug,
        'entry_kind': widget.entry.kind.name,
        'language': widget.language.name,
      },
    );
    unawaited(
      capture.catchError((Object error) {
        debugPrint('PostHog capture failed for portfolio_entry_opened: $error');
      }),
    );
    final prefix = widget.entry.kind == PortfolioEntryKind.project
        ? '/projects/'
        : '/detail/';
    final langQuery = widget.language == PortfolioLanguage.en ? '?lang=en' : '';
    Navigator.of(context).pushNamed('$prefix${widget.entry.slug}$langQuery');
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final accent = _accentColor(context);
    final mutedStyle = theme.textTheme.bodyMedium?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
      height: 1.45,
    );

    return Padding(
      padding: const EdgeInsets.only(bottom: MoruSpacing.md),
      child: Semantics(
        link: true,
        button: true,
        label: 'Buka detail ${widget.entry.titleFor(widget.language)}',
        child: MouseRegion(
          onEnter: (_) => setState(() => _isHovered = true),
          onExit: (_) => setState(() => _isHovered = false),
          cursor: SystemMouseCursors.click,
          child: Material(
            color: Colors.transparent,
            child: InkWell(
              onTap: () => _open(context),
              borderRadius: BorderRadius.circular(MoruRadius.control),
              child: AnimatedContainer(
                duration: motionDuration(context, MoruMotion.base),
                curve: MoruMotion.standard,
                padding: EdgeInsets.fromLTRB(
                  widget.compact ? MoruSpacing.md : MoruSpacing.lg,
                  widget.compact ? MoruSpacing.md : MoruSpacing.lg,
                  widget.compact ? MoruSpacing.md : MoruSpacing.lg,
                  widget.compact ? MoruSpacing.md : MoruSpacing.lg,
                ),
                decoration: NeumorphicTokens.decoration(
                  context,
                  radius: 14,
                  depth: _isHovered ? 7 : 4,
                  showBorder: true,
                  color: _isHovered
                      ? Color.lerp(
                          theme.scaffoldBackgroundColor,
                          accent,
                          theme.brightness == Brightness.dark ? 0.12 : 0.07,
                        )
                      : theme.scaffoldBackgroundColor,
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Wrap(
                            crossAxisAlignment: WrapCrossAlignment.center,
                            spacing: MoruSpacing.md,
                            runSpacing: MoruSpacing.xs,
                            children: [
                              Text(
                                widget.entry.titleFor(widget.language),
                                style: theme.textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.w700,
                                  color: _isHovered
                                      ? accent
                                      : theme.colorScheme.onSurface,
                                ),
                              ),
                              if (widget.entry.period != null)
                                Text(
                                  widget.entry.period!,
                                  style: theme.textTheme.labelSmall?.copyWith(
                                    color: accent,
                                    letterSpacing: 0.2,
                                  ),
                                ),
                            ],
                          ),
                          if (widget.entry.subtitleFor(widget.language) !=
                                  null ||
                              widget.entry.location != null) ...[
                            const SizedBox(height: MoruSpacing.xs),
                            Text(
                              [
                                if (widget.entry.subtitleFor(widget.language) !=
                                    null)
                                  widget.entry.subtitleFor(widget.language)!,
                                if (widget.entry.location != null)
                                  widget.entry.location!,
                              ].join('  /  '),
                              style: mutedStyle?.copyWith(
                                fontStyle: FontStyle.italic,
                              ),
                            ),
                          ],
                          if (!widget.compact) ...[
                            const SizedBox(height: MoruSpacing.sm),
                            Text(
                              widget.entry.summaryFor(widget.language),
                              style: mutedStyle,
                              maxLines: 3,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
                          if (widget.entry.categories.isNotEmpty &&
                              !widget.compact) ...[
                            const SizedBox(height: MoruSpacing.md),
                            Wrap(
                              spacing: 6,
                              runSpacing: 6,
                              children: [
                                for (final category in widget.entry.categories)
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 8,
                                      vertical: 4,
                                    ),
                                    decoration: BoxDecoration(
                                      color: theme.colorScheme.primaryContainer,
                                      borderRadius: BorderRadius.circular(
                                        MoruRadius.control,
                                      ),
                                      border: Border.all(
                                        color: theme.colorScheme.outlineVariant,
                                      ),
                                    ),
                                    child: Text(
                                      category,
                                      style: theme.textTheme.bodySmall
                                          ?.copyWith(
                                            fontWeight: FontWeight.w700,
                                            color: theme
                                                .colorScheme
                                                .onPrimaryContainer,
                                          ),
                                    ),
                                  ),
                              ],
                            ),
                          ],
                        ],
                      ),
                    ),
                    const SizedBox(width: MoruSpacing.lg),
                    AnimatedSlide(
                      duration: motionDuration(context, MoruMotion.base),
                      offset: reducedMotion(context) || !_isHovered
                          ? Offset.zero
                          : const Offset(0.18, 0),
                      child: Icon(
                        Icons.arrow_outward_rounded,
                        size: 19,
                        color: _isHovered
                            ? accent
                            : theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
