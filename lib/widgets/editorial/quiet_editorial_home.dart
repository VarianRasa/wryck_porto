import 'package:flutter/material.dart';

import '../../controllers/portfolio_controller.dart';
import '../../data/portfolio_content.dart'
    show featuredProjectSlugs, projectFilters;
import '../../models/portfolio_models.dart';
import '../../theme/quiet_editorial_icons.dart';
import '../../theme/quiet_editorial_theme.dart';
import '../contact_bar.dart';
import 'jakarta_realtime_footer.dart';

class QuietEditorialHome extends StatefulWidget {
  const QuietEditorialHome({
    super.key,
    required this.controller,
    required this.searchController,
    required this.projectIndexKey,
    required this.activeProjectSlug,
    required this.experienceSectionKey,
    required this.educationSectionKey,
    required this.skillsSectionKey,
    required this.onNavigateToSection,
    required this.onOpenProjects,
    required this.headline,
    required this.summary,
    required this.onOpenCv,
    required this.onContact,
    required this.onCopyEmail,
    required this.onOpenLinkedIn,
    required this.onViewProfile,
  });

  final PortfolioController controller;
  final TextEditingController searchController;
  final GlobalKey projectIndexKey;
  final ValueNotifier<String?> activeProjectSlug;
  final GlobalKey experienceSectionKey;
  final GlobalKey educationSectionKey;
  final GlobalKey skillsSectionKey;
  final ValueChanged<String> onNavigateToSection;
  final VoidCallback onOpenProjects;
  final String headline;
  final String summary;
  final VoidCallback onOpenCv;
  final VoidCallback onContact;
  final VoidCallback onCopyEmail;
  final VoidCallback onOpenLinkedIn;
  final VoidCallback onViewProfile;

  @override
  State<QuietEditorialHome> createState() => _QuietEditorialHomeState();
}

class _QuietEditorialHomeState extends State<QuietEditorialHome> {
  String? _activeWorkSlug;
  String? _activeBackgroundSlug;
  String? _activeElsewhereKey;

  bool get _isEnglish => widget.controller.language == PortfolioLanguage.en;

  void _openDetail(String route) {
    Navigator.of(context).pushNamed(
      '$route${_isEnglish ? '?lang=en' : ''}',
    );
  }

  String _yearLabel(PortfolioEntry entry) {
    const yearOverrides = <String, String>{
      'smart-employee-jsc-redesign': '2024–25',
      'jakarta-smart-city-internship': '2024–25',
    };
    final override = yearOverrides[entry.slug];
    if (override != null) return override;
    final period = entry.period;
    if (period == null) return _isEnglish ? 'Ongoing' : 'Kini';
    final years = RegExp(
      r'(?:19|20)\d{2}',
    ).allMatches(period).map((match) => int.parse(match.group(0)!)).toList();
    final isPresent = RegExp(
      r'\b(present|sekarang|kini)\b',
      caseSensitive: false,
    ).hasMatch(period);
    if (years.isNotEmpty && isPresent) {
      return '${years.first} – ${_isEnglish ? 'Present' : 'Kini'}';
    }
    if (years.length > 1 && years.first != years.last) {
      return '${years.first}–${years.last}';
    }
    return years.isEmpty
        ? (_isEnglish ? 'Ongoing' : 'Kini')
        : years.first.toString();
  }

  (int, int) _sortKeyFor(PortfolioEntry entry) {
    final period = entry.period;
    if (period == null || period.trim().isEmpty) {
      return (2025, 1);
    }
    final isPresent = RegExp(
      r'\b(present|sekarang|kini)\b',
      caseSensitive: false,
    ).hasMatch(period);
    final years = RegExp(
      r'(?:19|20)\d{2}',
    ).allMatches(period).map((match) => int.parse(match.group(0)!)).toList();
    if (years.isEmpty) return (2025, 1);
    return (years.reduce((a, b) => a > b ? a : b), isPresent ? 2 : 0);
  }

  bool _isFeatured(PortfolioEntry entry) =>
      widget.controller.pageSettings.featuredProjectSlugs.contains(
        entry.slug,
      ) ||
      featuredProjectSlugs.contains(entry.slug);

  List<PortfolioEntry> _orderedProjects(List<PortfolioEntry> projects) {
    final sorted = List<PortfolioEntry>.of(projects);
    sorted.sort((a, b) {
      final (yearA, ongoingA) = _sortKeyFor(a);
      final (yearB, ongoingB) = _sortKeyFor(b);
      final yearCompare = yearB.compareTo(yearA);
      if (yearCompare != 0) return yearCompare;
      final ongoingCompare = ongoingB.compareTo(ongoingA);
      if (ongoingCompare != 0) return ongoingCompare;
      final aFeatured = _isFeatured(a) ? 0 : 1;
      final bFeatured = _isFeatured(b) ? 0 : 1;
      if (aFeatured != bFeatured) return aFeatured.compareTo(bFeatured);
      return 0;
    });
    return sorted;
  }

  List<PortfolioEntry> _entriesForBackground(Set<PortfolioEntryKind> kinds) {
    return widget.controller.entries
        .where((entry) => kinds.contains(entry.kind))
        .toList(growable: false);
  }

  String _shortSubtitle(PortfolioEntry entry) {
    final sub = entry.subtitleFor(widget.controller.language);
    if (sub != null && sub.trim().isNotEmpty) {
      return sub.trim();
    }
    return entry.summaryFor(widget.controller.language);
  }

