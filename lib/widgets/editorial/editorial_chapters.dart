import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../theme/editorial_theme.dart';
import '../motion.dart';
import 'editorial_liquid_surface.dart';

const editorialSerif = 'Instrument Serif';

double editorialDisplayXl(double width) =>
    width >= 1180 ? 148 : (width >= 820 ? 104 : 64);

double editorialDisplayL(double width) =>
    width >= 1180 ? 104 : (width >= 820 ? 76 : 46);

double editorialDisplayM(double width) =>
    width >= 1180 ? 72 : (width >= 820 ? 56 : 38);

TextStyle editorialMetaStyle(
  EditorialStyle colors, {
  Color? color,
  double size = 11,
}) => TextStyle(
  fontSize: size,
  height: 1.25,
  letterSpacing: 1.6,
  fontWeight: FontWeight.w600,
  color: color ?? colors.muted,
);

/// Makes MediaQuery.size reflect the actual layout width. Tests and embedded
/// shells can report a different logical width than the constraints handed to
/// the page; chapters size themselves from the real width.
class EditorialViewport extends StatelessWidget {
  const EditorialViewport({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final media = MediaQuery.of(context);
      final width = constraints.maxWidth.isFinite
          ? constraints.maxWidth
          : media.size.width;
      return MediaQuery(
        data: media.copyWith(size: Size(width, media.size.height)),
        child: child,
      );
    },
  );
}

/// Reveals its child once it approaches the viewport. Falls back to a static
/// child when animations are disabled.
class EditorialReveal extends StatefulWidget {
  const EditorialReveal({
    super.key,
    required this.child,
    this.controller,
    this.delay = Duration.zero,
    this.rise = 28,
  });

  final Widget child;
  final ScrollController? controller;
  final Duration delay;
  final double rise;

  @override
  State<EditorialReveal> createState() => _EditorialRevealState();
}

class _EditorialRevealState extends State<EditorialReveal> {
  bool _visible = false;
  Timer? _revealTimer;

  @override
  void initState() {
    super.initState();
    widget.controller?.addListener(_check);
    WidgetsBinding.instance.addPostFrameCallback((_) => _check());
  }

  @override
  void didUpdateWidget(covariant EditorialReveal oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.controller != widget.controller) {
      oldWidget.controller?.removeListener(_check);
      if (!_visible) {
        widget.controller?.addListener(_check);
        WidgetsBinding.instance.addPostFrameCallback((_) => _check());
      }
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (reducedMotion(context)) {
      _revealTimer?.cancel();
      _revealTimer = null;
      _visible = true;
      widget.controller?.removeListener(_check);
    }
  }

  @override
  void dispose() {
    _revealTimer?.cancel();
    _revealTimer = null;
    widget.controller?.removeListener(_check);
    super.dispose();
  }

  void _reveal() {
    _revealTimer?.cancel();
    _revealTimer = null;
    widget.controller?.removeListener(_check);
    if (!mounted || _visible) return;
    setState(() => _visible = true);
  }

  void _check() {
    if (_visible || _revealTimer != null || !mounted) return;
    if (reducedMotion(context)) {
      _reveal();
      return;
    }
    final box = context.findRenderObject();
    if (box is! RenderBox || !box.attached) return;
    final top = box.localToGlobal(Offset.zero).dy;
    final viewport = MediaQuery.sizeOf(context).height;
    if (top > viewport * 0.92) return;
    if (widget.delay == Duration.zero) {
      _reveal();
      return;
    }
    _revealTimer = Timer(widget.delay, () {
      _revealTimer = null;
      _reveal();
    });
  }

  @override
  Widget build(BuildContext context) {
    final reduce = reducedMotion(context);
    if (reduce) return widget.child;
    return AnimatedOpacity(
      opacity: _visible ? 1 : 0,
      duration: const Duration(milliseconds: 700),
      curve: Curves.easeOutCubic,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 700),
        curve: Curves.easeOutCubic,
        transform: Matrix4.translationValues(0, _visible ? 0 : widget.rise, 0),
        child: widget.child,
      ),
    );
  }
}

class EditorialMarquee extends StatelessWidget {
  const EditorialMarquee({
    super.key,
    required this.items,
    this.controller,
    this.height = 132,
    this.background,
    this.foreground,
    this.accent,
    this.serifItems = const {},
    this.speed = 0.55,
  });

