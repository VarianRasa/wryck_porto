import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/gestures.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../controllers/portfolio_controller.dart';
import '../../data/portfolio_content.dart'
    show portfolioEntryBySlug, projectFilters;
import '../../models/portfolio_models.dart';
import '../../theme/editorial_theme.dart';
import '../motion.dart';
import 'editorial_chapters.dart';
import 'editorial_liquid_surface.dart';
import 'editorial_hero.dart';
import 'editorial_social.dart';

String _statusText(String? message, {required bool en}) {
  if (message == null) {
    return en ? 'Refreshing portfolio…' : 'Memuat pembaruan…';
  }
  if (message == 'Konten dimuat dari Firestore.') {
    return en ? 'Content loaded from Firestore.' : message;
  }
  return message;
}

/// Small transient status line. It disappears on its own so a successful
/// background load does not leave a permanent bar above the hero.
class _StatusBanner extends StatefulWidget {
  const _StatusBanner({super.key, required this.text});

  final String text;

  @override
  State<_StatusBanner> createState() => _StatusBannerState();
}

class _StatusBannerState extends State<_StatusBanner> {
  bool _visible = true;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer(const Duration(seconds: 4), () {
      if (mounted) setState(() => _visible = false);
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedSwitcher(
    duration: reducedMotion(context)
        ? Duration.zero
        : const Duration(milliseconds: 320),
    child: _visible
        ? Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 6),
            child: Align(
              alignment: Alignment.centerLeft,
              child: Semantics(
                liveRegion: true,
                child: Text(
                  widget.text,
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ),
            ),
          )
        : const SizedBox.shrink(),
  );
}

class EditorialHome extends StatefulWidget {
  const EditorialHome({
    super.key,
    required this.controller,
    required this.scrollController,
    required this.searchController,
    required this.headline,
    required this.summary,
    required this.onOpenCv,
    required this.onContact,
    required this.onCopyEmail,
    required this.onOpenLinkedIn,
    required this.onOpenSocial,
    required this.onViewProfile,
    required this.contents,
  });

  final PortfolioController controller;
  final ScrollController scrollController;
  final TextEditingController searchController;
  final String headline, summary;
  final VoidCallback onOpenCv, onContact, onCopyEmail, onOpenLinkedIn;
  final ValueChanged<Uri> onOpenSocial;
  final VoidCallback onViewProfile;
  final Map<String, Widget> contents;