  @override
  Widget build(BuildContext context) {
    final tokens = QuietEditorialTokens.of(context);
    final theme = Theme.of(context);
    final profile = widget.controller.entryBySlug['profile'];
    final profileName =
        profile?.titleFor(widget.controller.language) ??
        'Muhammad Varian Warrick';
    final phoneActions = widget.controller.contactActions
        .where((action) => action.label.toLowerCase() == 'telepon')
        .toList(growable: false);

    final internshipEntry =
        widget.controller.entryBySlug['jakarta-smart-city-internship'];
    final smartEmployeeEntry =
        widget.controller.entryBySlug['smart-employee-jsc-redesign'];
    final educationEntry =
        widget.controller.entryBySlug['upnvj-information-system'];
    final volunteeringEntry =
        widget.controller.entryBySlug['mabim-fik-upnvj'];

    final backgroundEntries = _entriesForBackground({
      PortfolioEntryKind.skill,
      PortfolioEntryKind.certification,
      PortfolioEntryKind.tools,
      PortfolioEntryKind.language,
    });

    final emailAddress =
        (widget.controller.contactActions
                    .where((a) => a.label.toLowerCase() == 'email')
                    .firstOrNull
                    ?.value ??
                'm.varianwarrick04@gmail.com')
            .replaceFirst(RegExp(r'^mailto:'), '')
            .trim();

    return Scaffold(
      key: const ValueKey('quiet-editorial-home'),
      backgroundColor: tokens.canvas,
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final width = constraints.maxWidth;
            final isNarrow = width < 640;
            final isCompact = width < 350;
            final isTwoColumn = width >= 520;
            final horizontalPadding = isCompact
                ? 20.0
                : isNarrow
                ? 24.0
                : 24.0;
            final topPadding = isNarrow ? 32.0 : 80.0;
            final bottomPadding = isNarrow ? 48.0 : 72.0;

            return SingleChildScrollView(
              key: const ValueKey('portfolio-scroll-view'),
              padding: EdgeInsets.fromLTRB(
                horizontalPadding,
                topPadding,
                horizontalPadding,
                bottomPadding,
              ),
              child: Center(
                child: ConstrainedBox(
                  key: const ValueKey('quiet-editorial-content'),
                  constraints: const BoxConstraints(maxWidth: 550),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _BenjiHeader(
                        name: profileName,
                        controller: widget.controller,
                        isEnglish: _isEnglish,
                      ),
                      const SizedBox(height: 20),
                      Text(
                        widget.headline,
                        key: const ValueKey('quiet-editorial-headline'),
                        style: QuietEditorialTheme.withWeight(
                          theme.textTheme.bodyMedium,
                          FontWeight.w500,
                        )?.copyWith(color: tokens.textPrimary),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        widget.summary,
                        key: const ValueKey('quiet-editorial-summary'),
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: tokens.textSecondary,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 12,
                        runSpacing: 2,
                        children: [
                          TextButton(
                            key: const ValueKey('quiet-profile-link'),
                            onPressed: widget.onViewProfile,
                            style: QuietEditorialTheme.textLinkStyle(context),
                            child: Text(_isEnglish ? 'Profile' : 'Profil'),
                          ),
                          TextButton(
                            key: const ValueKey('quiet-contact-form'),
                            onPressed: widget.onContact,
                            style: QuietEditorialTheme.textLinkStyle(context),
                            child: Text(_isEnglish ? 'Contact' : 'Kontak'),
                          ),
                          TextButton(
                            key: const ValueKey('quiet-contact-copy-email'),
                            onPressed: widget.onCopyEmail,
                            style: QuietEditorialTheme.textLinkStyle(context),
                            child: Text(
                              _isEnglish ? 'Copy email' : 'Salin email',
                            ),
                          ),
                          TextButton(
                            key: const ValueKey('quiet-contact-linkedin'),
                            onPressed: widget.onOpenLinkedIn,
                            style: QuietEditorialTheme.textLinkStyle(context),
                            child: const Text('LinkedIn'),
                          ),
                          TextButton(
                            key: const ValueKey('quiet-contact-cv'),
                            onPressed: widget.onOpenCv,
                            style: QuietEditorialTheme.textLinkStyle(context),
                            child: Text(_isEnglish ? 'Open CV' : 'Buka CV'),
                          ),
                        ],
                      ),
                      const SizedBox(height: 36),

                      // Section 1: Work & Education
                      _EditorialSectionBlock(
                        key: widget.experienceSectionKey,
                        label: _isEnglish ? 'Work' : 'Pengalaman',
                        twoColumn: isTwoColumn,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            if (internshipEntry != null)
                              _BenjiIndexRow(
                                rowKey: ValueKey(
                                  'quiet-background-row-${internshipEntry.slug}',
                                ),
                                title: internshipEntry.subtitleFor(
                                      widget.controller.language,
                                    ) ??
                                    internshipEntry.titleFor(
                                      widget.controller.language,
                                    ),
                                description: _isEnglish
                                    ? 'UI/UX Designer Intern'
                                    : 'Magang UI/UX Designer',
                                trailing: '2024 – 2025',
                                isTwoColumn: isTwoColumn,
                                active: _activeWorkSlug == internshipEntry.slug,
                                dimmed: _activeWorkSlug != null &&
                                    _activeWorkSlug != internshipEntry.slug,
                                onHoverChanged: (hover) => setState(
                                  () => _activeWorkSlug =
                                      hover ? internshipEntry.slug : null,
                                ),
                                onFocusChanged: (focus) {
                                  if (focus) {
                                    setState(
                                      () =>
                                          _activeWorkSlug = internshipEntry.slug,
                                    );
                                  }
                                },
                                onTap: () => _openDetail(
                                  '/detail/${internshipEntry.slug}',
                                ),
                              ),
                            if (smartEmployeeEntry != null)
                              _BenjiIndexRow(
                                rowKey: const ValueKey(
                                  'quiet-work-sub-smart-employee',
                                ),
                                title: 'Smart Employee',
                                description: _isEnglish
                                    ? 'UX evaluation & web redesign'
                                    : 'Evaluasi UX & redesign web',
                                indented: true,
                                isTwoColumn: isTwoColumn,
                                active:
                                    _activeWorkSlug == smartEmployeeEntry.slug,
                                dimmed: _activeWorkSlug != null &&
                                    _activeWorkSlug != smartEmployeeEntry.slug,
                                onHoverChanged: (hover) => setState(
                                  () => _activeWorkSlug =
                                      hover ? smartEmployeeEntry.slug : null,
                                ),
                                onFocusChanged: (focus) {
                                  if (focus) {
                                    setState(
                                      () => _activeWorkSlug =
                                          smartEmployeeEntry.slug,
                                    );
                                  }
                                },
                                onTap: () => _openDetail(
                                  '/projects/${smartEmployeeEntry.slug}',
                                ),
                              ),
                            if (educationEntry != null)
                              KeyedSubtree(
                                key: widget.educationSectionKey,
                                child: _BenjiIndexRow(
                                  rowKey: ValueKey(
                                    'quiet-background-row-${educationEntry.slug}',
                                  ),
                                  title: 'UPN Veteran Jakarta',
                                  description: _isEnglish
                                      ? 'BSc Information Systems (GPA 3.89)'
                                      : 'S1 Sistem Informasi (IPK 3.89)',
                                  trailing: '2022 – 2026',
                                  isTwoColumn: isTwoColumn,
                                  active:
                                      _activeWorkSlug == educationEntry.slug,
                                  dimmed: _activeWorkSlug != null &&
                                      _activeWorkSlug != educationEntry.slug,
                                  onHoverChanged: (hover) => setState(
                                    () => _activeWorkSlug =
                                        hover ? educationEntry.slug : null,
                                  ),
                                  onFocusChanged: (focus) {
                                    if (focus) {
                                      setState(
                                        () => _activeWorkSlug =
                                            educationEntry.slug,
                                      );
                                    }
                                  },
                                  onTap: () => _openDetail(
                                    '/detail/${educationEntry.slug}',
                                  ),
                                ),
                              ),
                            if (volunteeringEntry != null)
                              _BenjiIndexRow(
                                rowKey: ValueKey(
                                  'quiet-background-row-${volunteeringEntry.slug}',
                                ),
                                title: volunteeringEntry.titleFor(
                                  widget.controller.language,
                                ),
                                description: _isEnglish
                                    ? 'Event Committee · 150+ participants'
                                    : 'Panitia Acara · 150+ peserta',
                                trailing: '2022',
                                isTwoColumn: isTwoColumn,
                                active:
                                    _activeWorkSlug == volunteeringEntry.slug,
                                dimmed: _activeWorkSlug != null &&
                                    _activeWorkSlug != volunteeringEntry.slug,
                                onHoverChanged: (hover) => setState(
                                  () => _activeWorkSlug =
                                      hover ? volunteeringEntry.slug : null,
                                ),
                                onFocusChanged: (focus) {
                                  if (focus) {
                                    setState(
                                      () => _activeWorkSlug =
                                          volunteeringEntry.slug,
                                    );
                                  }
                                },
                                onTap: () => _openDetail(
                                  '/detail/${volunteeringEntry.slug}',
                                ),
                              ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 28),

                      // Section 2: Projects (Selected work)
                      _EditorialSectionBlock(
                        key: widget.projectIndexKey,
                        label: 'Selected work',
                        labelKey: const ValueKey('quiet-project-index-heading'),
                        twoColumn: isTwoColumn,
                        child: _ProjectsColumn(
                          controller: widget.controller,
                          searchController: widget.searchController,
                          activeProjectSlug: widget.activeProjectSlug,
                          isEnglish: _isEnglish,
                          isTwoColumn: isTwoColumn,
                          orderedProjects: _orderedProjects(
                            widget.controller.visibleProjects,
                          ),
                          yearLabelFor: _yearLabel,
                          shortSubtitleFor: _shortSubtitle,
                          onOpenProject: (slug) =>
                              _openDetail('/projects/$slug'),
                        ),
                      ),

                      const SizedBox(height: 28),

                      // Section 3: Skills & Background
                      _EditorialSectionBlock(
                        key: widget.skillsSectionKey,
                        label: _isEnglish ? 'Skills' : 'Keahlian',
                        labelKey: const ValueKey(
                          'quiet-background-index-heading',
                        ),
                        twoColumn: isTwoColumn,
                        child: Column(
                          key: const ValueKey('quiet-background-index'),
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            for (final entry in backgroundEntries)
                              _BenjiIndexRow(
                                rowKey: ValueKey(
                                  'quiet-background-row-${entry.slug}',
                                ),
                                title: entry.titleFor(
                                  widget.controller.language,
                                ),
                                description: entry.summaryFor(
                                  widget.controller.language,
                                ),
                                isTwoColumn: isTwoColumn,
                                singleLineDescription: false,
                                active: _activeBackgroundSlug == entry.slug,
                                dimmed: _activeBackgroundSlug != null &&
                                    _activeBackgroundSlug != entry.slug,
                                onHoverChanged: (hover) => setState(
                                  () => _activeBackgroundSlug =
                                      hover ? entry.slug : null,
                                ),
                                onFocusChanged: (focus) {
                                  if (focus) {
                                    setState(
                                      () => _activeBackgroundSlug = entry.slug,
                                    );
                                  }
                                },
                                onTap: () => _openDetail('/detail/${entry.slug}'),
                              ),
                            if (widget
                                .controller
                                .pageSettings
                                .currentlyExploring
                                .isNotEmpty)
                              Padding(
                                padding: const EdgeInsets.only(top: 8),
                                child: Text(
                                  '${_isEnglish ? 'Exploring' : 'Dipelajari'}: ${widget.controller.pageSettings.currentlyExploring.join(' · ')}',
                                  key: const ValueKey(
                                    'quiet-currently-exploring',
                                  ),
                                  style: theme.textTheme.bodySmall?.copyWith(
                                    color: tokens.textMuted,
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 28),

                      // Section 4: Elsewhere / Contact
                      _EditorialSectionBlock(
                        label: _isEnglish ? 'Elsewhere' : 'Tautan',
                        twoColumn: isTwoColumn,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            _BenjiIndexRow(
                              rowKey: const ValueKey('quiet-footer-email'),
                              title: 'Email',
                              description: emailAddress,
                              isTwoColumn: isTwoColumn,
                              active: _activeElsewhereKey == 'email',
                              dimmed: _activeElsewhereKey != null &&
                                  _activeElsewhereKey != 'email',
                              onHoverChanged: (h) => setState(
                                () => _activeElsewhereKey = h ? 'email' : null,
                              ),
                              onFocusChanged: (f) {
                                if (f) {
                                  setState(() => _activeElsewhereKey = 'email');
                                }
                              },
                              onTap: widget.onCopyEmail,
                            ),
                            _BenjiIndexRow(
                              rowKey: const ValueKey('quiet-footer-linkedin'),
                              title: 'LinkedIn',
                              description: '/in/muhammad-varian-warrick',
                              isTwoColumn: isTwoColumn,
                              active: _activeElsewhereKey == 'linkedin',
                              dimmed: _activeElsewhereKey != null &&
                                  _activeElsewhereKey != 'linkedin',
                              onHoverChanged: (h) => setState(
                                () =>
                                    _activeElsewhereKey = h ? 'linkedin' : null,
                              ),
                              onFocusChanged: (f) {
                                if (f) {
                                  setState(
                                    () => _activeElsewhereKey = 'linkedin',
                                  );
                                }
                              },
                              onTap: widget.onOpenLinkedIn,
                            ),
                            _BenjiIndexRow(
                              rowKey: const ValueKey('quiet-footer-cv'),
                              title: _isEnglish ? 'Curriculum Vitae' : 'CV',
                              description: _isEnglish ? 'PDF preview' : 'Pratinjau PDF',
                              isTwoColumn: isTwoColumn,
                              active: _activeElsewhereKey == 'cv',
                              dimmed: _activeElsewhereKey != null &&
                                  _activeElsewhereKey != 'cv',
                              onHoverChanged: (h) => setState(
                                () => _activeElsewhereKey = h ? 'cv' : null,
                              ),
                              onFocusChanged: (f) {
                                if (f) {
                                  setState(() => _activeElsewhereKey = 'cv');
                                }
                              },
                              onTap: widget.onOpenCv,
                            ),
                            _BenjiIndexRow(
                              rowKey: const ValueKey('quiet-footer-admin'),
                              title: 'Admin',
                              description: _isEnglish
                                  ? 'Portfolio editor'
                                  : 'Panel editor',
                              isTwoColumn: isTwoColumn,
                              active: _activeElsewhereKey == 'admin',
                              dimmed: _activeElsewhereKey != null &&
                                  _activeElsewhereKey != 'admin',
                              onHoverChanged: (h) => setState(
                                () => _activeElsewhereKey = h ? 'admin' : null,
                              ),
                              onFocusChanged: (f) {
                                if (f) {
                                  setState(() => _activeElsewhereKey = 'admin');
                                }
                              },
                              onTap: () =>
                                  Navigator.of(context).pushNamed('/admin'),
                            ),
                            if (phoneActions.isNotEmpty) ...[
                              const SizedBox(height: 4),
                              ContactBar(
                                key: const ValueKey(
                                  'quiet-contact-phone-actions',
                                ),
                                actions: phoneActions,
                                alignment: WrapAlignment.start,
                              ),
                            ],
                          ],
                        ),
                      ),

                      const SizedBox(height: 28),
                      JakartaRealtimeFooter(isEnglish: _isEnglish),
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
}

class _BenjiHeader extends StatelessWidget {
  const _BenjiHeader({
    required this.name,
    required this.controller,
    required this.isEnglish,
  });

  final String name;
  final PortfolioController controller;
  final bool isEnglish;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final tokens = QuietEditorialTokens.of(context);
    final idSelected = controller.language == PortfolioLanguage.id;
    final enSelected = controller.language == PortfolioLanguage.en;

    ButtonStyle languageStyle(bool selected) => ButtonStyle(
      minimumSize: const WidgetStatePropertyAll(Size(36, 44)),
      padding: const WidgetStatePropertyAll(
        EdgeInsets.symmetric(horizontal: 4),
      ),
      foregroundColor: WidgetStateProperty.resolveWith<Color?>((states) {
        if (selected ||
            states.contains(WidgetState.hovered) ||
            states.contains(WidgetState.focused) ||
            states.contains(WidgetState.pressed)) {
          return tokens.textPrimary;
        }
        return tokens.textMuted;
      }),
      textStyle: WidgetStatePropertyAll(
        QuietEditorialTheme.withWeight(
          theme.textTheme.labelMedium,
          selected ? FontWeight.w600 : FontWeight.w400,
        ),
      ),
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Expanded(
              child: Text(
                name,
                key: const ValueKey('quiet-editorial-identity-name'),
                style: QuietEditorialTheme.withWeight(
                  theme.textTheme.bodyMedium,
                  FontWeight.w500,
                )?.copyWith(color: tokens.textPrimary),
              ),
            ),
            const SizedBox(width: 8),
            TextButton(
              key: const ValueKey('quiet-language-id'),
              onPressed: () => controller.setLanguage(PortfolioLanguage.id),
              style: languageStyle(idSelected),
              child: const Text('ID'),
            ),
            TextButton(
              key: const ValueKey('quiet-language-en'),
              onPressed: () => controller.setLanguage(PortfolioLanguage.en),
              style: languageStyle(enSelected),
              child: const Text('EN'),
            ),
            _ThemeCycleButton(
              themeMode: controller.themeMode,
              isEnglish: isEnglish,
              mutedColor: tokens.textMuted,
              onCycle: () {
                final nextMode = switch (controller.themeMode) {
                  ThemeMode.system => ThemeMode.dark,
                  ThemeMode.dark => ThemeMode.light,
                  ThemeMode.light => ThemeMode.system,
                };
                controller.setThemeMode(nextMode);
              },
            ),
          ],
        ),
        SizedBox(
          height: 30,
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              Align(
                alignment: Alignment.bottomCenter,
                child: Divider(height: 1, color: tokens.borderSubtle),
              ),
              Positioned(
                right: 0,
                bottom: 0,
                child: WarrickDoodle(isEnglish: isEnglish),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _ThemeCycleButton extends StatelessWidget {
  const _ThemeCycleButton({
    required this.themeMode,
    required this.isEnglish,
    required this.mutedColor,
    required this.onCycle,
  });

  final ThemeMode themeMode;
  final bool isEnglish;
  final Color mutedColor;
  final VoidCallback onCycle;

  @override
  Widget build(BuildContext context) {
    final (icon, tooltip) = switch (themeMode) {
      ThemeMode.system => (
        QuietEditorialIcons.appearance,
        isEnglish
            ? 'Theme: System (click for Dark)'
            : 'Tema: Sistem (klik ke Dark)',
      ),
      ThemeMode.dark => (
        QuietEditorialIcons.themeDark,
        isEnglish
            ? 'Theme: Dark (click for Light)'
            : 'Tema: Dark (klik ke Light)',
      ),
      ThemeMode.light => (
        QuietEditorialIcons.themeLight,
        isEnglish
            ? 'Theme: Light (click for System)'
            : 'Tema: Light (klik ke Sistem)',
      ),
    };

    return IconButton(
      key: const ValueKey('quiet-theme-menu'),
      tooltip: tooltip,
      onPressed: onCycle,
      icon: Icon(icon, size: 16, color: mutedColor),
    );
  }
}

class _EditorialSectionBlock extends StatelessWidget {
  const _EditorialSectionBlock({
    super.key,
    required this.label,
    required this.twoColumn,
    required this.child,
    this.labelKey,
  });

  final String label;
  final bool twoColumn;
  final Widget child;
  final Key? labelKey;

  @override
  Widget build(BuildContext context) {
    final tokens = QuietEditorialTokens.of(context);
    final labelStyle = Theme.of(context).textTheme.bodyMedium?.copyWith(
      color: tokens.textMuted,
      fontWeight: FontWeight.w400,
    );

    if (!twoColumn) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Text(label, key: labelKey, style: labelStyle),
          ),
          child,
        ],
      );
    }

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 108,
          child: Padding(
            padding: const EdgeInsets.only(top: 6),
            child: Text(
              label,
              key: labelKey,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: labelStyle,
            ),
          ),
        ),
        Expanded(child: child),
      ],
    );
  }
}

class _ProjectsColumn extends StatefulWidget {
  const _ProjectsColumn({
    required this.controller,
    required this.searchController,
    required this.activeProjectSlug,
    required this.isEnglish,
    required this.isTwoColumn,
    required this.orderedProjects,
    required this.yearLabelFor,
    required this.shortSubtitleFor,
    required this.onOpenProject,
  });

  final PortfolioController controller;
  final TextEditingController searchController;
  final ValueNotifier<String?> activeProjectSlug;
  final bool isEnglish;
  final bool isTwoColumn;
  final List<PortfolioEntry> orderedProjects;
  final String Function(PortfolioEntry) yearLabelFor;
  final String Function(PortfolioEntry) shortSubtitleFor;
  final ValueChanged<String> onOpenProject;

  @override
  State<_ProjectsColumn> createState() => _ProjectsColumnState();
}

class _ProjectsColumnState extends State<_ProjectsColumn> {
  bool _filterHovered = false;
  bool _filterFocused = false;
  bool _hasSearchQuery = false;

  @override
  void initState() {
    super.initState();
    widget.searchController.addListener(_handleSearchChanged);
    _hasSearchQuery = widget.searchController.text.isNotEmpty;
  }

  @override
  void didUpdateWidget(covariant _ProjectsColumn oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.searchController == widget.searchController) return;
    oldWidget.searchController.removeListener(_handleSearchChanged);
    widget.searchController.addListener(_handleSearchChanged);
    _hasSearchQuery = widget.searchController.text.isNotEmpty;
  }

  @override
  void dispose() {
    widget.searchController.removeListener(_handleSearchChanged);
    super.dispose();
  }

  void _handleSearchChanged() {
    final hasQuery = widget.searchController.text.isNotEmpty;
    if (_hasSearchQuery == hasQuery) return;
    setState(() => _hasSearchQuery = hasQuery);
  }

  void _clearSearch() {
    widget.searchController.clear();
    widget.controller.setQuery('');
  }

  String _filterLabel(ProjectFilter filter) {
    if (filter.id == 'all') {
      return widget.isEnglish ? 'All projects' : 'Semua proyek';
    }
    return filter.label;
  }

  Widget _searchField() {
    final theme = Theme.of(context);
    final tokens = QuietEditorialTokens.of(context);
    return Row(
      children: [
        Icon(QuietEditorialIcons.search, size: 15, color: tokens.textMuted),
        const SizedBox(width: 6),
        Expanded(
          child: TextField(
            key: const ValueKey('editorial-project-search'),
            controller: widget.searchController,
            onChanged: widget.controller.setQuery,
            textInputAction: TextInputAction.search,
            style: theme.textTheme.bodySmall?.copyWith(
              color: tokens.textPrimary,
              fontSize: 13,
            ),
            decoration: InputDecoration(
              hintText: widget.isEnglish ? 'Search projects' : 'Cari proyek',
              hintStyle: theme.textTheme.bodySmall?.copyWith(
                color: tokens.textMuted,
                fontSize: 13,
              ),
              isCollapsed: true,
              contentPadding: const EdgeInsets.symmetric(vertical: 10),
              border: InputBorder.none,
              enabledBorder: InputBorder.none,
              focusedBorder: InputBorder.none,
            ),
          ),
        ),
        if (_hasSearchQuery)
          IconButton(
            tooltip: widget.isEnglish ? 'Clear search' : 'Hapus pencarian',
            onPressed: _clearSearch,
            icon: const Icon(QuietEditorialIcons.clear, size: 14),
          ),
      ],
    );
  }

  Widget _filterField() {
    final theme = Theme.of(context);
    final tokens = QuietEditorialTokens.of(context);
    final selected = projectFilters.firstWhere(
      (filter) => filter.id == widget.controller.selectedFilterId,
      orElse: () => projectFilters.first,
    );
    final reduceMotion = MediaQuery.disableAnimationsOf(context);

    return KeyedSubtree(
      key: ValueKey(
        'editorial-project-filter-${widget.controller.selectedFilterId}',
      ),
      child: MenuAnchor(
        alignmentOffset: const Offset(0, 6),
        style: MenuStyle(
          backgroundColor: WidgetStatePropertyAll(tokens.surface),
          surfaceTintColor: const WidgetStatePropertyAll(Colors.transparent),
          shadowColor: WidgetStatePropertyAll(
            tokens.textPrimary.withValues(alpha: .12),
          ),
          elevation: const WidgetStatePropertyAll(6),
          padding: const WidgetStatePropertyAll(
            EdgeInsets.symmetric(horizontal: 4, vertical: 6),
          ),
          minimumSize: const WidgetStatePropertyAll(Size(176, 0)),
          shape: WidgetStatePropertyAll(
            RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8),
              side: BorderSide(color: tokens.borderSubtle),
            ),
          ),
        ),
        menuChildren: [
          for (final filter in projectFilters)
            MenuItemButton(
              key: ValueKey('editorial-project-filter-option-${filter.id}'),
              onPressed: () => widget.controller.setFilter(filter.id),
              style: ButtonStyle(
                minimumSize: const WidgetStatePropertyAll(Size.fromHeight(38)),
                padding: const WidgetStatePropertyAll(
                  EdgeInsets.symmetric(horizontal: 12),
                ),
                textStyle: WidgetStatePropertyAll(
                  QuietEditorialTheme.withWeight(
                    theme.textTheme.bodySmall,
                    filter.id == selected.id
                        ? FontWeight.w500
                        : FontWeight.w400,
                  ),
                ),
                foregroundColor: WidgetStateProperty.resolveWith<Color?>((
                  states,
                ) {
                  if (filter.id == selected.id ||
                      states.contains(WidgetState.hovered) ||
                      states.contains(WidgetState.focused) ||
                      states.contains(WidgetState.pressed)) {
                    return tokens.textPrimary;
                  }
                  return tokens.textSecondary;
                }),
                backgroundColor: const WidgetStatePropertyAll(
                  Colors.transparent,
                ),
                overlayColor: const WidgetStatePropertyAll(Colors.transparent),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      _filterLabel(filter),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  if (filter.id == selected.id) ...[
                    const SizedBox(width: 8),
                    Icon(
                      QuietEditorialIcons.selected,
                      size: 13,
                      color: tokens.textPrimary,
                    ),
                  ],
                ],
              ),
            ),
        ],
        builder: (context, menuController, child) {
          final highlighted =
              _filterHovered || _filterFocused || menuController.isOpen;
          return MouseRegion(
            cursor: SystemMouseCursors.click,
            onEnter: (_) => setState(() => _filterHovered = true),
            onExit: (_) => setState(() => _filterHovered = false),
            child: Focus(
              onFocusChange: (focused) =>
                  setState(() => _filterFocused = focused),
              child: TextButton(
                key: const ValueKey('editorial-project-filter'),
                onPressed: () => menuController.isOpen
                    ? menuController.close()
                    : menuController.open(),
                style: TextButton.styleFrom(
                  alignment: Alignment.centerRight,
                  minimumSize: const Size(44, 44),
                  padding: EdgeInsets.zero,
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Flexible(
                      child: AnimatedDefaultTextStyle(
                        duration: reduceMotion
                            ? Duration.zero
                            : const Duration(milliseconds: 140),
                        curve: Curves.easeOutCubic,
                        style: theme.textTheme.bodySmall!.copyWith(
                          fontSize: 13,
                          color: highlighted
                              ? tokens.textPrimary
                              : tokens.textMuted,
                        ),
                        child: Text(
                          _filterLabel(selected),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ),
                    const SizedBox(width: 4),
                    AnimatedRotation(
                      turns: menuController.isOpen ? .5 : 0,
                      duration: reduceMotion
                          ? Duration.zero
                          : const Duration(milliseconds: 140),
                      child: Icon(
                        QuietEditorialIcons.filter,
                        size: 13,
                        color: highlighted
                            ? tokens.textPrimary
                            : tokens.textMuted,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final tokens = QuietEditorialTokens.of(context);
    final theme = Theme.of(context);
    final projects = widget.orderedProjects;

    return ValueListenableBuilder<String?>(
      valueListenable: widget.activeProjectSlug,
      builder: (context, activeSlug, _) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          LayoutBuilder(
            builder: (context, constraints) {
              final scaledLarge = MediaQuery.textScalerOf(context).scale(14) > 20;
              if (constraints.maxWidth < 330 || scaledLarge) {
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [_searchField(), _filterField()],
                );
              }
              return Row(
                children: [
                  Expanded(child: _searchField()),
                  const SizedBox(width: 12),
                  Flexible(child: _filterField()),
                ],
              );
            },
          ),
          Divider(height: 1, color: tokens.borderSubtle),
          const SizedBox(height: 6),
          if (projects.isEmpty) ...[
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 14),
              child: Text(
                widget.isEnglish
                    ? 'No projects match the current search or filter.'
                    : 'Tidak ada proyek yang cocok dengan pencarian atau filter.',
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: tokens.textSecondary,
                ),
              ),
            ),
            Align(
              alignment: Alignment.centerLeft,
              child: TextButton(
                key: const ValueKey('editorial-filter-reset'),
                onPressed: () {
                  widget.searchController.clear();
                  widget.controller.setQuery('');
                  widget.controller.setFilter('all');
                },
                style: QuietEditorialTheme.textLinkStyle(context),
                child: Text(
                  widget.isEnglish
                      ? 'Clear search and filters'
                      : 'Hapus pencarian dan filter',
                ),
              ),
            ),
          ] else
            for (final entry in projects)
              _BenjiIndexRow(
                rowKey: ValueKey('quiet-project-row-${entry.slug}'),
                trailingKey: ValueKey('quiet-project-year-${entry.slug}'),
                title: entry.titleFor(widget.controller.language),
                description: widget.shortSubtitleFor(entry),
                trailing: widget.yearLabelFor(entry),
                badgeText: entry.slug == 'varian-canvas'
                    ? (widget.isEnglish ? 'New' : 'Baru')
                    : null,
                badgeKey: entry.slug == 'varian-canvas'
                    ? ValueKey('quiet-project-new-${entry.slug}')
                    : null,
                isTwoColumn: widget.isTwoColumn,
                active: activeSlug == entry.slug,
                dimmed: activeSlug != null && activeSlug != entry.slug,
                onHoverChanged: (hover) {
                  if (hover) {
                    widget.activeProjectSlug.value = entry.slug;
                  } else if (widget.activeProjectSlug.value == entry.slug) {
                    widget.activeProjectSlug.value = null;
                  }
                },
                onFocusChanged: (focused) {
                  if (focused) {
                    widget.activeProjectSlug.value = entry.slug;
                  }
                },
                onTap: () => widget.onOpenProject(entry.slug),
              ),
        ],
      ),
    );
  }
}

class _BenjiIndexRow extends StatefulWidget {
  const _BenjiIndexRow({
    required this.rowKey,
    required this.title,
    required this.isTwoColumn,
    required this.onTap,
    this.trailingKey,
    this.description,
    this.trailing,
    this.badgeText,
    this.badgeKey,
    this.indented = false,
    this.singleLineDescription = true,
    this.active = false,
    this.dimmed = false,
    this.onHoverChanged,
    this.onFocusChanged,
  });

  final Key rowKey;
  final Key? trailingKey;
  final String title;
  final String? description;
  final String? trailing;
  final String? badgeText;
  final Key? badgeKey;
  final bool indented;
  final bool singleLineDescription;
  final bool isTwoColumn;
  final bool active;
  final bool dimmed;
  final ValueChanged<bool>? onHoverChanged;
  final ValueChanged<bool>? onFocusChanged;
  final VoidCallback onTap;

  @override
  State<_BenjiIndexRow> createState() => _BenjiIndexRowState();
}

class _BenjiIndexRowState extends State<_BenjiIndexRow> {
  bool _hovered = false;
  bool _focused = false;

  @override
  Widget build(BuildContext context) {
    final tokens = QuietEditorialTokens.of(context);
    final theme = Theme.of(context);
    final emphasized = widget.active || _hovered || _focused;
    final opacity = widget.dimmed && !emphasized ? .45 : 1.0;
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    final desc = widget.description?.trim();
    final hasDesc = desc != null && desc.isNotEmpty;

    final titleColor = emphasized ? tokens.textPrimary : tokens.textPrimary;
    final mutedColor = emphasized ? tokens.textSecondary : tokens.textMuted;

    Widget buildMainText(double maxWidth) {
      final titleStyle = QuietEditorialTheme.withWeight(
        theme.textTheme.bodyMedium,
        FontWeight.w500,
      )!.copyWith(color: titleColor);
      final inlineDescStyle = theme.textTheme.bodyMedium!.copyWith(
        color: mutedColor,
        fontWeight: FontWeight.w400,
      );

      bool fitsInline() {
        if (!widget.isTwoColumn || !hasDesc || !widget.singleLineDescription) {
          return false;
        }
        final prefix = widget.indented ? '└  ' : '';
        final badgeSuffix = widget.badgeText != null
            ? '  ${widget.badgeText}'
            : '';
        final painter = TextPainter(
          text: TextSpan(
            children: [
              TextSpan(text: '$prefix${widget.title}', style: titleStyle),
              TextSpan(text: ', $desc$badgeSuffix', style: inlineDescStyle),
            ],
          ),
          maxLines: 1,
          textDirection: Directionality.of(context),
          textScaler: MediaQuery.textScalerOf(context),
        )..layout(maxWidth: maxWidth);
        return !painter.didExceedMaxLines;
      }

      if (fitsInline()) {
        return Row(
          children: [
            if (widget.indented)
              Text(
                '└  ',
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: tokens.textMuted,
                ),
              ),
            Text(widget.title, style: titleStyle),
            Expanded(
              child: Text(
                ', $desc',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: inlineDescStyle,
              ),
            ),
            if (widget.badgeText != null) ...[
              const SizedBox(width: 6),
              Text(
                widget.badgeText!,
                key: widget.badgeKey,
                style: theme.textTheme.labelSmall?.copyWith(
                  color: tokens.textMuted,
                  fontSize: 11,
                ),
              ),
            ],
          ],
        );
      }

      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              if (widget.indented)
                Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: Text(
                    '└',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: tokens.textMuted,
                    ),
                  ),
                ),
              Expanded(
                child: Text(
                  widget.title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: titleStyle,
                ),
              ),
              if (widget.badgeText != null) ...[
                const SizedBox(width: 6),
                Text(
                  widget.badgeText!,
                  key: widget.badgeKey,
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: tokens.textMuted,
                    fontSize: 11,
                  ),
                ),
              ],
            ],
          ),
          if (hasDesc) ...[
            const SizedBox(height: 2),
            Padding(
              padding: EdgeInsets.only(left: widget.indented ? 18 : 0),
              child: Text(
                desc,
                maxLines: widget.singleLineDescription ? 2 : 3,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.bodySmall?.copyWith(
                  fontSize: widget.isTwoColumn ? 13 : 14,
                  height: 20 / 14,
                  color: mutedColor,
                ),
              ),
            ),
          ],
        ],
      );
    }

    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) {
        setState(() => _hovered = true);
        widget.onHoverChanged?.call(true);
      },
      onExit: (_) {
        setState(() => _hovered = false);
        widget.onHoverChanged?.call(false);
      },
      child: Semantics(
        button: true,
        label:
            '${widget.title}${hasDesc ? ', $desc' : ''}${widget.trailing != null ? '. ${widget.trailing}' : ''}',
        child: AnimatedOpacity(
          duration: reduceMotion
              ? Duration.zero
              : const Duration(milliseconds: 160),
          curve: Curves.easeOutCubic,
          opacity: opacity,
          child: Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(3),
              border: Border.all(
                color: _focused ? tokens.focus : Colors.transparent,
                width: 1.5,
              ),
            ),
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                key: widget.rowKey,
                onTap: widget.onTap,
                onFocusChange: (focused) {
                  setState(() => _focused = focused);
                  widget.onFocusChanged?.call(focused);
                },
                focusColor: Colors.transparent,
                hoverColor: Colors.transparent,
                splashColor: Colors.transparent,
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    vertical: 5,
                    horizontal: 2,
                  ),
                  child: LayoutBuilder(
                    builder: (context, constraints) {
                      final hasTrailing =
                          widget.trailing != null &&
                          widget.trailing!.isNotEmpty;
                      final trailingStyle = theme.textTheme.bodyMedium!
                          .copyWith(
                            color: mutedColor,
                            fontFeatures: const [FontFeature.tabularFigures()],
                          );
                      double trailingWidth = 0;
                      if (hasTrailing) {
                        final tp = TextPainter(
                          text: TextSpan(
                            text: widget.trailing!,
                            style: trailingStyle,
                          ),
                          maxLines: 1,
                          textDirection: Directionality.of(context),
                          textScaler: MediaQuery.textScalerOf(context),
                        )..layout();
                        trailingWidth = tp.width + 12;
                      }
                      final scaledLarge =
                          MediaQuery.textScalerOf(context).scale(14) > 20;
                      final stackTrailing =
                          hasTrailing &&
                          (constraints.maxWidth < 260 ||
                              (scaledLarge && constraints.maxWidth < 360));
                      final contentMaxWidth = stackTrailing
                          ? constraints.maxWidth
                          : (constraints.maxWidth - trailingWidth)
                              .clamp(40.0, constraints.maxWidth)
                              .toDouble();
                      if (stackTrailing) {
                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            buildMainText(contentMaxWidth),
                            const SizedBox(height: 2),
                            Text(
                              widget.trailing!,
                              key: widget.trailingKey,
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: mutedColor,
                                fontFeatures: const [
                                  FontFeature.tabularFigures(),
                                ],
                              ),
                            ),
                          ],
                        );
                      }
                      return Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(child: buildMainText(contentMaxWidth)),
                          if (hasTrailing) ...[
                            const SizedBox(width: 12),
                            Text(
                              widget.trailing!,
                              key: widget.trailingKey,
                              textAlign: TextAlign.right,
                              style: trailingStyle,
                            ),
                          ],
                        ],
                      );
                    },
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