  final List<String> items;
  final ScrollController? controller;
  final double height;
  final Color? background;
  final Color? foreground;
  final Color? accent;
  final Set<int> serifItems;
  final double speed;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.extension<EditorialStyle>()!;
    final foreground = this.foreground ?? colors.ink;
    final accent = this.accent ?? colors.lime;
    final background = this.background ?? colors.paper;
    final fontSize = height * 0.46;
    final reduceMotion = reducedMotion(context);

    return ColoredBox(
      color: background,
      child: Container(
        height: height,
        decoration: BoxDecoration(
          border: Border.symmetric(
            horizontal: BorderSide(color: foreground.withValues(alpha: .22)),
          ),
        ),
        child: ClipRect(
          child: LayoutBuilder(
            builder: (context, constraints) {
              final style = TextStyle(
                fontFamily: 'Mona Sans',
                fontSize: fontSize,
                height: 1,
                fontWeight: FontWeight.w800,
                letterSpacing: -0.03 * fontSize,
                color: foreground,
              );
              final widths = <double>[];
              for (final item in items) {
                final painter = TextPainter(
                  text: TextSpan(text: item, style: style),
                  textDirection: TextDirection.ltr,
                )..layout();
                widths.add(painter.width + fontSize * 0.62);
              }
              final total = widths.fold<double>(0, (a, b) => a + b);
              final repeats = math
                  .max(
                    2,
                    (constraints.maxWidth / math.max(total, 1)).ceil() + 1,
                  )
                  .toInt();
              final position = controller?.hasClients == true
                  ? controller!.offset
                  : 0.0;

              return AnimatedBuilder(
                animation: controller ?? kAlwaysCompleteAnimation,
                builder: (context, _) {
                  final travelled = reduceMotion
                      ? 0.0
                      : (controller?.hasClients == true
                                ? controller!.offset
                                : position) *
                            speed;
                  final offset = -(travelled % math.max(total, 1));
                  return OverflowBox(
                    maxWidth: double.infinity,
                    alignment: Alignment.centerLeft,
                    child: Transform.translate(
                      offset: Offset(offset, 0),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          for (var r = 0; r < repeats; r++)
                            for (var i = 0; i < items.length; i++)
                              Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  SizedBox(
                                    width: widths[i],
                                    child: Text(
                                      items[i],
                                      maxLines: 1,
                                      softWrap: false,
                                      style: serifItems.contains(i)
                                          ? style.copyWith(
                                              fontFamily: editorialSerif,
                                              fontStyle: FontStyle.italic,
                                              fontWeight: FontWeight.w400,
                                              letterSpacing: -0.01 * fontSize,
                                            )
                                          : style,
                                    ),
                                  ),
                                  if (i < items.length - 1)
                                    Padding(
                                      padding: EdgeInsets.only(
                                        right: fontSize * 0.62,
                                      ),
                                      child: Container(
                                        width: fontSize * 0.22,
                                        height: fontSize * 0.22,
                                        color: accent,
                                      ),
                                    ),
                                ],
                              ),
                        ],
                      ),
                    ),
                  );
                },
              );
            },
          ),
        ),
      ),
    );
  }
}

class EditorialManifesto extends StatelessWidget {
  const EditorialManifesto({
    super.key,
    required this.en,
    required this.scrollController,
    required this.headline,
    required this.summary,
    this.liquidPhase,
  });

  final bool en;
  final ScrollController scrollController;
  final String headline;
  final String summary;
  final Animation<double>? liquidPhase;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.extension<EditorialStyle>()!;
    final width = MediaQuery.sizeOf(context).width;
    final compact = width < 760;
    final fontSize = compact ? 34.0 : (width >= 1180 ? 66.0 : 50.0);
    final base = TextStyle(
      fontFamily: 'Mona Sans',
      fontSize: fontSize,
      height: 1.14,
      fontWeight: FontWeight.w600,
      letterSpacing: -0.025 * fontSize,
      color: theme.brightness == Brightness.dark ? colors.ink : colors.paper,
    );

    Widget highlight(String text) => Stack(
      alignment: Alignment.centerLeft,
      children: [
        Positioned(
          left: -fontSize * 0.05,
          right: -fontSize * 0.05,
          bottom: 0,
          height: fontSize * 0.88,
          child: ColoredBox(color: colors.lime),
        ),
        Text(
          text,
          style: base.copyWith(
            fontFamily: editorialSerif,
            fontStyle: FontStyle.italic,
            fontWeight: FontWeight.w400,
            color: colors.onLime,
          ),
        ),
      ],
    );