  @override
  State<EditorialHome> createState() => _EditorialHomeState();
}

class _EditorialHomeState extends State<EditorialHome>
    with TickerProviderStateMixin, WidgetsBindingObserver {
  static const _sectionIds = [
    'home',
    'projects',
    'about',
    'skills',
    'career',
    'contact',
  ];
  final _anchors = {
    for (final id in _sectionIds) id: GlobalKey(debugLabel: 'section-$id'),
  };
  late final AnimationController _splashController;
  late final AnimationController _liquidController;
  final ValueNotifier<PortraitSettings> _portraitSettings = ValueNotifier(
    const PortraitSettings(),
  );
  bool _appResumed = true;
  bool _showSplash = true;

  bool get _en => widget.controller.language == PortfolioLanguage.en;
  String _text(String id, String en) => _en ? en : id;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _splashController =
        AnimationController(
          vsync: this,
          duration: const Duration(milliseconds: 1450),
        )..addStatusListener((status) {
          if (status == AnimationStatus.completed && mounted) {
            setState(() => _showSplash = false);
          }
        });
    _liquidController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 34),
    );
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !_showSplash) return;
      if (reducedMotion(context)) {
        setState(() => _showSplash = false);
      } else {
        _splashController.forward();
      }
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _syncLiquidMotion();
    if (_showSplash && reducedMotion(context)) {
      _splashController.stop();
      _showSplash = false;
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _splashController.dispose();
    _liquidController.dispose();
    _portraitSettings.dispose();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    _appResumed = state == AppLifecycleState.resumed;
    _syncLiquidMotion();
  }

  void _syncLiquidMotion() {
    final shouldAnimate =
        kIsWeb &&
        _appResumed &&
        TickerMode.valuesOf(context).enabled &&
        !reducedMotion(context);
    if (shouldAnimate && !_liquidController.isAnimating) {
      _liquidController.repeat();
    } else if (!shouldAnimate && _liquidController.isAnimating) {
      _liquidController
        ..stop()
        ..value = 0;
    }
  }

  Color _liquidColorForSection(
    String id,
    EditorialStyle colors,
    Brightness brightness,
  ) {
    final dark = brightness == Brightness.dark;
    return switch (id) {
      'projects' => dark ? colors.lime : colors.accent,
      'about' => dark ? colors.accent : colors.muted,
      'skills' => dark ? colors.secondaryAccent : colors.darkOlive,
      'career' => dark ? colors.muted : colors.accent,
      _ => colors.accent,
    };
  }

  void _setPortraitSettings(PortraitSettings settings) {
    if (_portraitSettings.value != settings) {
      _portraitSettings.value = settings;
      setState(() {});
    }
  }

  Future<void> _scrollTo(String id) async {
    final target = _anchors[id]?.currentContext;
    if (target == null) return;
    final reduceMotion = reducedMotion(context);
    await Scrollable.ensureVisible(
      target,
      duration: reduceMotion
          ? Duration.zero
          : const Duration(milliseconds: 720),
      curve: Curves.easeInOutCubic,
      alignment: id == 'contact' ? 0.08 : 0,
    );
  }

  Widget _section({
    required String id,
    required String title,
    required String subtitle,
    required Widget child,
  }) {
    final compact = MediaQuery.sizeOf(context).width < 640;
    final theme = Theme.of(context);
    final dark = theme.brightness == Brightness.dark;
    final darkSection = dark;
    final colors = theme.extension<EditorialStyle>()!;
    final sectionBackground = darkSection ? colors.darkOlive : colors.paper;
    final sectionForeground = darkSection ? colors.secondaryAccent : colors.ink;
    final sectionText = darkSection
        ? colors.ink
        : theme.colorScheme.onSurfaceVariant;
    return KeyedSubtree(
      key: _anchors[id],
      child: KeyedSubtree(
        key: ValueKey('editorial-section-$id'),
        child: EditorialLiquidSurface(
          backgroundColor: sectionBackground,
          liquidColor: _liquidColorForSection(id, colors, theme.brightness),
          phase: _liquidController,
          child: Padding(
            padding: EdgeInsets.fromLTRB(
              compact ? 18 : 48,
              compact ? 34 : 64,
              compact ? 18 : 48,
              compact ? 36 : 68,
            ),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 1240),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Wrap(
                      crossAxisAlignment: WrapCrossAlignment.end,
                      spacing: 16,
                      runSpacing: 8,
                      children: [
                        Text(
                          title,
                          style: theme.textTheme.displaySmall?.copyWith(
                            fontWeight: FontWeight.w900,
                            height: .95,
                            color: sectionForeground,
                          ),
                        ),
                      ],
                    ),
                    ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 760),
                      child: Text(
                        subtitle,
                        style: theme.textTheme.bodyLarge?.copyWith(
                          color: sectionText,
                        ),
                      ),
                    ),
                    const SizedBox(height: 24),
                    child,
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  void _skipSplash() {
    if (!_showSplash) return;
    _splashController.stop();
    setState(() => _showSplash = false);
  }

  @override
  Widget build(BuildContext context) {
    final controller = widget.controller;
    final reduceMotion = reducedMotion(context);
    return Scaffold(
      key: const ValueKey('editorial-home'),
      body: SafeArea(
        child: Stack(
          children: [
            Positioned.fill(
              child: IgnorePointer(
                child: AnimatedBuilder(
                  animation: widget.scrollController,
                  builder: (context, _) => CustomPaint(
                    painter: _EditorialContourPainter(
                      offset:
                          reduceMotion || !widget.scrollController.hasClients
                          ? 0
                          : widget.scrollController.offset,
                      color: Theme.of(context).colorScheme.primary,
                    ),
                  ),
                ),
              ),
            ),
            Column(
              children: [
                if (controller.isBusy || controller.statusMessage != null)
                  _StatusBanner(
                    key: ValueKey(
                      _statusText(controller.statusMessage, en: _en),
                    ),
                    text: _statusText(controller.statusMessage, en: _en),
                  ),
                Expanded(
                  child: SingleChildScrollView(
                    key: const ValueKey('portfolio-scroll-view'),
                    controller: widget.scrollController,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        KeyedSubtree(
                          key: _anchors['home'],
                          child: KeyedSubtree(
                            key: const ValueKey('editorial-section-home'),
                            child: ColoredBox(
                              color: Theme.of(context).colorScheme.surface,
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  _ScrollHero(
                                    scrollController: widget.scrollController,
                                    controller: controller,
                                    settings: _portraitSettings.value,
                                    onSettingsChanged: _setPortraitSettings,
                                    onOpenCv: widget.onOpenCv,
                                    onContact: widget.onContact,
                                    searchController: widget.searchController,
                                    onNavigate: _scrollTo,
                                    onOpenProject: (entry) =>
                                        Navigator.of(context).pushNamed(
                                          '/projects/${entry.slug}${_en ? '?lang=en' : ''}',
                                        ),
                                    portraitSettings: _portraitSettings,
                                  ),
                                  EditorialMarquee(
                                    controller: widget.scrollController,
                                    height:
                                        MediaQuery.sizeOf(context).width < 760
                                        ? 76
                                        : 132,
                                    background: Theme.of(
                                      context,
                                    ).colorScheme.surface,
                                    foreground: Theme.of(
                                      context,
                                    ).colorScheme.onSurface,
                                    accent: Theme.of(
                                      context,
                                    ).colorScheme.secondary,
                                    serifItems: const {1, 4},
                                    items: _en
                                        ? const [
                                            'INFORMATION SYSTEMS',
                                            'UI/UX',
                                            'MOBILE',
                                            'WEB',
                                            'DATA',
                                            'JAKARTA',
                                          ]
                                        : const [
                                            'SISTEM INFORMASI',
                                            'UI/UX',
                                            'MOBILE',
                                            'WEB',
                                            'DATA',
                                            'JAKARTA',
                                          ],
                                  ),
                                  EditorialViewport(
                                    child: EditorialManifesto(
                                      en: _en,
                                      scrollController: widget.scrollController,
                                      liquidPhase: _liquidController,
                                      headline: widget.headline,
                                      summary: widget.summary,
                                    ),
                                  ),
                                  EditorialViewport(
                                    child: EditorialGallery(
                                      en: _en,
                                      scrollController: widget.scrollController,
                                      liquidPhase: _liquidController,
                                    ),
                                  ),
                                  EditorialViewport(
                                    child: EditorialGateways(
                                      en: _en,
                                      onOpenWork: () => _scrollTo('projects'),
                                      onOpenPersonal: () => _scrollTo('about'),
                                    ),
                                  ),
                                  _FeaturedWork(
                                    controller: controller,
                                    onViewProjects: () => _scrollTo('projects'),
                                    en: _en,
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                        _section(
                          id: 'projects',
                          title: _text('KARYA', 'WORK'),
                          subtitle: _text(
                            'Daftar proyek lengkap, dapat dicari dan disaring.',
                            'The full project list, ready to search and filter.',
                          ),
                          child:
                              widget.contents['projects'] ??
                              const SizedBox.shrink(),
                        ),
                        EditorialViewport(
                          child: EditorialStats(
                            en: _en,
                            liquidPhase: _liquidController,
                            stats: [
                              EditorialStat(
                                controller.entries
                                    .where(
                                      (entry) =>
                                          entry.kind ==
                                          PortfolioEntryKind.project,
                                    )
                                    .length
                                    .toString(),
                                'PROYEK',
                                'PROJECTS',
                              ),
                              EditorialStat(
                                controller.entries
                                    .where(
                                      (entry) =>
                                          entry.kind ==
                                          PortfolioEntryKind.internship,
                                    )
                                    .length
                                    .toString(),
                                'INTERNSHIP',
                                'INTERNSHIP',
                              ),
                              EditorialStat(
                                controller.entries
                                    .where(
                                      (entry) =>
                                          entry.kind ==
                                          PortfolioEntryKind.certification,
                                    )
                                    .fold<int>(
                                      0,
                                      (count, entry) =>
                                          count + entry.bullets.length,
                                    )
                                    .toString(),
                                'SERTIFIKASI',
                                'CERTIFICATES',
                              ),
                            ],
                          ),
                        ),
                        _section(
                          id: 'about',
                          title: _text('TENTANG', 'ABOUT'),
                          subtitle: _text(
                            'Latar belakang dan cara saya mendekati pekerjaan.',
                            'Background and how I approach the work.',
                          ),
                          child:
                              widget.contents['about'] ??
                              const SizedBox.shrink(),
                        ),
                        _section(
                          id: 'skills',
                          title: _text('KEAHLIAN', 'SKILLS'),
                          subtitle: _text(
                            'Kemampuan dan hal yang sedang saya pelajari.',
                            'Capabilities and what I am learning.',
                          ),
                          child:
                              widget.contents['skills'] ??
                              const SizedBox.shrink(),
                        ),
                        _section(
                          id: 'career',
                          title: _text('PENGALAMAN', 'EXPERIENCE'),
                          subtitle: _text(
                            'Kontribusi profesional dan kegiatan sukarela.',
                            'Professional contributions and volunteering.',
                          ),
                          child:
                              widget.contents['experience'] ??
                              const SizedBox.shrink(),
                        ),
                        EditorialSocial(
                          en: _en,
                          liquidPhase: _liquidController,
                          onOpen: widget.onOpenSocial,
                          hoverPreview: false,
                        ),
                        KeyedSubtree(
                          key: _anchors['contact'],
                          child: KeyedSubtree(
                            key: const ValueKey('editorial-section-contact'),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                EditorialViewport(
                                  child: EditorialCta(
                                    en: _en,
                                    onViewProjects: () => _scrollTo('projects'),
                                    onOpenCv: widget.onOpenCv,
                                  ),
                                ),
                                _ContactBand(
                                  en: _en,
                                  onOpenCv: widget.onOpenCv,
                                  onContact: widget.onContact,
                                  onCopyEmail: widget.onCopyEmail,
                                  onOpenLinkedIn: widget.onOpenLinkedIn,
                                ),
                              ],
                            ),
                          ),
                        ),
                        _EditorialFooter(
                          en: _en,
                          onContact: widget.onContact,
                          onOpenCv: widget.onOpenCv,
                          onOpenLinkedIn: widget.onOpenLinkedIn,
                          onNavigate: _scrollTo,
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
            if (_showSplash)
              Positioned.fill(
                child: _LogoSplash(
                  controller: _splashController,
                  en: _en,
                  onSkip: _skipSplash,
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _ScrollHero extends StatelessWidget {
  const _ScrollHero({
    required this.scrollController,
    required this.controller,
    required this.settings,
    required this.onSettingsChanged,
    required this.onOpenCv,
    required this.onContact,
    required this.searchController,
    required this.onNavigate,
    required this.onOpenProject,
    required this.portraitSettings,
  });

  final ScrollController scrollController;
  final PortfolioController controller;
  final PortraitSettings settings;
  final ValueChanged<PortraitSettings> onSettingsChanged;
  final VoidCallback onOpenCv, onContact;
  final TextEditingController searchController;
  final ValueChanged<String> onNavigate;
  final ValueChanged<PortfolioEntry> onOpenProject;
  final ValueListenable<PortraitSettings> portraitSettings;

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    final padding = MediaQuery.paddingOf(context);
    final viewportHeight = size.height - padding.top - padding.bottom;
    final compact = size.width < 1080;
    final reduced = reducedMotion(context);
    final animated = !compact && !reduced;
    final stageHeight = size.width >= 560 && viewportHeight < 480
        ? 460.0
        : viewportHeight;
    final naturalPortraitWidth = math.min(
      stageHeight * .75,
      math.max(size.width - 48, 0.0),
    );
    final compactPortraitScale = compact && naturalPortraitWidth > 0
        ? math.min(
            1.0,
            math.max(
              .45,
              math.max(0.0, viewportHeight - 300) * .75 / naturalPortraitWidth,
            ),
          )
        : 1.0;
    final travel = animated ? viewportHeight * .75 : 0.0;
    final portraitStageHeight = stageHeight;
    final en = controller.language == PortfolioLanguage.en;
    final theme = Theme.of(context);
    final items = en
        ? const [
            'INFORMATION SYSTEMS',
            'UI/UX',
            'MOBILE',
            'WEB',
            'DATA',
            'JAKARTA',
          ]
        : const [
            'SISTEM INFORMASI',
            'UI/UX',
            'MOBILE',
            'WEB',
            'DATA',
            'JAKARTA',
          ];

    return AnimatedBuilder(
      animation: scrollController,
      builder: (context, child) {
        final offset = scrollController.hasClients
            ? scrollController.offset.clamp(0.0, travel)
            : 0.0;
        final progress = travel > 0 ? offset / travel : 0.0;
        return SizedBox(
          height: math.max(viewportHeight, stageHeight) + travel,
          child: Stack(
            clipBehavior: Clip.hardEdge,
            children: [
              Positioned(
                top: offset,
                left: 0,
                right: 0,
                height: portraitStageHeight,
                child: ColoredBox(
                  color: theme.colorScheme.surface,
                  child: EditorialHero(
                    key: const ValueKey('editorial-hero'),
                    language: controller.language,
                    brightness: theme.brightness,
                    active: true,
                    settings: settings,
                    onSettingsChanged: onSettingsChanged,
                    stageHeightOverride: portraitStageHeight,
                    portraitScale: compactPortraitScale * (1 - progress * .24),
                    backgroundOverlay: Center(
                      child: Opacity(
                        key: const ValueKey('hero-scroll-marquee'),
                        opacity: progress,
                        child: ExcludeSemantics(
                          child: EditorialMarquee(
                            controller: scrollController,
                            height: compact ? 76 : 132,
                            background: theme.colorScheme.surface,
                            foreground: theme.colorScheme.onSurface,
                            accent: theme.colorScheme.secondary,
                            serifItems: const {1, 4},
                            items: items,
                          ),
                        ),
                      ),
                    ),
                    overlay: _HeroOverlay(
                      controller: controller,
                      onOpenCv: onOpenCv,
                      onContact: onContact,
                      searchController: searchController,
                      onNavigate: onNavigate,
                      onOpenProject: onOpenProject,
                      markSize: math.min(size.width * .12, 48),
                      portraitSettings: portraitSettings,
                      onPortraitSettingsChanged: onSettingsChanged,
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

// Home intro composition follows below the hero in _HeroOverlay.
class _HeroOverlay extends StatelessWidget {
  const _HeroOverlay({
    required this.controller,
    required this.onOpenCv,
    required this.onContact,
    required this.searchController,
    required this.onNavigate,
    required this.onOpenProject,
    required this.markSize,
    required this.portraitSettings,
    required this.onPortraitSettingsChanged,
  });

  final PortfolioController controller;
  final VoidCallback onOpenCv, onContact;
  final TextEditingController searchController;
  final ValueChanged<String> onNavigate;
  final ValueChanged<PortfolioEntry> onOpenProject;
  final double markSize;
  final ValueListenable<PortraitSettings> portraitSettings;
  final ValueChanged<PortraitSettings> onPortraitSettingsChanged;

  @override
  Widget build(BuildContext context) {
    final en = controller.language == PortfolioLanguage.en;
    final theme = Theme.of(context);
    final editorial = theme.extension<EditorialStyle>()!;
    final project =
        controller.entryBySlug['smart-employee-jsc-redesign'] ??
        portfolioEntryBySlug['smart-employee-jsc-redesign'];
    final viewport = MediaQuery.sizeOf(context);
    final compact = viewport.width < 560;
    final compactIdentity = viewport.width < 1080;
    final wide = viewport.width >= 1080;
    final latestWidth = math.min(
      viewport.width * (compact ? .92 : .40),
      compact ? 360.0 : 480.0,
    );
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Positioned(
          left: 0,
          right: 0,
          top: 0,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _EditorialHeader(
                controller: controller,
                onOpenCv: onOpenCv,
                searchController: searchController,
                onNavigate: onNavigate,
                onContact: onContact,
              ),
              if (!wide)
                Padding(
                  padding: EdgeInsets.only(left: compact ? 20 : 48, top: 6),
                  child: _HeroIdentity(
                    en: en,
                    compact: compactIdentity,
                    editorial: editorial,
                    theme: theme,
                  ),
                ),
            ],
          ),
        ),
        if (wide)
          Positioned(
            left: 48,
            top: 6,
            child: _HeroIdentity(
              en: en,
              compact: false,
              editorial: editorial,
              theme: theme,
            ),
          ),
        if (viewport.width < 900 && viewport.height >= 480)
          Positioned(
            right: compact ? 206 : 290,
            top: 8,
            child: _PortfolioMark(markSize: markSize),
          ),
        if (wide)
          Positioned(
            left: 0,
            right: 0,
            top: 4,
            child: Center(
              child: _PortfolioMark(
                markSize: math.min(viewport.width * .06, 64),
              ),
            ),
          ),
        if (project != null)
          Positioned(
            left: compact ? 12 : 48,
            right: compact ? 12 : null,
            bottom: compact ? 12 : 32,
            width: compact ? null : latestWidth,
            child: Semantics(
              button: true,
              label:
                  '${en ? 'Featured project' : 'Karya pilihan'}: ${project.titleFor(controller.language)}',
              child: Material(
                color: editorial.paper.withValues(alpha: .94),
                child: InkWell(
                  key: const ValueKey('hero-latest-project'),
                  onTap: () => onOpenProject(project),
                  child: CustomPaint(
                    key: const ValueKey('hero-latest-project-frame'),
                    foregroundPainter: _LatestProjectFramePainter(
                      color: editorial.ink.withValues(alpha: .78),
                      notchWidth: compact ? 184 : 260,
                      notchDepth: 18,
                    ),
                    child: Padding(
                      padding: EdgeInsets.fromLTRB(
                        compact ? 8 : 16,
                        18,
                        compact ? 8 : 16,
                        compact ? 8 : 14,
                      ),
                      child: Stack(
                        clipBehavior: Clip.none,
                        children: [
                          Positioned(
                            key: const ValueKey('hero-latest-project-label'),
                            left: compact ? 56 : 52,
                            top: -18,
                            child: Text(
                              en ? 'LATEST PROJECT' : 'PROYEK TERBARU',
                              style: theme.textTheme.labelSmall?.copyWith(
                                color: editorial.muted,
                                letterSpacing: .8,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.center,
                            children: [
                              Image.asset(
                                'assets/images/jakarta-smart-city.png',
                                key: const ValueKey('jakarta-smart-city-logo'),
                                width: compact ? 38 : 52,
                                height: compact ? 38 : 52,
                                fit: BoxFit.contain,
                              ),
                              SizedBox(width: compact ? 8 : 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    const SizedBox(height: 10),
                                    Text(
                                      project.titleFor(controller.language),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: theme.textTheme.titleSmall
                                          ?.copyWith(
                                            color: editorial.ink,
                                            fontWeight: FontWeight.w800,
                                          ),
                                    ),
                                    Text(
                                      project.summaryFor(controller.language),
                                      maxLines: compact ? 1 : 2,
                                      overflow: TextOverflow.ellipsis,
                                      style: theme.textTheme.bodySmall
                                          ?.copyWith(color: editorial.ink),
                                    ),
                                  ],
                                ),
                              ),
                              const Icon(Icons.north_east, size: 18),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}

class _HeroIdentity extends StatelessWidget {
  const _HeroIdentity({
    required this.en,
    required this.compact,
    required this.editorial,
    required this.theme,
  });

  final bool en;
  final bool compact;
  final EditorialStyle editorial;
  final ThemeData theme;

  @override
  Widget build(BuildContext context) {
    final largeText = MediaQuery.textScalerOf(context).scale(1) >= 1.5;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Wrap(
          spacing: 10,
          runSpacing: 6,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            Container(width: 26, height: 2, color: editorial.lime),
            Text(
              en ? 'PORTFOLIO / 2026' : 'PORTOFOLIO / 2026',
              style: editorialMetaStyle(editorial, color: editorial.muted),
            ),
          ],
        ),
        SizedBox(height: compact ? 10 : 14),
        Text(
          'M. Varian',
          style: TextStyle(
            fontFamily: 'Mona Sans',
            fontSize: largeText ? 30 : (compact ? 34 : 52),
            height: .9,
            fontWeight: FontWeight.w800,
            letterSpacing: largeText ? -1 : (compact ? -1.2 : -2.2),
            color: editorial.ink,
          ),
        ),
        Text(
          'Warrick',
          style: TextStyle(
            fontFamily: editorialSerif,
            fontStyle: FontStyle.italic,
            fontSize: largeText ? 38 : (compact ? 44 : 70),
            height: largeText ? .9 : .86,
            letterSpacing: -1,
            color: editorial.ink,
          ),
        ),
        SizedBox(height: largeText ? 4 : (compact ? 12 : 18)),
        Wrap(
          spacing: 10,
          runSpacing: 8,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            DecoratedBox(
              decoration: BoxDecoration(color: editorial.darkOlive),
              child: Padding(
                padding: EdgeInsets.symmetric(
                  horizontal: 9,
                  vertical: largeText ? 2 : 5,
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 6,
                      height: 6,
                      decoration: BoxDecoration(
                        color: theme.colorScheme.secondary,
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 7),
                    Flexible(
                      child: Text(
                        en ? 'OPEN TO WORK' : 'TERBUKA KERJA',
                        style: editorialMetaStyle(
                          editorial,
                          color: theme.colorScheme.secondary,
                          size: 10,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Text(
              en ? 'JAKARTA, ID' : 'JAKARTA, ID',
              style: editorialMetaStyle(editorial, color: editorial.muted),
            ),
          ],
        ),
      ],
    );
  }
}

class _PortfolioMark extends StatefulWidget {
  const _PortfolioMark({required this.markSize});

  final double markSize;

  @override
  State<_PortfolioMark> createState() => _PortfolioMarkState();
}

class _PortfolioMarkState extends State<_PortfolioMark> {
  bool _highlighted = false;

  @override
  Widget build(BuildContext context) {
    final foreground = Theme.of(context).extension<EditorialStyle>()!.ink;
    return MouseRegion(
      onEnter: (_) => setState(() => _highlighted = true),
      onExit: (_) => setState(() => _highlighted = false),
      child: ExcludeSemantics(
        child: Focus(
          skipTraversal: true,
          child: AnimatedContainer(
            key: const ValueKey('portfolio-mark-hero'),
            duration: reducedMotion(context)
                ? Duration.zero
                : const Duration(milliseconds: 180),
            foregroundDecoration: _highlighted
                ? BoxDecoration(
                    color: Colors.white.withValues(alpha: .28),
                    backgroundBlendMode: BlendMode.screen,
                  )
                : null,
            child: Image.asset(
              'assets/images/portfolio-mark-transparent.png',
              color: foreground,
              colorBlendMode: BlendMode.srcIn,
              width: widget.markSize,
              height: widget.markSize,
              fit: BoxFit.contain,
              errorBuilder: (_, _, _) => const SizedBox.shrink(),
            ),
          ),
        ),
      ),
    );
  }
}

class _LatestProjectFramePainter extends CustomPainter {
  const _LatestProjectFramePainter({
    required this.color,
    required this.notchWidth,
    required this.notchDepth,
  });

  final Color color;
  final double notchWidth;
  final double notchDepth;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;
    final notchEnd = math.min(notchWidth, size.width - 24);
    final path = Path()
      ..moveTo(1, notchDepth + 1)
      ..lineTo(1, size.height - 1)
      ..lineTo(size.width - 1, size.height - 1)
      ..lineTo(size.width - 1, 1)
      ..lineTo(notchEnd, 1)
      ..quadraticBezierTo(notchEnd - 8, 1, notchEnd - 8, notchDepth + 1)
      ..lineTo(1, notchDepth + 1);
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant _LatestProjectFramePainter oldDelegate) =>
      oldDelegate.color != color ||
      oldDelegate.notchWidth != notchWidth ||
      oldDelegate.notchDepth != notchDepth;
}

class _EditorialHeader extends StatefulWidget {
  const _EditorialHeader({
    required this.controller,
    required this.onOpenCv,
    required this.searchController,
    required this.onNavigate,
    required this.onContact,
  });

  final PortfolioController controller;
  final TextEditingController searchController;
  final VoidCallback onOpenCv, onContact;
  final ValueChanged<String> onNavigate;

  @override
  State<_EditorialHeader> createState() => _EditorialHeaderState();
}

class _EditorialHeaderState extends State<_EditorialHeader> {
  late final FocusNode _menuFocusNode;

  @override
  void initState() {
    super.initState();
    _menuFocusNode = FocusNode(debugLabel: 'Editorial menu trigger');
  }

  @override
  void dispose() {
    _menuFocusNode.dispose();
    super.dispose();
  }

  void _openMenu() {
    _EditorialHeaderState.openMenu(
      context,
      widget.controller,
      widget.searchController,
      widget.onNavigate,
      widget.onContact,
      widget.onOpenCv,
    ).whenComplete(() {
      if (mounted) _menuFocusNode.requestFocus();
    });
  }

  @override
  Widget build(BuildContext context) {
    final controller = widget.controller;
    final en = controller.language == PortfolioLanguage.en;
    final theme = Theme.of(context);
    final colors = theme.extension<EditorialStyle>()!;
    return Padding(
      key: const ValueKey('editorial-header'),
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 0),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final compact = constraints.maxWidth < 520;
          final stacked = constraints.maxWidth < 280;
          final foreground = theme.colorScheme.onSurface;
          final divider = foreground.withValues(alpha: .48);
          return Align(
            alignment: Alignment.centerRight,
            child: Wrap(
              spacing: 8,
              runSpacing: 8,
              alignment: WrapAlignment.end,
              children: [
                TextButton(
                  key: const ValueKey('hero-language-toggle'),
                  onPressed: () => controller.setLanguage(
                    en ? PortfolioLanguage.id : PortfolioLanguage.en,
                  ),
                  style: TextButton.styleFrom(
                    foregroundColor: foreground,
                    minimumSize: const Size(44, 44),
                    padding: EdgeInsets.symmetric(horizontal: stacked ? 8 : 12),
                    shape: const RoundedRectangleBorder(),
                    side: BorderSide(color: divider),
                  ),
                  child: Text(en ? 'EN / ID' : 'ID / EN'),
                ),
                FilledButton(
                  key: const ValueKey('hero-cv'),
                  onPressed: widget.onOpenCv,
                  style: FilledButton.styleFrom(
                    backgroundColor: colors.lime,
                    foregroundColor: colors.onLime,
                    minimumSize: Size(compact ? 44 : 66, 44),
                    padding: EdgeInsets.symmetric(horizontal: stacked ? 8 : 14),
                    shape: const RoundedRectangleBorder(),
                    elevation: 0,
                  ),
                  child: Text(
                    en
                        ? 'CV'
                        : compact
                        ? 'CV'
                        : 'Buka CV',
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                ),
                SizedBox.square(
                  dimension: 44,
                  child: IconButton(
                    key: const ValueKey('editorial-menu'),
                    focusNode: _menuFocusNode,
                    tooltip: en ? 'Menu' : 'Menu',
                    onPressed: _openMenu,
                    style: IconButton.styleFrom(
                      foregroundColor: foreground,
                      shape: const RoundedRectangleBorder(),
                      side: BorderSide(color: divider),
                    ),
                    icon: const Icon(Icons.menu),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  static Future<void> openMenu(
    BuildContext context,
    PortfolioController controller,
    TextEditingController searchController,
    ValueChanged<String> onNavigate,
    VoidCallback onContact,
    VoidCallback onOpenCv,
  ) => showGeneralDialog<void>(
    context: context,
    barrierDismissible: true,
    barrierLabel: controller.language == PortfolioLanguage.en
        ? 'Portfolio navigation'
        : 'Navigasi portfolio',
    barrierColor: Colors.black38,
    transitionDuration: reducedMotion(context)
        ? Duration.zero
        : const Duration(milliseconds: 420),
    pageBuilder: (context, _, _) => Shortcuts(
      shortcuts: const <ShortcutActivator, Intent>{
        SingleActivator(LogicalKeyboardKey.escape): DismissIntent(),
      },
      child: Theme(
        data: EditorialTheme.build(Brightness.dark),
        child: _EditorialMenu(
          controller: controller,
          searchController: searchController,
          onNavigate: onNavigate,
          onContact: onContact,
          onOpenCv: onOpenCv,
        ),
      ),
    ),
    transitionBuilder: (context, animation, _, child) {
      if (reducedMotion(context)) return child;
      final reveal = CurvedAnimation(
        parent: animation,
        curve: Curves.easeOutCubic,
        reverseCurve: Curves.easeInCubic,
      );
      return Align(
        alignment: Alignment.topCenter,
        heightFactor: reveal.value,
        child: FadeTransition(
          opacity: reveal,
          child: ClipRect(
            child: SlideTransition(
              position: Tween<Offset>(
                begin: const Offset(0, -.04),
                end: Offset.zero,
              ).animate(reveal),
              child: child,
            ),
          ),
        ),
      );
    },
  );
}

const _menuDestinations = <(String, String, String, String, String)>[
  (
    'home',
    'Beranda',
    'Home',
    'Sekilas profil, fokus utama, dan karya pilihan.',
    'A profile overview, key focus areas, and selected work.',
  ),
  (
    'projects',
    'Proyek',
    'Work',
    'Daftar proyek lengkap dengan pencarian dan filter.',
    'The full project list, with search and filters.',
  ),
  (
    'about',
    'Tentang',
    'About',
    'Profil, pendidikan, dan latar belakang personal.',
    'Profile, education, and personal background.',
  ),
  (
    'skills',
    'Keahlian',
    'Skills',
    'Keahlian, minat, sertifikasi, dan kualifikasi.',
    'Skills, interests, certifications, and qualifications.',
  ),
  (
    'career',
    'Karier',
    'Career',
    'Pengalaman kerja, internship, dan kegiatan organisasi.',
    'Work, internship, and volunteering experience.',
  ),
  (
    'contact',
    'Kontak',
    'Contact',
    'Kontak langsung, tautan sosial, dan CV.',
    'Direct contact, social links, and the CV.',
  ),
];

const _menuPhotoAssets = <String>[
  'assets/redesign/editorial_teal/portraits/portrait-color.png',
  'assets/redesign/editorial_teal/photos/IMG-20260627-WA0146.jpg',
  'assets/redesign/editorial_teal/photos/IMG-20260622-WA0000.jpg',
  'assets/redesign/editorial_teal/photos/IMG-20250921-WA0010.jpg',
  'assets/redesign/editorial_teal/photos/IMG-20260628-WA0039.jpg',
  'assets/redesign/editorial_teal/photos/IMG20260908121115.jpg',
];

List<double> _menuPhotoColorMatrix(double colorAmount) {
  final amount = colorAmount.clamp(0.0, 1.0);
  final red = .2126 * (1 - amount);
  final green = .7152 * (1 - amount);
  final blue = .0722 * (1 - amount);
  return [
    red + amount,
    green,
    blue,
    0,
    0,
    red,
    green + amount,
    blue,
    0,
    0,
    red,
    green,
    blue + amount,
    0,
    0,
    0,
    0,
    0,
    1,
    0,
  ];
}

class _EditorialMenu extends StatefulWidget {
  const _EditorialMenu({
    required this.controller,
    required this.searchController,
    required this.onNavigate,
    required this.onContact,
    required this.onOpenCv,
  });
  final PortfolioController controller;
  final TextEditingController searchController;
  final ValueChanged<String> onNavigate;
  final VoidCallback onContact, onOpenCv;

  @override
  State<_EditorialMenu> createState() => _EditorialMenuState();
}

class _EditorialMenuState extends State<_EditorialMenu> {
  late final ValueNotifier<String> _activeNavigation;

  @override
  void initState() {
    super.initState();
    _activeNavigation = ValueNotifier('');
  }

  @override
  void dispose() {
    _activeNavigation.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final controller = widget.controller;
    final searchController = widget.searchController;
    final onNavigate = widget.onNavigate;
    final onContact = widget.onContact;
    final onOpenCv = widget.onOpenCv;
    final en = controller.language == PortfolioLanguage.en;
    final theme = Theme.of(context);
    final colors = theme.extension<EditorialStyle>()!;
    final background = colors.darkOlive;
    final foreground = const Color(0xfff4f4ed);
    const destinations = _menuDestinations;
    final meta = TextStyle(
      fontSize: 11,
      height: 1.25,
      letterSpacing: 1.7,
      fontWeight: FontWeight.w700,
      color: colors.lime,
    );
    final tertiaryText = foreground;
    final activeNavigation = _activeNavigation;

    Widget nav() => Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          en ? 'NAVIGATION' : 'NAVIGASI',
          key: const ValueKey('editorial-navigation-heading'),
          style: meta,
        ),
        const SizedBox(height: 14),
        for (var i = 0; i < destinations.length; i++)
          _MenuNavItem(
            key: ValueKey('editorial-navigation-item-${destinations[i].$1}'),
            index: i + 1,
            id: destinations[i].$1,
            label: en ? destinations[i].$3 : destinations[i].$2,
            summary: en ? destinations[i].$5 : destinations[i].$4,
            previewAsset: _menuPhotoAssets[i],
            foreground: foreground,
            muted: colors.muted,
            lime: colors.lime,
            active: activeNavigation,
            onTap: () {
              Navigator.of(context).pop();
              onNavigate(destinations[i].$1);
            },
            itemKey: ValueKey('editorial-navigation-${destinations[i].$1}'),
          ),
        const SizedBox(height: 20),
        Wrap(
          spacing: 8,
          runSpacing: 4,
          children: [
            TextButton.icon(
              key: const ValueKey('editorial-admin-navigation'),
              onPressed: () => Navigator.of(context).popAndPushNamed('/admin'),
              style: TextButton.styleFrom(foregroundColor: foreground),
              icon: const Icon(Icons.edit_note_rounded, size: 18),
              label: Text(en ? 'Edit Panel' : 'Panel Admin'),
            ),
            TextButton.icon(
              onPressed: onContact,
              style: TextButton.styleFrom(foregroundColor: colors.lime),
              icon: const Icon(Icons.north_east, size: 16),
              label: Text(en ? 'Write a message' : 'Kirim pesan'),
            ),
            TextButton.icon(
              onPressed: onOpenCv,
              style: TextButton.styleFrom(foregroundColor: colors.lime),
              icon: const Icon(Icons.download_rounded, size: 16),
              label: Text(en ? 'Open CV' : 'Buka CV'),
            ),
          ],
        ),
      ],
    );

    Widget option({
      required String label,
      required bool selected,
      required VoidCallback onPressed,
    }) => Semantics(
      selected: selected,
      child: TextButton.icon(
        onPressed: onPressed,
        style: TextButton.styleFrom(
          foregroundColor: selected ? colors.lime : foreground,
          side: BorderSide(
            color: selected ? colors.lime : foreground.withValues(alpha: .35),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        ),
        icon: Icon(selected ? Icons.check : Icons.circle_outlined, size: 16),
        label: Text(label),
      ),
    );

    Widget tools() => Container(
      padding: const EdgeInsets.fromLTRB(20, 22, 20, 24),
      decoration: BoxDecoration(
        color: colors.paper.withValues(alpha: .055),
        border: Border.all(color: foreground.withValues(alpha: .16)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(en ? 'FILTER & SETTINGS' : 'FILTER & PENGATURAN', style: meta),
          const SizedBox(height: 14),
          TextField(
            key: const ValueKey('editorial-project-search'),
            controller: searchController,
            onChanged: controller.setQuery,
            style: TextStyle(color: foreground),
            decoration: InputDecoration(
              hintText: en
                  ? 'Title, summary, or tag'
                  : 'Judul, ringkasan, atau tag',
              hintStyle: TextStyle(color: tertiaryText),
              suffixIcon: controller.query.isEmpty
                  ? null
                  : IconButton(
                      tooltip: en ? 'Clear search' : 'Hapus pencarian',
                      onPressed: () => controller.setQuery(''),
                      icon: const Icon(Icons.close),
                    ),
            ),
          ),
          const SizedBox(height: 16),
          DropdownButtonFormField<String>(
            key: const ValueKey('editorial-project-filter'),
            isExpanded: true,
            initialValue:
                projectFilters.any(
                  (filter) => filter.id == controller.selectedFilterId,
                )
                ? controller.selectedFilterId
                : projectFilters.first.id,
            style: TextStyle(color: foreground),
            dropdownColor: colors.darkOlive,
            items: [
              for (final filter in projectFilters)
                DropdownMenuItem(value: filter.id, child: Text(filter.label)),
            ],
            onChanged: (value) {
              if (value != null) controller.setFilter(value);
            },
            decoration: InputDecoration(
              labelText: en ? 'Filter projects' : 'Saring proyek',
              labelStyle: TextStyle(color: tertiaryText),
            ),
          ),
          const SizedBox(height: 22),
          Text(en ? 'LANGUAGE' : 'BAHASA', style: meta),
          Wrap(
            spacing: 8,
            runSpacing: 4,
            children: [
              option(
                label: 'Bahasa Indonesia',
                selected: controller.language == PortfolioLanguage.id,
                onPressed: () => controller.setLanguage(PortfolioLanguage.id),
              ),
              option(
                label: 'English',
                selected: controller.language == PortfolioLanguage.en,
                onPressed: () => controller.setLanguage(PortfolioLanguage.en),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(en ? 'THEME' : 'TEMA', style: meta),
          Wrap(
            spacing: 8,
            runSpacing: 4,
            children: [
              for (final mode in ThemeMode.values)
                option(
                  onPressed: () => controller.setThemeMode(mode),
                  selected: controller.themeMode == mode,
                  label: mode.name == 'system'
                      ? 'System'
                      : mode.name == 'dark'
                      ? 'Dark'
                      : 'Light',
                ),
            ],
          ),
          if (controller.isBusy || controller.statusMessage != null)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Semantics(
                liveRegion: true,
                child: Text(
                  _statusText(controller.statusMessage, en: en),
                  style: TextStyle(fontSize: 12, color: tertiaryText),
                ),
              ),
            ),
        ],
      ),
    );

    Widget imageCard(String id, String asset, {double top = 0}) => Padding(
      padding: EdgeInsets.only(top: top),
      child: AspectRatio(
        aspectRatio: .82,
        child: ValueListenableBuilder<String>(
          valueListenable: activeNavigation,
          builder: (context, activeId, _) => TweenAnimationBuilder<double>(
            key: ValueKey('editorial-menu-photo-$id'),
            tween: Tween<double>(end: activeId == id ? 1 : 0),
            duration: reducedMotion(context)
                ? Duration.zero
                : const Duration(milliseconds: 260),
            curve: Curves.easeOutCubic,
            builder: (context, colorAmount, _) => ColorFiltered(
              colorFilter: ColorFilter.matrix(
                _menuPhotoColorMatrix(colorAmount),
              ),
              child: Image.asset(
                asset,
                fit: BoxFit.cover,
                errorBuilder: (_, _, _) =>
                    ColoredBox(color: colors.paper.withValues(alpha: .08)),
              ),
            ),
          ),
        ),
      ),
    );

    Widget images() => Column(
      children: [
        for (var i = 0; i < destinations.length; i++) ...[
          if (i > 0) const SizedBox(height: 16),
          imageCard(
            destinations[i].$1,
            _menuPhotoAssets[i],
            top: i.isOdd ? 40 : 0,
          ),
        ],
      ],
    );

    return Material(
      color: background,
      child: Stack(
        children: [
          Positioned.fill(
            child: IgnorePointer(
              child: CustomPaint(
                painter: _EditorialContourPainter(offset: 0, color: foreground),
              ),
            ),
          ),
          SafeArea(
            child: LayoutBuilder(
              builder: (context, constraints) {
                final compact = constraints.maxWidth < 900;
                return Column(
                  children: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(20, 14, 20, 0),
                      child: Row(
                        children: [
                          FilledButton.icon(
                            onPressed: onOpenCv,
                            style: FilledButton.styleFrom(
                              backgroundColor: colors.lime,
                              foregroundColor: colors.onLime,
                              minimumSize: const Size(44, 48),
                              shape: const RoundedRectangleBorder(),
                            ),
                            icon: const Icon(Icons.download_rounded, size: 18),
                            label: Text(en ? 'CV' : 'CV'),
                          ),
                          const Spacer(),
                          SizedBox.square(
                            dimension: 48,
                            child: IconButton(
                              tooltip: en ? 'Close menu' : 'Tutup menu',
                              style: IconButton.styleFrom(
                                backgroundColor: colors.lime,
                                foregroundColor: colors.onLime,
                                shape: const RoundedRectangleBorder(),
                              ),
                              onPressed: () => Navigator.of(context).pop(),
                              icon: const Icon(Icons.close),
                            ),
                          ),
                        ],
                      ),
                    ),
                    Expanded(
                      child: SingleChildScrollView(
                        padding: const EdgeInsets.fromLTRB(20, 8, 20, 40),
                        child: Center(
                          child: ConstrainedBox(
                            constraints: const BoxConstraints(maxWidth: 1440),
                            child: compact
                                ? Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.stretch,
                                    children: [
                                      nav(),
                                      const SizedBox(height: 32),
                                      tools(),
                                    ],
                                  )
                                : Row(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Expanded(
                                        flex: 5,
                                        child: Padding(
                                          padding: const EdgeInsets.only(
                                            left: 28,
                                            top: 4,
                                          ),
                                          child: images(),
                                        ),
                                      ),
                                      const SizedBox(width: 48),
                                      Expanded(
                                        flex: 6,
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.stretch,
                                          children: [
                                            nav(),
                                            const SizedBox(height: 20),
                                            tools(),
                                          ],
                                        ),
                                      ),
                                    ],
                                  ),
                          ),
                        ),
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _MenuNavItem extends StatefulWidget {
  const _MenuNavItem({
    super.key,
    required this.index,
    required this.id,
    required this.label,
    required this.summary,
    required this.previewAsset,
    required this.foreground,
    required this.muted,
    required this.lime,
    required this.active,
    required this.onTap,
    required this.itemKey,
  });

  final int index;
  final String id;
  final String label;
  final String summary;
  final String previewAsset;
  final ValueNotifier<String> active;
  final Color foreground;
  final Color muted;
  final Color lime;
  final VoidCallback onTap;
  final Key itemKey;

  @override
  State<_MenuNavItem> createState() => _MenuNavItemState();
}

class _MenuNavItemState extends State<_MenuNavItem> {
  bool _hover = false;
  bool _focused = false;
  bool _entered = false;
  bool _staggerScheduled = false;
  bool _touchPreviewOpen = false;
  PointerDeviceKind? _tapKind;
  Timer? _staggerTimer;

  @override
  void initState() {
    super.initState();
    widget.active.addListener(_handleActiveChange);
  }

  @override
  void didUpdateWidget(covariant _MenuNavItem oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.active != widget.active) {
      oldWidget.active.removeListener(_handleActiveChange);
      widget.active.addListener(_handleActiveChange);
    }
  }

  void _handleActiveChange() {
    if (widget.active.value != widget.id) _touchPreviewOpen = false;
    if (mounted) setState(() {});
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_staggerScheduled) return;
    _staggerScheduled = true;
    if (reducedMotion(context)) {
      _entered = true;
    } else {
      _staggerTimer = Timer(
        Duration(milliseconds: 58 * (widget.index - 1)),
        () {
          if (mounted) setState(() => _entered = true);
        },
      );
    }
  }

  @override
  void dispose() {
    _staggerTimer?.cancel();
    widget.active.removeListener(_handleActiveChange);
    super.dispose();
  }

  bool get _emphasized =>
      _hover || _focused || widget.active.value == widget.id;
  bool get _previewVisible => _emphasized;

  void _clearActiveIfIdle() {
    if (!_hover && !_focused && widget.active.value == widget.id) {
      widget.active.value = '';
    }
  }

  @override
  Widget build(BuildContext context) {
    final compact = MediaQuery.sizeOf(context).width < 900;
    final size = compact ? 42.0 : 62.0;
    final reduceMotion = reducedMotion(context);
    return MouseRegion(
      onEnter: (_) {
        setState(() => _hover = true);
        widget.active.value = widget.id;
      },
      onExit: (_) {
        setState(() => _hover = false);
        _clearActiveIfIdle();
      },
      cursor: SystemMouseCursors.click,
      child: Semantics(
        button: true,
        label: widget.label,
        child: InkWell(
          key: widget.itemKey,
          onTapDown: (details) => _tapKind = details.kind,
          onTap: () {
            final tapKind = _tapKind;
            _tapKind = null;
            if (tapKind == PointerDeviceKind.touch && !_touchPreviewOpen) {
              _touchPreviewOpen = true;
              widget.active.value = widget.id;
              return;
            }
            widget.onTap();
          },
          onFocusChange: (focused) {
            setState(() => _focused = focused);
            if (focused) {
              widget.active.value = widget.id;
            } else {
              _clearActiveIfIdle();
            }
          },
          child: Focus(
            canRequestFocus: false,
            child: Container(
              decoration: _focused
                  ? BoxDecoration(
                      border: Border.all(color: widget.lime, width: 2),
                    )
                  : null,
              child: ClipRect(
                child: AnimatedOpacity(
                  opacity: _entered ? 1 : 0,
                  duration: reduceMotion
                      ? Duration.zero
                      : const Duration(milliseconds: 260),
                  curve: Curves.easeOutCubic,
                  child: AnimatedContainer(
                    duration: reduceMotion
                        ? Duration.zero
                        : const Duration(milliseconds: 360),
                    curve: Curves.easeOutCubic,
                    transform: Matrix4.translationValues(
                      0,
                      _entered ? 0 : -18,
                      0,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Padding(
                          padding: EdgeInsets.symmetric(
                            vertical: compact ? 2 : 4,
                          ),
                          child: Row(
                            children: [
                              SizedBox(
                                width: 34,
                                child: Text(
                                  widget.index.toString().padLeft(2, '0'),
                                  style: TextStyle(
                                    fontSize: 11,
                                    letterSpacing: 1.2,
                                    fontWeight: FontWeight.w600,
                                    color: _emphasized
                                        ? widget.lime
                                        : widget.muted,
                                  ),
                                ),
                              ),
                              Expanded(
                                child: Text(
                                  widget.label,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontFamily: 'Mona Sans',
                                    fontSize: size,
                                    height: 1.02,
                                    fontWeight: FontWeight.w800,
                                    letterSpacing: -size * .035,
                                    color: _emphasized
                                        ? widget.lime
                                        : widget.muted,
                                  ),
                                ),
                              ),
                              Icon(
                                Icons.north_east,
                                size: compact ? 18 : 24,
                                color: _emphasized ? widget.lime : widget.muted,
                              ),
                            ],
                          ),
                        ),
                        AnimatedSize(
                          duration: reduceMotion
                              ? Duration.zero
                              : const Duration(milliseconds: 220),
                          curve: Curves.easeOutCubic,
                          alignment: Alignment.topCenter,
                          child: _previewVisible
                              ? Padding(
                                  padding: const EdgeInsets.fromLTRB(
                                    34,
                                    8,
                                    0,
                                    12,
                                  ),
                                  child: Container(
                                    key: ValueKey(
                                      'editorial-navigation-preview-${widget.id}',
                                    ),
                                    padding: const EdgeInsets.all(12),
                                    decoration: BoxDecoration(
                                      color: widget.foreground.withValues(
                                        alpha: .06,
                                      ),
                                      border: Border(
                                        left: BorderSide(
                                          color: widget.lime,
                                          width: 3,
                                        ),
                                      ),
                                    ),
                                    child: Row(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        SizedBox(
                                          width: compact ? 62 : 84,
                                          height: compact ? 70 : 92,
                                          child: Image.asset(
                                            widget.previewAsset,
                                            fit: BoxFit.cover,
                                            excludeFromSemantics: true,
                                            errorBuilder: (_, _, _) =>
                                                ColoredBox(
                                                  color: widget.foreground
                                                      .withValues(alpha: .08),
                                                ),
                                          ),
                                        ),
                                        const SizedBox(width: 12),
                                        Expanded(
                                          child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              Text(
                                                widget.label,
                                                style: TextStyle(
                                                  color: widget.foreground,
                                                  fontWeight: FontWeight.w700,
                                                ),
                                              ),
                                              const SizedBox(height: 6),
                                              Text(
                                                widget.summary,
                                                style: TextStyle(
                                                  color: widget.foreground
                                                      .withValues(alpha: .78),
                                                  height: 1.45,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                )
                              : const SizedBox.shrink(),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _FeaturedWork extends StatelessWidget {
  const _FeaturedWork({
    required this.controller,
    required this.onViewProjects,
    required this.en,
  });

  final PortfolioController controller;
  final VoidCallback onViewProjects;
  final bool en;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.extension<EditorialStyle>()!;
    final entries = controller.visibleFeaturedProjects;
    final width = MediaQuery.sizeOf(context).width;
    final compact = width < 760;

    return ColoredBox(
      color: colors.paper,
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          compact ? 20 : 48,
          compact ? 48 : 88,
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
                      en ? 'SELECTED WORK' : 'KARYA PILIHAN',
                      style: TextStyle(
                        fontFamily: 'Mona Sans',
                        fontSize: compact ? 34 : 56,
                        height: .94,
                        fontWeight: FontWeight.w800,
                        letterSpacing: compact ? -1.4 : -2.4,
                        color: colors.ink,
                      ),
                    ),
                    Text(
                      '(${entries.length.toString().padLeft(2, '0')})',
                      style: editorialMetaStyle(colors, color: colors.muted),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                Container(height: 1, color: colors.ink.withValues(alpha: .18)),
                SizedBox(height: compact ? 24 : 40),
                if (entries.isEmpty)
                  Text(
                    en
                        ? 'No featured projects match this search or filter.'
                        : 'Belum ada karya pilihan yang cocok dengan pencarian atau filter ini.',
                    style: TextStyle(
                      fontFamily: 'Mona Sans',
                      fontSize: 16,
                      color: colors.ink,
                    ),
                  )
                else
                  for (var i = 0; i < entries.length; i++)
                    _FeaturedEntry(
                      entry: entries[i],
                      index: i,
                      en: en,
                      reverse: i.isOdd,
                      editorial: colors,
                    ),
                const SizedBox(height: 8),
                TextButton.icon(
                  onPressed: onViewProjects,
                  style: TextButton.styleFrom(
                    foregroundColor: colors.ink,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 0,
                      vertical: 14,
                    ),
                  ),
                  icon: const Icon(Icons.arrow_outward, size: 18),
                  label: Text(
                    en ? 'See all projects' : 'Lihat semua proyek',
                    style: const TextStyle(
                      fontWeight: FontWeight.w700,
                      decoration: TextDecoration.underline,
                      decorationThickness: 1.5,
                    ),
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

class _FeaturedEntry extends StatelessWidget {
  const _FeaturedEntry({
    required this.entry,
    required this.index,
    required this.en,
    required this.reverse,
    required this.editorial,
  });

  final PortfolioEntry entry;
  final int index;
  final bool en;
  final bool reverse;
  final EditorialStyle editorial;

  @override
  Widget build(BuildContext context) {
    final language = en ? PortfolioLanguage.en : PortfolioLanguage.id;
    final title = entry.titleFor(language);
    final summary = entry.summaryFor(language);
    final period = entry.period?.trim();
    final categories = entry.categories.take(2).join(' / ');
    final metadata = [
      if (period != null && period.isNotEmpty) period,
      if (entry.location != null && entry.location!.trim().isNotEmpty)
        entry.location!.trim(),
    ].join('  /  ');
    final compact = MediaQuery.sizeOf(context).width < 760;
    final plate = _FeaturedPlate(
      index: index,
      title: title,
      categories: categories,
      en: en,
      height: compact ? 300 : 480,
      colors: editorial,
    );
    final copy = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(
              '(${(index + 1).toString().padLeft(2, '0')})',
              style: editorialMetaStyle(editorial, color: editorial.muted),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Container(
                height: 1,
                color: editorial.ink.withValues(alpha: .18),
              ),
            ),
          ],
        ),
        const SizedBox(height: 18),
        Text(
          title,
          style: TextStyle(
            fontFamily: 'Mona Sans',
            fontSize: compact ? 28 : 38,
            height: 1.06,
            fontWeight: FontWeight.w800,
            letterSpacing: compact ? -0.8 : -1.2,
            color: editorial.ink,
          ),
        ),
        if (metadata.isNotEmpty || categories.isNotEmpty) ...[
          const SizedBox(height: 12),
          Text(
            [metadata, categories].where((v) => v.isNotEmpty).join('  /  '),
            style: editorialMetaStyle(editorial, color: editorial.muted),
          ),
        ],
        const SizedBox(height: 18),
        Text(
          summary,
          style: TextStyle(
            fontFamily: 'Mona Sans',
            fontSize: compact ? 15 : 17,
            height: 1.55,
            color: editorial.ink.withValues(alpha: .76),
          ),
        ),
        const SizedBox(height: 24),
        TextButton.icon(
          onPressed: () => Navigator.of(
            context,
          ).pushNamed('/projects/${entry.slug}${en ? '?lang=en' : ''}'),
          style: TextButton.styleFrom(
            foregroundColor: editorial.ink,
            padding: const EdgeInsets.symmetric(horizontal: 0, vertical: 12),
          ),
          icon: const Icon(Icons.arrow_outward, size: 18),
          label: Text(
            en ? 'Open project' : 'Buka proyek',
            style: const TextStyle(fontWeight: FontWeight.w700),
          ),
        ),
      ],
    );

    return Padding(
      padding: EdgeInsets.only(bottom: compact ? 40 : 72),
      child: InkWell(
        key: ValueKey('editorial-featured-project-${entry.slug}'),
        onTap: () => Navigator.of(
          context,
        ).pushNamed('/projects/${entry.slug}${en ? '?lang=en' : ''}'),
        child: compact
            ? Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [plate, const SizedBox(height: 24), copy],
              )
            : Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: reverse
                    ? [
                        Expanded(flex: 4, child: copy),
                        const SizedBox(width: 48),
                        Expanded(flex: 7, child: plate),
                      ]
                    : [
                        Expanded(flex: 7, child: plate),
                        const SizedBox(width: 48),
                        Expanded(flex: 4, child: copy),
                      ],
              ),
      ),
    );
  }
}

class _FeaturedPlate extends StatelessWidget {
  const _FeaturedPlate({
    required this.index,
    required this.title,
    required this.categories,
    required this.en,
    required this.height,
    required this.colors,
  });

  final int index;
  final String title;
  final String categories;
  final bool en;
  final double height;
  final EditorialStyle colors;

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    final background = index.isEven ? colors.darkOlive : colors.ink;
    final foreground = dark && index.isEven ? colors.ink : colors.paper;
    return SizedBox(
      height: height,
      width: double.infinity,
      child: ColoredBox(
        color: background,
        child: CustomPaint(
          key: const ValueKey('project-artwork-frame'),
          foregroundPainter: _ProjectArtworkFramePainter(
            color: foreground.withValues(alpha: .42),
          ),
          child: Stack(
            children: [
              Positioned.fill(
                child: IgnorePointer(
                  child: CustomPaint(
                    painter: _FeaturedMotifPainter(
                      index: index,
                      line: foreground.withValues(alpha: .15),
                      accent: colors.lime.withValues(alpha: .5),
                    ),
                  ),
                ),
              ),
              Positioned(
                right: -12,
                bottom: -height * .16,
                child: Text(
                  (index + 1).toString().padLeft(2, '0'),
                  style: TextStyle(
                    fontFamily: 'Mona Sans',
                    fontSize: height * .62,
                    height: .8,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -8,
                    color: foreground.withValues(alpha: .08),
                  ),
                ),
              ),
              Padding(
                padding: EdgeInsets.all(height > 400 ? 28 : 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(width: 40, height: 2, color: colors.lime),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            categories.isEmpty
                                ? 'PORTFOLIO / ${index + 1}'
                                : categories.toUpperCase(),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: editorialMetaStyle(
                              colors,
                              color: background.computeLuminance() > .5
                                  ? colors.onLime
                                  : colors.lime,
                              size: 10,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const Spacer(),
                    ConstrainedBox(
                      constraints: BoxConstraints(maxWidth: height * 1.2),
                      child: Text(
                        title,
                        maxLines: 3,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontFamily: 'Mona Sans',
                          fontSize: height > 400 ? 46 : 26,
                          height: .98,
                          fontWeight: FontWeight.w800,
                          letterSpacing: height > 400 ? -1.6 : -0.8,
                          color: foreground,
                        ),
                      ),
                    ),
                    const SizedBox(height: 14),
                    Text(
                      en ? 'VIEW PROJECT ↗' : 'LIHAT PROYEK ↗',
                      style: editorialMetaStyle(
                        colors,
                        color: foreground.withValues(alpha: .62),
                        size: 10,
                      ),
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

/// Abstract motifs keep the typographic project plates from reading as empty
/// colour fields while the owner's project photography is still being curated.
class _FeaturedMotifPainter extends CustomPainter {
  const _FeaturedMotifPainter({
    required this.index,
    required this.line,
    required this.accent,
  });

  final int index;
  final Color line;
  final Color accent;

  @override
  void paint(Canvas canvas, Size size) {
    final stroke = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.4
      ..color = line;
    final accentStroke = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.6
      ..color = accent;
    final w = size.width;
    final h = size.height;

    switch (index % 3) {
      case 0:
        for (var i = 0; i < 3; i++) {
          final rect = RRect.fromRectAndRadius(
            Rect.fromLTWH(w * .43 + i * 26, h * .10 + i * 34, w * .35, h * .32),
            const Radius.circular(5),
          );
          canvas.drawRRect(rect, i == 2 ? accentStroke : stroke);
          canvas.drawLine(
            Offset(rect.left, rect.top + 22),
            Offset(rect.right, rect.top + 22),
            stroke,
          );
          for (var row = 0; row < 3; row++) {
            canvas.drawLine(
              Offset(rect.left + 14, rect.top + 44 + row * 16),
              Offset(rect.left + rect.width * .58, rect.top + 44 + row * 16),
              stroke,
            );
          }
          canvas.drawCircle(
            Offset(rect.right - 22, rect.top + 11),
            3.5,
            stroke,
          );
        }
        canvas.drawCircle(Offset(w * .78, h * .63), h * .11, accentStroke);
        canvas.drawLine(
          Offset(w * .78 - h * .14, h * .63),
          Offset(w * .78 + h * .14, h * .63),
          stroke,
        );
        canvas.drawLine(
          Offset(w * .78, h * .63 - h * .14),
          Offset(w * .78, h * .63 + h * .14),
          stroke,
        );
      case 1:
        final baseline = h * .68;
        for (var i = 0; i < 7; i++) {
          final barHeight = h * (.10 + i * .062);
          final rect = Rect.fromLTWH(
            w * .46 + i * (w * .045 + 14),
            baseline - barHeight,
            w * .045,
            barHeight,
          );
          canvas.drawRect(rect, i == 5 ? accentStroke : stroke);
        }
        for (var i = 0; i < 4; i++) {
          final y = h * .22 + i * h * .14;
          canvas.drawLine(Offset(w * .44, y), Offset(w * .92, y), stroke);
        }
        canvas.drawLine(
          Offset(w * .44, baseline),
          Offset(w * .92, baseline),
          accentStroke,
        );
      case 2:
        for (var i = 0; i < 3; i++) {
          final rect = RRect.fromRectAndRadius(
            Rect.fromLTWH(w * .46 + i * 52, h * .12 + i * 26, w * .16, h * .52),
            const Radius.circular(18),
          );
          canvas.drawRRect(rect, i == 1 ? accentStroke : stroke);
          canvas.drawLine(
            Offset(rect.left + rect.width * .34, rect.top + 12),
            Offset(rect.left + rect.width * .66, rect.top + 12),
            stroke,
          );
          canvas.drawCircle(
            Offset(rect.left + rect.width / 2, rect.bottom - 14),
            4,
            stroke,
          );
          for (var row = 0; row < 3; row++) {
            canvas.drawLine(
              Offset(rect.left + 14, rect.top + 46 + row * 22),
              Offset(rect.right - 14, rect.top + 46 + row * 22),
              stroke,
            );
          }
        }
        canvas.drawCircle(Offset(w * .82, h * .76), h * .07, stroke);
    }
  }

  @override
  bool shouldRepaint(covariant _FeaturedMotifPainter oldDelegate) =>
      oldDelegate.index != index ||
      oldDelegate.line != line ||
      oldDelegate.accent != accent;
}

class _ProjectArtworkFramePainter extends CustomPainter {
  const _ProjectArtworkFramePainter({required this.color});

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.25;
    const corner = 16.0;
    final path = Path()
      ..moveTo(corner, 1)
      ..lineTo(size.width - corner, 1)
      ..lineTo(size.width - corner, size.height - 24)
      ..cubicTo(
        size.width - corner,
        size.height - 18,
        size.width - corner - 6,
        size.height - 18,
        size.width - corner - 12,
        size.height - 18,
      )
      ..lineTo(corner + 12, size.height - 18)
      ..cubicTo(
        corner + 2,
        size.height - 18,
        corner,
        size.height - 22,
        corner,
        size.height - 30,
      )
      ..lineTo(corner, 8);
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant _ProjectArtworkFramePainter oldDelegate) =>
      oldDelegate.color != color;
}

class _ContactBand extends StatelessWidget {
  const _ContactBand({
    required this.en,
    required this.onOpenCv,
    required this.onContact,
    required this.onCopyEmail,
    required this.onOpenLinkedIn,
  });
  final bool en;
  final VoidCallback onOpenCv, onContact, onCopyEmail, onOpenLinkedIn;
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.extension<EditorialStyle>()!;
    final dark = theme.brightness == Brightness.dark;
    final background = dark ? colors.ink : colors.darkOlive;
    final foreground = colors.paper;
    final accent = dark ? const Color(0xff386b00) : colors.lime;
    final meta = TextStyle(
      fontSize: 11,
      height: 1.25,
      letterSpacing: 1.6,
      fontWeight: FontWeight.w700,
      color: accent,
    );
    final body = TextStyle(
      fontFamily: 'Mona Sans',
      fontSize: 16,
      height: 1.55,
      color: foreground.withValues(alpha: .78),
    );
    return ColoredBox(
      color: background,
      child: Container(
        decoration: BoxDecoration(
          border: Border(top: BorderSide(color: colors.lime, width: 2)),
        ),
        child: LayoutBuilder(
          builder: (context, constraints) {
            final compact = constraints.maxWidth < 760;
            final displaySize = compact
                ? 42.0
                : (constraints.maxWidth >= 1180 ? 96.0 : 72.0);
            return Padding(
              padding: EdgeInsets.fromLTRB(
                compact ? 20 : 48,
                compact ? 52 : 88,
                compact ? 20 : 48,
                compact ? 44 : 72,
              ),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 1440),
                  child: SizedBox(
                    width: double.infinity,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Wrap(
                          alignment: WrapAlignment.spaceBetween,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          spacing: 16,
                          runSpacing: 8,
                          children: [
                            Text(
                              en ? '(12) CONTACT' : '(12) KONTAK',
                              style: meta,
                            ),
                            Text(
                              en
                                  ? 'JAKARTA, ID / GMT+7'
                                  : 'JAKARTA, ID / GMT+7',
                              style: meta.copyWith(
                                color: foreground.withValues(alpha: .62),
                              ),
                            ),
                          ],
                        ),
                        SizedBox(height: compact ? 28 : 40),
                        Text(
                          en ? 'Have an idea?' : 'Punya ide?',
                          style: TextStyle(
                            fontFamily: 'Mona Sans',
                            fontSize: displaySize,
                            height: .94,
                            fontWeight: FontWeight.w800,
                            letterSpacing: -displaySize * .03,
                            color: foreground,
                          ),
                        ),
                        Text(
                          en ? 'Let’s make it real.' : 'Mari diwujudkan.',
                          style: TextStyle(
                            fontFamily: editorialSerif,
                            fontStyle: FontStyle.italic,
                            fontSize: displaySize * 1.08,
                            height: .96,
                            letterSpacing: -1,
                            color: accent,
                          ),
                        ),
                        SizedBox(height: compact ? 18 : 24),
                        ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 620),
                          child: Text(
                            en
                                ? 'Open for internships, product work, and collaborations where thoughtful interface design matters.'
                                : 'Terbuka untuk magang, pekerjaan produk, dan kolaborasi yang menempatkan desain antarmuka yang matang sebagai prioritas.',
                            style: body,
                          ),
                        ),
                        SizedBox(height: compact ? 26 : 36),
                        Wrap(
                          spacing: 10,
                          runSpacing: 10,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [
                            FilledButton(
                              onPressed: onContact,
                              style: FilledButton.styleFrom(
                                backgroundColor: colors.lime,
                                foregroundColor: colors.onLime,
                                shape: const RoundedRectangleBorder(),
                                minimumSize: const Size(44, 48),
                              ),
                              child: Text(
                                en ? 'Start a conversation' : 'Hubungi',
                              ),
                            ),
                            OutlinedButton(
                              style: OutlinedButton.styleFrom(
                                foregroundColor: foreground,
                                minimumSize: const Size(44, 48),
                                shape: const RoundedRectangleBorder(),
                                side: BorderSide(
                                  color: foreground.withValues(alpha: .45),
                                ),
                              ),
                              onPressed: onOpenCv,
                              child: Text(en ? 'Open CV' : 'Buka CV'),
                            ),
                            TextButton(
                              style: TextButton.styleFrom(
                                foregroundColor: foreground,
                                minimumSize: const Size(44, 48),
                                side: BorderSide.none,
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                ),
                                textStyle: const TextStyle(
                                  fontWeight: FontWeight.w600,
                                  decoration: TextDecoration.underline,
                                  decorationThickness: 1.5,
                                ),
                              ),
                              onPressed: onCopyEmail,
                              child: Text(en ? 'Copy email' : 'Salin email'),
                            ),
                            TextButton(
                              style: TextButton.styleFrom(
                                foregroundColor: foreground,
                                minimumSize: const Size(44, 48),
                                side: BorderSide.none,
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                ),
                                textStyle: const TextStyle(
                                  fontWeight: FontWeight.w600,
                                  decoration: TextDecoration.underline,
                                  decorationThickness: 1.5,
                                ),
                              ),
                              onPressed: onOpenLinkedIn,
                              child: const Text('LinkedIn'),
                            ),
                          ],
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
    );
  }
}

class _LogoSplash extends StatelessWidget {
  const _LogoSplash({
    required this.controller,
    required this.en,
    required this.onSkip,
  });

  final AnimationController controller;
  final bool en;
  final VoidCallback onSkip;

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: controller,
    builder: (context, _) {
      final progress = controller.value;
      final fadeOut = Curves.easeInCubic.transform(
        ((progress - .82) / .18).clamp(0.0, 1.0),
      );
      final markSize = (MediaQuery.sizeOf(context).width * .82)
          .clamp(0.0, 320.0)
          .toDouble();
      return FractionalTranslation(
        translation: Offset(0, -fadeOut),
        child: ColoredBox(
          key: const ValueKey('editorial-logo-splash'),
          color: Theme.of(context).colorScheme.surface,
          child: SafeArea(
            child: Stack(
              children: [
                Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Semantics(
                        image: true,
                        label: en
                            ? 'Warrick portfolio mark'
                            : 'Logo portfolio Warrick',
                        child: ExcludeSemantics(
                          child: Image.asset(
                            'assets/animations/warrick_logo_splash.gif',
                            key: const ValueKey('portfolio-mark-splash'),
                            width: markSize,
                            height: markSize,
                            fit: BoxFit.contain,
                            errorBuilder: (context, error, stackTrace) =>
                                SizedBox(
                                  width: markSize,
                                  height: markSize,
                                  child: Center(
                                    child: Text(
                                      'W',
                                      style: Theme.of(context)
                                          .textTheme
                                          .displayLarge
                                          ?.copyWith(fontSize: 96),
                                    ),
                                  ),
                                ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        'MUHAMMAD VARIAN WARRICK',
                        textAlign: TextAlign.center,
                        style: Theme.of(context).textTheme.labelMedium
                            ?.copyWith(
                              color: Theme.of(context).colorScheme.onSurface,
                              fontWeight: FontWeight.w700,
                              letterSpacing: 1.2,
                            ),
                      ),
                    ],
                  ),
                ),
                Positioned(
                  right: 16,
                  bottom: 16,
                  child: TextButton(
                    key: const ValueKey('editorial-skip-splash'),
                    style: TextButton.styleFrom(
                      foregroundColor: Theme.of(context).colorScheme.onSurface,
                    ),
                    onPressed: onSkip,
                    child: Text(en ? 'Skip intro' : 'Lewati intro'),
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    },
  );
}

class _EditorialContourPainter extends CustomPainter {
  const _EditorialContourPainter({required this.offset, required this.color});

  final double offset;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final shift = (offset * .06) % 120;
    final paint = Paint()
      ..color = color.withValues(alpha: .11)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;

    for (var i = 0; i < 8; i++) {
      final inset = i * 17.0;
      final path = Path()
        ..moveTo(size.width * .96 - inset, -70 + shift)
        ..cubicTo(
          size.width * .68 - inset,
          size.height * .18 + shift,
          size.width * 1.04 - inset,
          size.height * .34 + shift,
          size.width * .78 - inset,
          size.height * .52 + shift,
        )
        ..cubicTo(
          size.width * .54 - inset,
          size.height * .72 + shift,
          size.width * .99 - inset,
          size.height * .86 + shift,
          size.width * .72 - inset,
          size.height + 70 + shift,
        );
      canvas.drawPath(path, paint);
    }
  }

  @override
  bool shouldRepaint(covariant _EditorialContourPainter oldDelegate) =>
      oldDelegate.offset != offset || oldDelegate.color != color;
}

class _EditorialFooter extends StatelessWidget {
  const _EditorialFooter({
    required this.en,
    required this.onContact,
    required this.onOpenCv,
    required this.onOpenLinkedIn,
    required this.onNavigate,
  });
  final bool en;
  final VoidCallback onContact, onOpenCv, onOpenLinkedIn;
  final ValueChanged<String> onNavigate;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.extension<EditorialStyle>()!;
    final dark = theme.brightness == Brightness.dark;
    final background = dark ? colors.ink : colors.darkOlive;
    final foreground = colors.paper;
    final accent = dark ? const Color(0xff386b00) : colors.lime;

    Widget link(String label, VoidCallback onTap) => TextButton(
      onPressed: onTap,
      style: TextButton.styleFrom(
        foregroundColor: foreground,
        alignment: Alignment.centerLeft,
        padding: const EdgeInsets.symmetric(horizontal: 0, vertical: 10),
        minimumSize: const Size(44, 44),
        visualDensity: VisualDensity.standard,
        side: BorderSide.none,
        textStyle: const TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.w600,
          letterSpacing: .4,
          decoration: TextDecoration.underline,
          decorationThickness: 1.2,
          decorationColor: Color(0x66f4f4ed),
        ),
      ),
      child: Text(label),
    );

    Widget section(String title, List<Widget> children) => Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          title,
          style: TextStyle(
            fontSize: 10,
            height: 1.25,
            letterSpacing: 1.8,
            fontWeight: FontWeight.w700,
            color: foreground.withValues(alpha: .54),
          ),
        ),
        const SizedBox(height: 10),
        ...children,
      ],
    );

    return ColoredBox(
      key: const ValueKey('editorial-footer'),
      color: colors.lime,
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          MediaQuery.sizeOf(context).width < 760 ? 8 : 16,
          MediaQuery.sizeOf(context).width < 760 ? 8 : 16,
          MediaQuery.sizeOf(context).width < 760 ? 8 : 16,
          0,
        ),
        child: Container(
          decoration: BoxDecoration(
            color: background,
            border: Border(top: BorderSide(color: colors.lime, width: 2)),
          ),
          child: LayoutBuilder(
            builder: (context, constraints) {
              final compact = constraints.maxWidth < 760;
              final portraitWidth =
                  (constraints.maxWidth * (compact ? .48 : .29))
                      .clamp(compact ? 140.0 : 240.0, compact ? 220.0 : 400.0)
                      .toDouble();
              final displaySize = compact ? 36.0 : 76.0;
              Widget footerPortrait() => SizedBox(
                key: const ValueKey('editorial-footer-portrait'),
                width: portraitWidth,
                height: portraitWidth * 1.18,
                child: ExcludeSemantics(
                  child: Image.asset(
                    'assets/redesign/editorial_teal/portraits/portrait-desktop.png',
                    fit: BoxFit.contain,
                    errorBuilder: (_, _, _) => const SizedBox.shrink(),
                  ),
                ),
              );

              return Padding(
                padding: EdgeInsets.fromLTRB(
                  compact ? 20 : 48,
                  compact ? 44 : 72,
                  compact ? 20 : 48,
                  compact ? 24 : 32,
                ),
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 1440),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Expanded(
                              child: Text(
                                'VARIAN WARRICK',
                                style: TextStyle(
                                  fontFamily: 'Mona Sans',
                                  fontSize: displaySize,
                                  height: .86,
                                  fontWeight: FontWeight.w900,
                                  letterSpacing: -displaySize * .045,
                                  color: foreground,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        Text(
                          en
                              ? 'INFORMATION SYSTEMS / UI-UX / JAKARTA'
                              : 'SISTEM INFORMASI / UI-UX / JAKARTA',
                          style: TextStyle(
                            fontSize: 11,
                            height: 1.25,
                            letterSpacing: 1.6,
                            fontWeight: FontWeight.w600,
                            color: accent,
                          ),
                        ),
                        SizedBox(height: compact ? 34 : 56),
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Expanded(
                              child: Wrap(
                                spacing: compact ? 32 : 72,
                                runSpacing: 28,
                                crossAxisAlignment: WrapCrossAlignment.start,
                                children: [
                                  section(en ? 'EXPLORE' : 'JELAJAH', [
                                    link(
                                      en ? 'HOME' : 'BERANDA',
                                      () => onNavigate('home'),
                                    ),
                                    link(
                                      en ? 'PROJECTS' : 'PROYEK',
                                      () => onNavigate('projects'),
                                    ),
                                    link(
                                      en ? 'PROFILE' : 'PROFIL',
                                      () => onNavigate('about'),
                                    ),
                                    link(
                                      en ? 'CONTACT' : 'KONTAK',
                                      () => onNavigate('contact'),
                                    ),
                                  ]),
                                  section(en ? 'CONTACT' : 'KONTAK', [
                                    link('CV', onOpenCv),
                                    link(
                                      en ? 'Write a message' : 'Kirim pesan',
                                      onContact,
                                    ),
                                  ]),
                                  section('SOCIAL', [
                                    link('LINKEDIN ↗', onOpenLinkedIn),
                                    link(
                                      en ? 'Back to top' : 'Kembali ke atas',
                                      () => onNavigate('home'),
                                    ),
                                  ]),
                                ],
                              ),
                            ),
                            if (!compact) ...[
                              const SizedBox(width: 32),
                              footerPortrait(),
                            ],
                          ],
                        ),
                        if (compact) ...[
                          const SizedBox(height: 20),
                          Align(
                            alignment: Alignment.centerRight,
                            child: footerPortrait(),
                          ),
                        ],
                        SizedBox(height: compact ? 36 : 56),
                        Container(
                          height: 1,
                          color: foreground.withValues(alpha: .18),
                        ),
                        const SizedBox(height: 16),
                        Wrap(
                          alignment: WrapAlignment.spaceBetween,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          spacing: 16,
                          runSpacing: 8,
                          children: [
                            Text(
                              '© 2026 MUHAMMAD VARIAN WARRICK',
                              style: TextStyle(
                                fontSize: 10,
                                height: 1.25,
                                letterSpacing: 1.4,
                                fontWeight: FontWeight.w600,
                                color: foreground.withValues(alpha: .62),
                              ),
                            ),
                            Text(
                              en
                                  ? 'BUILT WITH FLUTTER'
                                  : 'DIBUAT DENGAN FLUTTER',
                              style: TextStyle(
                                fontSize: 10,
                                height: 1.25,
                                letterSpacing: 1.4,
                                fontWeight: FontWeight.w600,
                                color: foreground.withValues(alpha: .62),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}