    final statement = Text.rich(
      TextSpan(
        style: base,
        children: en
            ? [
                const TextSpan(
                  text: 'I design and build digital experiences that are ',
                ),
                WidgetSpan(
                  alignment: PlaceholderAlignment.baseline,
                  baseline: TextBaseline.alphabetic,
                  child: highlight('user-centered'),
                ),
                const TextSpan(text: ', '),
                WidgetSpan(
                  alignment: PlaceholderAlignment.baseline,
                  baseline: TextBaseline.alphabetic,
                  child: highlight('data-driven'),
                ),
                const TextSpan(
                  text:
                      ', and precise in the details — from research to release.',
                ),
              ]
            : [
                const TextSpan(
                  text: 'Saya merancang dan membangun pengalaman digital yang ',
                ),
                WidgetSpan(
                  alignment: PlaceholderAlignment.baseline,
                  baseline: TextBaseline.alphabetic,
                  child: highlight('user-centered'),
                ),
                const TextSpan(text: ', '),
                WidgetSpan(
                  alignment: PlaceholderAlignment.baseline,
                  baseline: TextBaseline.alphabetic,
                  child: highlight('data-driven'),
                ),
                const TextSpan(
                  text: ', dan rapi di detail — dari riset sampai rilis.',
                ),
              ],
      ),
    );

    return EditorialLiquidSurface(
      backgroundColor: colors.darkOlive,
      liquidColor: colors.lime,
      phase: liquidPhase,
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          compact ? 20 : 48,
          compact ? 64 : 128,
          compact ? 20 : 48,
          compact ? 64 : 128,
        ),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1440),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Text(
                        '(01) ${en ? 'MANIFESTO' : 'MANIFESTO'}',
                        style: editorialMetaStyle(colors, color: colors.lime),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Flexible(
                      child: Text(
                        'JAKARTA / 2026',
                        textAlign: TextAlign.end,
                        style: editorialMetaStyle(
                          colors,
                          color: theme.brightness == Brightness.dark
                              ? colors.ink
                              : colors.paper.withValues(alpha: .62),
                        ),
                      ),
                    ),
                  ],
                ),
                SizedBox(height: compact ? 40 : 72),
                EditorialReveal(
                  controller: scrollController,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Container(width: 24, height: 1, color: colors.lime),
                          const SizedBox(width: 10),
                          Flexible(
                            child: Text(
                              headline,
                              style: editorialMetaStyle(
                                colors,
                                color: colors.lime,
                                size: 12,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 20),
                      ConstrainedBox(
                        constraints: BoxConstraints(
                          maxWidth: compact ? width : width * 0.82,
                        ),
                        child: statement,
                      ),
                    ],
                  ),
                ),
                SizedBox(height: compact ? 40 : 72),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            summary,
                            style: TextStyle(
                              fontFamily: 'Mona Sans',
                              fontSize: compact ? 15 : 17,
                              height: 1.55,
                              color: theme.brightness == Brightness.dark
                                  ? colors.ink.withValues(alpha: .82)
                                  : colors.paper.withValues(alpha: .82),
                            ),
                          ),
                          const SizedBox(height: 28),
                          Text(
                            'Wryck',
                            style: TextStyle(
                              fontFamily: editorialSerif,
                              fontStyle: FontStyle.italic,
                              fontSize: compact ? 40 : 56,
                              height: 1,
                              color: colors.lime,
                            ),
                          ),
                        ],
                      ),
                    ),
                    if (!compact) ...[
                      const SizedBox(width: 48),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          SizedBox(
                            width: 240,
                            height: 300,
                            child: Image.asset(
                              'assets/redesign/editorial_teal/photos/IMG20260908121115.jpg',
                              fit: BoxFit.cover,
                              alignment: const Alignment(0, -0.2),
                              errorBuilder: (_, _, _) => ColoredBox(
                                color: colors.paper.withValues(alpha: .12),
                              ),
                            ),
                          ),
                          const SizedBox(height: 12),
                          Text(
                            'KAMPUS / 2026',
                            style: editorialMetaStyle(
                              colors,
                              color: theme.brightness == Brightness.dark
                                  ? colors.ink
                                  : colors.paper.withValues(alpha: .55),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _GalleryShot {
  const _GalleryShot({
    required this.asset,
    required this.caption,
    required this.place,
    this.alignment = Alignment.center,
  });

  final String asset;
  final String caption;
  final String place;
  final Alignment alignment;
}

const _galleryShots = <_GalleryShot>[
  _GalleryShot(
    asset: 'assets/redesign/editorial_teal/photos/IMG-20250921-WA0010.jpg',
    caption: 'Potret, 2025',
    place: '01',
    alignment: Alignment(0, -0.35),
  ),
  _GalleryShot(
    asset: 'assets/redesign/editorial_teal/photos/IMG-20260627-WA0146.jpg',
    caption: 'Perjalanan, 2026',
    place: '02',
    alignment: Alignment(0, -0.05),
  ),
  _GalleryShot(
    asset: 'assets/redesign/editorial_teal/photos/IMG-20260622-WA0000.jpg',
    caption: 'Kampus, 2026',
    place: '03',
    alignment: Alignment(0, -0.25),
  ),
];

class _GalleryPoster extends StatelessWidget {
  const _GalleryPoster({required this.en, required this.height});

  final bool en;
  final double height;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).extension<EditorialStyle>()!;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          height: height,
          width: double.infinity,
          color: colors.lime,
          padding: const EdgeInsets.all(18),
          child: Stack(
            children: [
              Align(
                alignment: Alignment.topLeft,
                child: Text(
                  'WRYCK / 04',
                  style: editorialMetaStyle(colors, color: colors.onLime),
                ),
              ),
              Center(
                child: Text(
                  'W',
                  style: TextStyle(
                    fontFamily: editorialSerif,
                    fontStyle: FontStyle.italic,
                    fontSize: height * .74,
                    height: .8,
                    color: colors.onLime,
                  ),
                ),
              ),
              Align(
                alignment: Alignment.bottomLeft,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(width: 44, height: 2, color: colors.onLime),
                    const SizedBox(height: 10),
                    Text(
                      'JAKARTA\n6°12′S 106°49′E',
                      style: editorialMetaStyle(colors, color: colors.onLime),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 10),
        Text(
          en ? '04  —  Poster, 2026' : '04  —  Poster, 2026',
          style: editorialMetaStyle(colors),
        ),
      ],
    );
  }
}

class EditorialGallery extends StatelessWidget {
  const EditorialGallery({
    super.key,
    required this.en,
    required this.scrollController,
    this.liquidPhase,
  });

  final bool en;
  final ScrollController scrollController;
  final Animation<double>? liquidPhase;

  Widget _frame(
    BuildContext context,
    _GalleryShot shot, {
    required double height,
  }) {
    final theme = Theme.of(context);
    final colors = theme.extension<EditorialStyle>()!;
    final captionColor = theme.brightness == Brightness.dark
        ? colors.ink
        : colors.muted;
    final image = Image.asset(
      shot.asset,
      semanticLabel: shot.caption,
      fit: BoxFit.cover,
      alignment: shot.alignment,
      errorBuilder: (_, _, _) =>
          ColoredBox(color: colors.muted.withValues(alpha: .15)),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(height: height, width: double.infinity, child: image),
        const SizedBox(height: 10),
        Wrap(
          spacing: 12,
          runSpacing: 6,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            Text(
              shot.place,
              style: editorialMetaStyle(colors, color: colors.ink),
            ),
            Container(width: 18, height: 1, color: colors.muted),
            Text(
              shot.caption,
              style: editorialMetaStyle(colors, color: captionColor),
            ),
          ],
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.extension<EditorialStyle>()!;
    final width = MediaQuery.sizeOf(context).width;
    final compact = width < 760;
    final metadataColor = theme.brightness == Brightness.dark
        ? colors.ink
        : colors.muted;

    return EditorialLiquidSurface(
      backgroundColor: colors.paper,
      liquidColor: colors.accent,
      phase: liquidPhase,
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          compact ? 20 : 48,
          compact ? 56 : 96,
          compact ? 20 : 48,
          compact ? 56 : 96,
        ),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1440),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Wrap(
                  alignment: WrapAlignment.spaceBetween,
                  crossAxisAlignment: WrapCrossAlignment.end,
                  spacing: 16,
                  runSpacing: 8,
                  children: [
                    Text(
                      '(02) ${en ? 'GALLERY' : 'GALERI'}',
                      style: editorialMetaStyle(colors, color: colors.ink),
                    ),
                    Text(
                      en ? 'SELECTED MOMENTS' : 'MOMEN PILIHAN',
                      style: editorialMetaStyle(colors, color: metadataColor),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Wrap(
                  alignment: WrapAlignment.spaceBetween,
                  spacing: 16,
                  runSpacing: 6,
                  children: [
                    Text(
                      en
                          ? 'A contact sheet of places, work, and the person behind it.'
                          : 'Contact sheet: tempat, proses, dan sosok di balik karya.',
                      style: TextStyle(
                        fontFamily: 'Mona Sans',
                        fontSize: compact ? 15 : 17,
                        height: 1.5,
                        color: metadataColor,
                      ),
                    ),
                    Text(
                      en ? 'JAKARTA / 2026' : 'JAKARTA / 2026',
                      style: editorialMetaStyle(
                        colors,
                        color: metadataColor,
                        size: 10,
                      ),
                    ),
                  ],
                ),
                SizedBox(height: compact ? 32 : 56),
                if (compact)
                  Column(
                    children: [
                      _frame(context, _galleryShots[0], height: 280),
                      const SizedBox(height: 28),
                      Padding(
                        padding: const EdgeInsets.only(left: 28),
                        child: _frame(context, _galleryShots[1], height: 300),
                      ),
                      const SizedBox(height: 28),
                      _GalleryPoster(en: en, height: 320),
                      const SizedBox(height: 28),
                      Padding(
                        padding: const EdgeInsets.only(left: 28),
                        child: _frame(context, _galleryShots[2], height: 340),
                      ),
                    ],
                  )
                else
                  Column(
                    children: [
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            flex: 56,
                            child: EditorialReveal(
                              controller: scrollController,
                              child: _frame(
                                context,
                                _galleryShots[0],
                                height: 560,
                              ),
                            ),
                          ),
                          const SizedBox(width: 24),
                          Expanded(
                            flex: 44,
                            child: Padding(
                              padding: const EdgeInsets.only(top: 84),
                              child: EditorialReveal(
                                controller: scrollController,
                                delay: const Duration(milliseconds: 90),
                                child: _GalleryPoster(en: en, height: 440),
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 48),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Spacer(flex: 8),
                          Expanded(
                            flex: 44,
                            child: EditorialReveal(
                              controller: scrollController,
                              child: _frame(
                                context,
                                _galleryShots[1],
                                height: 360,
                              ),
                            ),
                          ),
                          const SizedBox(width: 24),
                          Expanded(
                            flex: 48,
                            child: Padding(
                              padding: const EdgeInsets.only(top: 56),
                              child: EditorialReveal(
                                controller: scrollController,
                                delay: const Duration(milliseconds: 80),
                                child: _frame(
                                  context,
                                  _galleryShots[2],
                                  height: 440,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class EditorialGateways extends StatelessWidget {
  const EditorialGateways({
    super.key,
    required this.en,
    required this.onOpenWork,
    required this.onOpenPersonal,
  });

  final bool en;
  final VoidCallback onOpenWork;
  final VoidCallback onOpenPersonal;

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final textScale = MediaQuery.textScalerOf(context).scale(1);
    final compact = width < 900 || textScale >= 1.5;
    final panelHeight = math.max(
      compact ? 700.0 : 520.0,
      (compact ? 700.0 : 520.0) * textScale,
    );

    Widget panel({
      required String index,
      required String title,
      required String subtitle,
      required bool dark,
      required VoidCallback onTap,
      String? image,
    }) {
      return _GatewayPanel(
        index: index,
        title: title,
        subtitle: subtitle,
        dark: dark,
        height: panelHeight,
        compact: compact,
        largeText: textScale >= 1.5,
        onTap: onTap,
        image: image,
      );
    }

    final children = [
      panel(
        index: '01',
        title: en ? 'WORK' : 'KARYA',
        subtitle: en
            ? 'Projects, internship, and the craft behind them.'
            : 'Proyek, internship, dan proses di baliknya.',
        dark: false,
        onTap: onOpenWork,
        image: 'assets/redesign/editorial_teal/portraits/line-art-dark.png',
      ),
      panel(
        index: '02',
        title: en ? 'PERSONAL' : 'PERSONAL',
        subtitle: en
            ? 'The moments, places, and person behind the work.'
            : 'Momen, tempat, dan sosok di balik karya.',
        dark: true,
        onTap: onOpenPersonal,
        image: 'assets/redesign/editorial_teal/photos/IMG-20260628-WA0039.jpg',
      ),
    ];

    return compact
        ? Column(children: children)
        : Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              for (var i = 0; i < children.length; i++) ...[
                Expanded(child: children[i]),
                if (i == 0) const SizedBox(width: 2),
              ],
            ],
          );
  }
}

class _GatewayPanel extends StatefulWidget {
  const _GatewayPanel({
    required this.index,
    required this.title,
    required this.subtitle,
    required this.dark,
    required this.height,
    required this.compact,
    required this.largeText,
    required this.onTap,
    this.image,
  });

  final String index;
  final String title;
  final String subtitle;
  final bool dark;
  final double height;
  final bool compact;
  final bool largeText;
  final VoidCallback onTap;
  final String? image;

  @override
  State<_GatewayPanel> createState() => _GatewayPanelState();
}

class _GatewayPanelState extends State<_GatewayPanel> {
  bool _hover = false;
  bool _focused = false;

  bool get _emphasized => _hover || _focused;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.extension<EditorialStyle>()!;
    final background = widget.dark ? colors.darkOlive : colors.paper;
    final foreground = widget.dark ? const Color(0xfff4f4ed) : colors.ink;

    final reduceMotion = reducedMotion(context);
    final duration = reduceMotion
        ? Duration.zero
        : const Duration(milliseconds: 240);

    return MouseRegion(
      onEnter: (_) => setState(() => _hover = true),
      onExit: (_) => setState(() => _hover = false),
      cursor: SystemMouseCursors.click,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: widget.onTap,
          onFocusChange: (focused) => setState(() => _focused = focused),
          child: Semantics(
            button: true,
            label: '${widget.title}. ${widget.subtitle}',
            child: ExcludeSemantics(
              child: AnimatedContainer(
                duration: duration,
                height: widget.height,
                color: background,
                foregroundDecoration: (_focused && !reduceMotion)
                    ? BoxDecoration(
                        border: Border.all(color: colors.lime, width: 3),
                      )
                    : null,
                child: Stack(
                  children: [
                    if (widget.image != null)
                      Positioned.fill(
                        child: AnimatedOpacity(
                          opacity: _emphasized ? .28 : .22,
                          duration: reduceMotion
                              ? Duration.zero
                              : const Duration(milliseconds: 320),
                          child: Image.asset(
                            widget.image!,
                            fit: BoxFit.cover,
                            alignment: const Alignment(0, -0.3),
                            errorBuilder: (_, _, _) => const SizedBox.shrink(),
                          ),
                        ),
                      ),
                    Positioned.fill(
                      child: Padding(
                        padding: EdgeInsets.all(widget.compact ? 24 : 40),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            if (widget.largeText)
                              SizedBox(
                                height: widget.compact ? 120 : 160,
                                child: Align(
                                  alignment: Alignment.topRight,
                                  child: Text(
                                    widget.index,
                                    style: editorialMetaStyle(
                                      colors,
                                      color: widget.dark
                                          ? colors.lime
                                          : colors.ink,
                                    ),
                                  ),
                                ),
                              ),
                            if (!widget.largeText)
                              Row(
                                children: [
                                  Text(
                                    widget.index,
                                    style: editorialMetaStyle(
                                      colors,
                                      color: widget.dark
                                          ? colors.lime
                                          : colors.ink,
                                    ),
                                  ),
                                  const Spacer(),
                                  AnimatedRotation(
                                    turns: _emphasized ? -0.125 : 0,
                                    duration: duration,
                                    child: Icon(
                                      Icons.arrow_outward,
                                      color: widget.dark
                                          ? colors.lime
                                          : colors.ink,
                                      size: 20,
                                    ),
                                  ),
                                ],
                              ),
                            const Spacer(),
                            Text(
                              widget.title,
                              style: TextStyle(
                                fontFamily: 'Mona Sans',
                                fontSize: widget.compact ? 48 : 84,
                                height: 0.9,
                                fontWeight: FontWeight.w800,
                                letterSpacing: -3,
                                color: foreground,
                              ),
                            ),
                            const SizedBox(height: 14),
                            ConstrainedBox(
                              constraints: const BoxConstraints(maxWidth: 320),
                              child: Text(
                                widget.subtitle,
                                style: TextStyle(
                                  fontFamily: 'Mona Sans',
                                  fontSize: 15,
                                  height: 1.45,
                                  color: foreground,
                                ),
                              ),
                            ),
                            const SizedBox(height: 18),
                            AnimatedContainer(
                              duration: duration,
                              width: _emphasized ? 96 : 40,
                              height: 2,
                              color: colors.lime,
                            ),
                          ],
                        ),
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

class EditorialStat {
  const EditorialStat(this.value, this.label, this.labelEn, {this.pad = 2});
  final String value;
  final String label;
  final String labelEn;
  final int pad;
}

const editorialStats = <EditorialStat>[
  EditorialStat('9', 'PROYEK', 'PROJECTS'),
  EditorialStat('1', 'INTERNSHIP', 'INTERNSHIP'),
  EditorialStat('5', 'SERTIFIKASI', 'CERTIFICATES'),
  EditorialStat('4', 'TAHUN', 'YEARS'),
];

class EditorialStats extends StatelessWidget {
  const EditorialStats({
    super.key,
    required this.en,
    this.stats = editorialStats,
    this.liquidPhase,
  });

  final bool en;
  final List<EditorialStat> stats;
  final Animation<double>? liquidPhase;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.extension<EditorialStyle>()!;
    final width = MediaQuery.sizeOf(context).width;
    final compact = width < 760;
    final labelColor = colors.paper;

    return EditorialLiquidSurface(
      backgroundColor: colors.ink,
      liquidColor: theme.brightness == Brightness.dark
          ? colors.accent
          : colors.secondaryAccent,
      phase: liquidPhase,
      child: Padding(
        padding: EdgeInsets.symmetric(
          horizontal: compact ? 20 : 48,
          vertical: compact ? 56 : 96,
        ),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1440),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  en ? '(05) BY THE NUMBERS' : '(05) DALAM ANGKA',
                  style: editorialMetaStyle(colors, color: colors.paper),
                ),
                SizedBox(height: compact ? 28 : 48),
                if (compact)
                  Wrap(
                    spacing: 24,
                    runSpacing: 32,
                    children: [
                      for (final stat in stats)
                        SizedBox(
                          width: (width - 40 - 24) / 2,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              TweenAnimationBuilder<double>(
                                tween: Tween(
                                  begin: 0,
                                  end: double.parse(stat.value),
                                ),
                                duration: reducedMotion(context)
                                    ? Duration.zero
                                    : const Duration(milliseconds: 1100),
                                curve: Curves.easeOutCubic,
                                builder: (context, value, _) => Text(
                                  value.round().toString().padLeft(
                                    stat.pad,
                                    '0',
                                  ),
                                  style: TextStyle(
                                    fontFamily: 'Mona Sans',
                                    fontSize: 56,
                                    height: 0.9,
                                    fontWeight: FontWeight.w800,
                                    letterSpacing: -3,
                                    color: colors.paper,
                                  ),
                                ),
                              ),
                              const SizedBox(height: 10),
                              Text(
                                en ? stat.labelEn : stat.label,
                                style: editorialMetaStyle(
                                  colors,
                                  color: labelColor,
                                ),
                              ),
                            ],
                          ),
                        ),
                    ],
                  )
                else
                  Wrap(
                    spacing: 24,
                    runSpacing: 32,
                    children: [
                      for (final stat in stats)
                        SizedBox(
                          width: math.min((width - 64) / 2, 280),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              TweenAnimationBuilder<double>(
                                tween: Tween(
                                  begin: 0,
                                  end: double.parse(stat.value),
                                ),
                                duration: reducedMotion(context)
                                    ? Duration.zero
                                    : const Duration(milliseconds: 1100),
                                curve: Curves.easeOutCubic,
                                builder: (context, value, _) => Text(
                                  value.round().toString().padLeft(
                                    stat.pad,
                                    '0',
                                  ),
                                  style: TextStyle(
                                    fontFamily: 'Mona Sans',
                                    fontSize: 64,
                                    height: .86,
                                    fontWeight: FontWeight.w800,
                                    letterSpacing: -3,
                                    color: colors.paper,
                                  ),
                                ),
                              ),
                              const SizedBox(height: 10),
                              Text(
                                en ? stat.labelEn : stat.label,
                                style: editorialMetaStyle(
                                  colors,
                                  color: labelColor,
                                ),
                              ),
                            ],
                          ),
                        ),
                    ],
                  ),
                const SizedBox(height: 28),
                Text(
                  en
                      ? 'Based on the current portfolio archive.'
                      : 'Berdasarkan arsip portofolio saat ini.',
                  style: TextStyle(
                    fontFamily: 'Mona Sans',
                    fontSize: 13,
                    color: theme.brightness == Brightness.dark
                        ? colors.paper
                        : colors.paper.withValues(alpha: .5),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class EditorialCta extends StatelessWidget {
  const EditorialCta({
    super.key,
    required this.en,
    required this.onViewProjects,
    required this.onOpenCv,
    this.portraitAsset =
        'assets/redesign/editorial_teal/portraits/portrait-desktop.png',
  });

  final bool en;
  final VoidCallback onViewProjects;
  final VoidCallback onOpenCv;
  final String portraitAsset;

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final textScale = MediaQuery.textScalerOf(context).scale(1);
    final compact = width < 900 || textScale >= 1.35;

    const accent = Color(0xffd2ff00);
    const panel = Color(0xff111112);
    return ColoredBox(
      color: accent,
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          compact ? 20 : 48,
          compact ? 24 : 48,
          compact ? 20 : 48,
          compact ? 24 : 48,
        ),
        child: Container(
          decoration: BoxDecoration(
            color: panel,
            border: Border.all(color: accent, width: compact ? 6 : 10),
          ),
          child: Padding(
            padding: EdgeInsets.fromLTRB(
              compact ? 16 : 36,
              compact ? 28 : 48,
              compact ? 16 : 36,
              compact ? 28 : 48,
            ),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 1440),
                child: compact
                    ? Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _headline(context, compact),
                          const SizedBox(height: 28),
                          _actions(context),
                        ],
                      )
                    : Row(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Expanded(child: _headline(context, compact)),
                          const SizedBox(width: 48),
                          _actions(context),
                        ],
                      ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _headline(BuildContext context, bool compact) {
    final colors = Theme.of(context).extension<EditorialStyle>()!;
    const panelText = Color(0xfff4f4ed);
    final width = MediaQuery.sizeOf(context).width;
    final size = compact ? 52.0 : editorialDisplayL(width);
    final portraitWidth = (width * .18).clamp(160.0, 220.0).toDouble();
    final portraitHeight = portraitWidth * 1.14;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Text(
                en ? '(06) PROCESS' : '(06) PROSES',
                style: editorialMetaStyle(colors, color: colors.lime),
              ),
            ),
            if (!compact) ...[
              const SizedBox(width: 24),
              SizedBox(
                key: const ValueKey('editorial-cta-portrait'),
                width: portraitWidth,
                height: portraitHeight,
                child: ClipRect(
                  child: Image.asset(
                    portraitAsset,
                    fit: BoxFit.cover,
                    alignment: const Alignment(0, -.1),
                    excludeFromSemantics: true,
                    errorBuilder: (_, _, _) =>
                        ColoredBox(color: colors.darkOlive),
                  ),
                ),
              ),
            ],
          ],
        ),
        const SizedBox(height: 20),
        Text.rich(
          TextSpan(
            style: TextStyle(
              fontFamily: 'Mona Sans',
              fontSize: size,
              height: 0.9,
              fontWeight: FontWeight.w800,
              letterSpacing: -0.035 * size,
              color: panelText,
            ),
            children: [
              TextSpan(text: en ? 'FROM IDEA\n' : 'DARI IDE\n'),
              TextSpan(
                text: en ? 'to release.' : 'ke rilis.',
                style: const TextStyle(
                  fontFamily: editorialSerif,
                  fontStyle: FontStyle.italic,
                  fontWeight: FontWeight.w400,
                  letterSpacing: -0.01,
                  color: Color(0xfff4f4ed),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 18),
        Text(
          en
              ? 'A portfolio is only useful if it shows the thinking behind the work. Start with the projects, then the process.'
              : 'Portofolio hanya berguna kalau menunjukkan cara berpikir di balik karyanya. Mulai dari proyek, lalu prosesnya.',
          style: TextStyle(
            fontFamily: 'Mona Sans',
            fontSize: compact ? 16 : 19,
            height: 1.45,
            color: panelText,
          ),
        ),
      ],
    );
  }

  Widget _actions(BuildContext context) {
    final colors = Theme.of(context).extension<EditorialStyle>()!;
    const panel = Color(0xff111112);
    const foreground = Color(0xfff4f4ed);
    final compact =
        MediaQuery.sizeOf(context).width < 900 ||
        MediaQuery.textScalerOf(context).scale(1) >= 1.35;
    final button = FilledButton.styleFrom(
      backgroundColor: panel,
      foregroundColor: foreground,
      minimumSize: const Size(44, 52),
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.all(Radius.circular(2)),
      ),
    );
    final outline = OutlinedButton.styleFrom(
      foregroundColor: colors.lime,
      minimumSize: const Size(44, 52),
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
      side: BorderSide(color: colors.lime),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.all(Radius.circular(2)),
      ),
    );
    final children = <Widget>[
      FilledButton(
        key: const ValueKey('editorial-cta-work'),
        style: button,
        onPressed: onViewProjects,
        child: Text(en ? 'See the work' : 'Lihat karya'),
      ),
      OutlinedButton(
        key: const ValueKey('editorial-cta-cv'),
        style: outline,
        onPressed: onOpenCv,
        child: Text(en ? 'Download CV' : 'Unduh CV'),
      ),
    ];
    return compact
        ? Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [children[0], const SizedBox(height: 12), children[1]],
          )
        : Row(
            mainAxisSize: MainAxisSize.min,
            children: [children[0], const SizedBox(width: 12), children[1]],
          );
  }
}
