import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../controllers/portfolio_controller.dart';
import '../data/portfolio_content.dart';
import '../models/portfolio_models.dart';
import '../theme/moru_tokens.dart';
import '../utils/link_preview.dart';
import '../widgets/contact_form_dialog.dart';
import '../widgets/document_shell.dart';
import '../widgets/entry_link.dart';
import '../widgets/link_preview_dialog.dart';
import '../widgets/neumorphic_controls.dart';
import '../widgets/neumorphic_surface.dart';
import '../widgets/portfolio_section_view.dart';
import '../widgets/profile_quote_bubble.dart';
import '../widgets/section_heading.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key, required this.controller});
  final PortfolioController controller;
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _searchController = TextEditingController();
  final _heroPortraitKey = GlobalKey();
  final _scrollController = ScrollController();
  bool _isControlPanelCollapsed = true;
  String _activeProfileTab = 'skills';

  PortfolioController get _controller => widget.controller;
  PortfolioLanguage get _language => _controller.language;
  PortfolioEntry get _profileEntry =>
      _controller.entryBySlug['profile'] ?? portfolioEntryBySlug['profile']!;

  @override
  void dispose() {
    _controller.removeListener(_handleControllerChanged);
    _searchController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  @override
  void initState() {
    super.initState();
    _controller.addListener(_handleControllerChanged);
  }

  void _handleControllerChanged() {
    if (mounted) setState(() {});
  }

  Future<void> _copyEmail() async {
    final email = _email;
    await Clipboard.setData(ClipboardData(text: email));
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          _language == PortfolioLanguage.en
              ? 'Email copied to clipboard.'
              : 'Email disalin ke clipboard.',
        ),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(MoruRadius.control),
        ),
      ),
    );
  }

  String get _email =>
      (_contactAction('Email')?.value ?? 'm.varianwarrick04@gmail.com')
          .replaceFirst(RegExp(r'^mailto:'), '')
          .trim();

  Future<void> _openCv() async {
    await _showExternalPreview(
      _contactAction('CV')?.uri ??
          Uri.base.resolve('cv_muhammad_varian_warrick.pdf'),
      title: _language == PortfolioLanguage.en ? 'Curriculum Vitae' : 'CV',
    );
  }

  Future<void> _openLinkedIn() async {
    await _showExternalPreview(
      _contactAction('LinkedIn')?.uri ??
          Uri.parse(
            'https://www.linkedin.com/in/muhammad-varian-warrick-4887431b7/',
          ),
      title: 'LinkedIn',
    );
  }

  Future<void> _showExternalPreview(Uri uri, {required String title}) async {
    await showLinkPreview(
      context,
      info: LinkPreviewInfo.fromUri(uri),
      title: title,
      language: _language,
    );
  }

  Future<void> _contactMe() async {
    await ContactFormDialog.show(context);
  }

  ContactAction? _contactAction(String label) {
    for (final action in _controller.contactActions) {
      if (action.label == label) return action;
    }
    return null;
  }

  String get _summary => _profileEntry.summaryFor(_language);
  String get _headline =>
      _profileEntry.subtitleFor(_language) ??
      (_language == PortfolioLanguage.en
          ? profileHeadlineEn
          : profileHeadlineId);

  List<PortfolioEntry> _entriesForSection(PortfolioSection section) {
    final kinds = switch (section.id) {
      'education' => [PortfolioEntryKind.education],
      'internship' => [PortfolioEntryKind.internship],
      'volunteering' => [PortfolioEntryKind.volunteering],
      'skills' => [PortfolioEntryKind.skill, PortfolioEntryKind.certification],
      'extra' => [PortfolioEntryKind.tools, PortfolioEntryKind.language],
      _ => <PortfolioEntryKind>[],
    };

    final predefinedSlugs = section.entrySlugs.toSet();
    final predefinedEntries = section.entrySlugs
        .map((slug) => _controller.entryBySlug[slug])
        .whereType<PortfolioEntry>()
        .toList();
    final newEntries = _controller.entries.where((entry) {
      return kinds.contains(entry.kind) &&
          !predefinedSlugs.contains(entry.slug);
    }).toList();

    return [...predefinedEntries, ...newEntries];
  }

  Widget _sectionView(PortfolioSection section) {
    final entries = section.id == 'projects'
        ? _controller.visibleProjects
        : _entriesForSection(section);
    return KeyedSubtree(
      key: ValueKey('portfolio-section-${section.id}'),
      child: PortfolioSectionView.withEntries(
        section: section,
        language: _language,
        entriesOverride: entries,
      ),
    );
  }

  void _switchTab(String id) {
    if (_scrollController.hasClients && _scrollController.offset != 0) {
      _scrollController.jumpTo(0);
    }
    if (_activeProfileTab == id) return;
    setState(() => _activeProfileTab = id);
  }

  String _tabForSection(String id) => switch (id) {
    'projects' => 'projects',
    'internship' || 'volunteering' => 'experience',
    'skills' || 'extra' => 'skills',
    _ => 'about',
  };

  @override
  Widget build(BuildContext context) {
    final projectCount = _controller.entries
        .where((entry) => entry.kind == PortfolioEntryKind.project)
        .length;
    final sections = _controller.sections;
    final projectSection = sections.where(
      (section) => section.id == 'projects',
    );
    final projectsContent = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _FeaturedProjects(
          entries: _controller.visibleFeaturedProjects,
          language: _language,
        ),
        if (projectSection.isEmpty)
          PortfolioSectionView.withEntries(
            section: PortfolioSection(
              id: 'projects',
              title: 'PROJECT EXPERIENCE',
              titleEn: 'PROJECT EXPERIENCE',
              entrySlugs: const [],
            ),
            language: _language,
            entriesOverride: _controller.visibleProjects,
          )
        else
          for (final section in projectSection) _sectionView(section),
      ],
    );
    final aboutSections = sections.where(
      (section) => section.id == 'education',
    );
    final aboutContent = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _LewiusIntroSection(language: _language, onContact: _contactMe),
        _LewiusProcessSection(language: _language),
        for (final section in aboutSections) _sectionView(section),
      ],
    );
    final careerSections = sections.where(
      (section) => const {'internship', 'volunteering'}.contains(section.id),
    );
    final careerContent = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [for (final section in careerSections) _sectionView(section)],
    );
    final skillsContent = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _CurrentlyExploring(items: _controller.pageSettings.currentlyExploring),
        for (final section in sections.where(
          (section) => const {'skills', 'extra'}.contains(section.id),
        ))
          _sectionView(section),
        _LewiusCtaSection(
          language: _language,
          onContact: _contactMe,
          onCopyEmail: _copyEmail,
        ),
      ],
    );
    final activeContent = switch (_activeProfileTab) {
      'skills' => skillsContent,
      'projects' => projectsContent,
      'about' => aboutContent,
      'experience' => careerContent,
      _ => skillsContent,
    };

    return DocumentShell(
      scrollController: _scrollController,
      sideNavigation: _isControlPanelCollapsed
          ? null
          : _ControlPanel(
              controller: _controller,
              searchController: _searchController,
              onSkills: () => _switchTab('skills'),
              onFeatured: () => _switchTab('projects'),
              onSectionSelected: (id) => _switchTab(_tabForSection(id)),
              onCopyEmail: _copyEmail,
              onOpenCv: _openCv,
              onOpenLinkedIn: _openLinkedIn,
              onContactMe: _contactMe,
              onCollapse: () {
                setState(() => _isControlPanelCollapsed = true);
              },
            ),
      onDismissNavigation: () {
        if (_isControlPanelCollapsed) return;
        setState(() => _isControlPanelCollapsed = true);
      },
      floatingSideNavigation: _isControlPanelCollapsed
          ? _CollapsedPanelButton(
              onPressed: () {
                setState(() => _isControlPanelCollapsed = false);
              },
            )
          : null,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _ProfileTopBar(
            language: _language,
            onLanguageChanged: _controller.setLanguage,
            onOpenControls: () {
              setState(() => _isControlPanelCollapsed = false);
            },
          ),
          const SizedBox(height: MoruSpacing.lg),
          _HeroSection(
            portraitKey: _heroPortraitKey,
            email: _email,
            title: _profileEntry.titleFor(_language),
            headline: _headline,
            summary: _summary,
            language: _language,
            projectCount: projectCount,
            sectionCount: sections.length,
            onViewProfile: () => Navigator.of(context).pushNamed(
              '/detail/profile${_language == PortfolioLanguage.en ? '?lang=en' : ''}',
            ),
            onViewProjects: () => _switchTab('projects'),
            onContact: _contactMe,
            onOpenCv: _openCv,
            onCopyEmail: _copyEmail,
            onOpenLinkedIn: _openLinkedIn,
          ),
          const SizedBox(height: MoruSpacing.xl),
          _ProfileTabs(
            selectedId: _activeProfileTab,
            language: _language,
            tabs: [
              _ProfileTabItem(
                id: 'skills',
                label: _language == PortfolioLanguage.en
                    ? 'Skills'
                    : 'Keahlian',
                icon: Icons.auto_awesome_outlined,
                onPressed: () => _switchTab('skills'),
              ),
              _ProfileTabItem(
                id: 'projects',
                label: _language == PortfolioLanguage.en ? 'Work' : 'Proyek',
                icon: Icons.grid_view_rounded,
                onPressed: () => _switchTab('projects'),
              ),
              _ProfileTabItem(
                id: 'about',
                label: _language == PortfolioLanguage.en ? 'About' : 'Tentang',
                icon: Icons.notes_rounded,
                onPressed: () => _switchTab('about'),
              ),
              _ProfileTabItem(
                id: 'experience',
                label: _language == PortfolioLanguage.en ? 'Career' : 'Karier',
                icon: Icons.work_outline_rounded,
                onPressed: () => _switchTab('experience'),
              ),
            ],
          ),
          const SizedBox(height: MoruSpacing.xl),
          AnimatedSwitcher(
            duration: MoruMotion.base,
            switchInCurve: MoruMotion.enter,
            switchOutCurve: MoruMotion.exit,
            child: KeyedSubtree(
              key: ValueKey(_activeProfileTab),
              child: activeContent,
            ),
          ),
        ],
      ),
    );
  }
}

class _ProfileTopBar extends StatelessWidget {
  const _ProfileTopBar({
    required this.language,
    required this.onLanguageChanged,
    required this.onOpenControls,
  });

  final PortfolioLanguage language;
  final ValueChanged<PortfolioLanguage> onLanguageChanged;
  final VoidCallback onOpenControls;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      children: [
        Container(
          width: MoruControlSize.compact,
          height: MoruControlSize.compact,
          decoration: NeumorphicTokens.decoration(
            context,
            radius: MoruRadius.control,
            depth: 3,
          ),
          alignment: Alignment.center,
          child: Text(
            'MW',
            style: theme.textTheme.labelLarge?.copyWith(
              color: theme.colorScheme.primary,
            ),
          ),
        ),
        const SizedBox(width: MoruSpacing.md),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Warrick', style: theme.textTheme.titleSmall),
              Text(
                language == PortfolioLanguage.en
                    ? 'PERSONAL PROFILE'
                    : 'PROFIL PERSONAL',
                style: theme.textTheme.labelSmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                  letterSpacing: 1.2,
                ),
              ),
            ],
          ),
        ),
        SegmentedButton<PortfolioLanguage>(
          segments: const [
            ButtonSegment(value: PortfolioLanguage.id, label: Text('ID')),
            ButtonSegment(value: PortfolioLanguage.en, label: Text('EN')),
          ],
          selected: {language},
          showSelectedIcon: false,
          onSelectionChanged: (selection) => onLanguageChanged(selection.first),
          style: ButtonStyle(
            visualDensity: VisualDensity.compact,
            padding: const WidgetStatePropertyAll(
              EdgeInsets.symmetric(horizontal: MoruSpacing.md),
            ),
          ),
        ),
        const SizedBox(width: MoruSpacing.sm),
        NeumorphicIconButton(
          icon: Icons.tune_rounded,
          tooltip: language == PortfolioLanguage.en
              ? 'Open profile settings'
              : 'Buka pengaturan profil',
          onPressed: onOpenControls,
          size: MoruControlSize.touch,
        ),
      ],
    );
  }
}

class _ProfileTabItem {
  const _ProfileTabItem({
    required this.id,
    required this.label,
    required this.icon,
    required this.onPressed,
  });

  final String id;
  final String label;
  final IconData icon;
  final VoidCallback onPressed;
}

class _ProfileTabs extends StatelessWidget {
  const _ProfileTabs({
    required this.selectedId,
    required this.language,
    required this.tabs,
  });

  final String selectedId;
  final PortfolioLanguage language;
  final List<_ProfileTabItem> tabs;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: language == PortfolioLanguage.en
          ? 'Portfolio tabs'
          : 'Tab portofolio',
      child: NeumorphicSurface(
        padding: const EdgeInsets.all(MoruSpacing.xs),
        radius: MoruRadius.panel,
        depth: 3,
        child: Row(
          children: [
            for (final tab in tabs)
              Expanded(
                child: _ProfileTabButton(
                  tab: tab,
                  selected: selectedId == tab.id,
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _ProfileTabButton extends StatelessWidget {
  const _ProfileTabButton({required this.tab, required this.selected});

  final _ProfileTabItem tab;
  final bool selected;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Semantics(
      button: true,
      selected: selected,
      label: tab.label,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: tab.onPressed,
          borderRadius: BorderRadius.circular(MoruRadius.control),
          child: AnimatedContainer(
            duration: MoruMotion.fast,
            padding: const EdgeInsets.symmetric(
              vertical: MoruSpacing.md,
              horizontal: MoruSpacing.xs,
            ),
            decoration: NeumorphicTokens.decoration(
              context,
              radius: MoruRadius.control,
              depth: 2,
              inset: selected,
              showBorder: !selected,
              color: selected ? theme.colorScheme.primaryContainer : null,
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  tab.icon,
                  size: 17,
                  color: selected
                      ? theme.colorScheme.primary
                      : theme.colorScheme.onSurfaceVariant,
                ),
                const SizedBox(width: MoruSpacing.sm),
                Flexible(
                  child: Text(
                    tab.label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.labelMedium?.copyWith(
                      color: selected
                          ? theme.colorScheme.onPrimaryContainer
                          : theme.colorScheme.onSurfaceVariant,
                      fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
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

class _HeroSection extends StatelessWidget {
  const _HeroSection({
    required this.portraitKey,
    required this.email,
    required this.title,
    required this.headline,
    required this.summary,
    required this.language,
    required this.projectCount,
    required this.sectionCount,
    required this.onViewProfile,
    required this.onViewProjects,
    required this.onContact,
    required this.onOpenCv,
    required this.onCopyEmail,
    required this.onOpenLinkedIn,
  });

  final GlobalKey portraitKey;
  final String email;
  final String title;
  final String headline;
  final String summary;
  final PortfolioLanguage language;
  final int projectCount;
  final int sectionCount;
  final VoidCallback onViewProfile;
  final VoidCallback onViewProjects;
  final VoidCallback onContact;
  final VoidCallback onOpenCv;
  final VoidCallback onCopyEmail;
  final VoidCallback onOpenLinkedIn;

  @override
  Widget build(BuildContext context) {
    return NeumorphicSurface(
      padding: EdgeInsets.zero,
      radius: MoruRadius.feature,
      depth: 6,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _ProfileCover(language: language, portraitKey: portraitKey),
          const SizedBox(height: MoruSpacing.xl),
          Padding(
            padding: const EdgeInsets.fromLTRB(
              MoruSpacing.xl,
              0,
              MoruSpacing.xl,
              MoruSpacing.xl,
            ),
            child: _ProfileDetails(
              title: title,
              email: email,
              headline: headline,
              summary: summary,
              language: language,
              projectCount: projectCount,
              sectionCount: sectionCount,
              onViewProfile: onViewProfile,
              onViewProjects: onViewProjects,
              onContact: onContact,
              onOpenCv: onOpenCv,
              onCopyEmail: onCopyEmail,
              onOpenLinkedIn: onOpenLinkedIn,
            ),
          ),
        ],
      ),
    );
  }
}

class _ProfileCover extends StatelessWidget {
  const _ProfileCover({required this.language, required this.portraitKey});

  final PortfolioLanguage language;
  final GlobalKey portraitKey;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return SizedBox(
      height: 168,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned.fill(
            bottom: 44,
            child: ClipRRect(
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(MoruRadius.feature),
              ),
              child: SizedBox(
                height: 124,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    ColoredBox(color: theme.colorScheme.primaryContainer),
                    Positioned(
                      right: 26,
                      top: -74,
                      child: Container(
                        width: 220,
                        height: 220,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: theme.colorScheme.primary.withValues(
                              alpha: 0.13,
                            ),
                            width: 30,
                          ),
                        ),
                      ),
                    ),
                    Positioned(
                      right: 82,
                      bottom: -108,
                      child: Container(
                        width: 210,
                        height: 210,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: theme.colorScheme.primary.withValues(
                              alpha: 0.09,
                            ),
                            width: 22,
                          ),
                        ),
                      ),
                    ),
                    Positioned(
                      top: 20,
                      left: 24,
                      child: Text(
                        language == PortfolioLanguage.en
                            ? 'PERSONAL PROFILE  /  2026'
                            : 'PROFIL PERSONAL  /  2026',
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: theme.colorScheme.onPrimaryContainer,
                          letterSpacing: 1.5,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          Positioned(
            left: 24,
            bottom: 0,
            child: _HeroPortrait(key: portraitKey, size: 112),
          ),
          Positioned(
            left: 150,
            right: 20,
            top: 48,
            child: Align(
              alignment: Alignment.topLeft,
              child: ProfileQuoteBubble(language: language),
            ),
          ),
        ],
      ),
    );
  }
}

class _ProfileDetails extends StatelessWidget {
  const _ProfileDetails({
    required this.title,
    required this.email,
    required this.headline,
    required this.summary,
    required this.language,
    required this.projectCount,
    required this.sectionCount,
    required this.onViewProfile,
    required this.onViewProjects,
    required this.onContact,
    required this.onOpenCv,
    required this.onCopyEmail,
    required this.onOpenLinkedIn,
  });

  final String title;
  final String email;
  final String headline;
  final String summary;
  final PortfolioLanguage language;
  final int projectCount;
  final int sectionCount;
  final VoidCallback onViewProfile;
  final VoidCallback onViewProjects;
  final VoidCallback onContact;
  final VoidCallback onOpenCv;
  final VoidCallback onCopyEmail;
  final VoidCallback onOpenLinkedIn;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        LayoutBuilder(
          builder: (context, constraints) {
            final availability = _AvailabilityMark(language: language);
            final titleWidget = Text(
              title,
              style: theme.textTheme.headlineSmall,
            );
            if (constraints.maxWidth < MoruBreakpoint.medium) {
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  titleWidget,
                  const SizedBox(height: MoruSpacing.sm),
                  availability,
                ],
              );
            }
            return Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(child: titleWidget),
                const SizedBox(width: MoruSpacing.sm),
                availability,
              ],
            );
          },
        ),
        const SizedBox(height: MoruSpacing.sm),
        Text(
          headline,
          style: theme.textTheme.titleSmall?.copyWith(
            color: theme.colorScheme.primary,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: MoruSpacing.md),
        Text(
          summary,
          maxLines: 3,
          overflow: TextOverflow.ellipsis,
          style: theme.textTheme.bodyMedium?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
            height: 1.55,
          ),
        ),
        const SizedBox(height: MoruSpacing.lg),
        Wrap(
          spacing: 9,
          runSpacing: 9,
          children: [
            FilledButton.icon(
              onPressed: onContact,
              icon: const Icon(Icons.mail_outline_rounded, size: 17),
              label: Text(
                language == PortfolioLanguage.en ? 'Contact' : 'Kontak',
              ),
            ),
            OutlinedButton.icon(
              onPressed: onOpenCv,
              icon: const Icon(Icons.file_download_outlined, size: 17),
              label: Text(
                language == PortfolioLanguage.en ? 'Open CV' : 'Buka CV',
              ),
            ),
            OutlinedButton.icon(
              onPressed: onOpenLinkedIn,
              icon: const Icon(Icons.link_rounded, size: 17),
              label: const Text('LinkedIn'),
            ),
            Tooltip(
              message: language == PortfolioLanguage.en
                  ? 'Copy email address'
                  : 'Salin alamat email',
              child: OutlinedButton.icon(
                key: const ValueKey('copy-profile-email'),
                onPressed: onCopyEmail,
                icon: const Icon(Icons.content_copy_rounded, size: 16),
                label: ConstrainedBox(
                  constraints: BoxConstraints(
                    maxWidth: (MediaQuery.sizeOf(context).width * 0.42)
                        .clamp(120.0, 260.0)
                        .toDouble(),
                  ),
                  child: Text(
                    email,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ),
            ),
            TextButton.icon(
              onPressed: onViewProfile,
              icon: const Icon(Icons.arrow_outward_rounded, size: 16),
              label: Text(
                language == PortfolioLanguage.en
                    ? 'Full profile'
                    : 'Profil lengkap',
              ),
            ),
            TextButton.icon(
              onPressed: onViewProjects,
              icon: const Icon(Icons.grid_view_rounded, size: 16),
              label: Text(
                language == PortfolioLanguage.en
                    ? 'Explore work'
                    : 'Lihat karya',
              ),
            ),
          ],
        ),
        const SizedBox(height: MoruSpacing.lg),
        Divider(color: theme.dividerColor, height: 1),
        const SizedBox(height: MoruSpacing.lg),
        _HeroMetrics(
          projectCount: projectCount,
          sectionCount: sectionCount,
          language: language,
        ),
      ],
    );
  }
}

class _AvailabilityMark extends StatelessWidget {
  const _AvailabilityMark({required this.language});

  final PortfolioLanguage language;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final success = MoruTokens.colorsFor(theme.brightness).success;
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: MoruSpacing.md,
        vertical: MoruSpacing.sm,
      ),
      decoration: BoxDecoration(
        color: success.surface,
        border: Border.all(color: success.border),
        borderRadius: BorderRadius.circular(MoruRadius.control),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 7,
            height: 7,
            decoration: BoxDecoration(
              color: success.text,
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: MoruSpacing.sm),
          Text(
            language == PortfolioLanguage.en ? 'OPEN TO WORK' : 'TERBUKA KERJA',
            style: theme.textTheme.labelSmall?.copyWith(
              color: success.text,
              letterSpacing: 0.4,
            ),
          ),
        ],
      ),
    );
  }
}

class _HeroMetrics extends StatelessWidget {
  const _HeroMetrics({
    required this.projectCount,
    required this.sectionCount,
    required this.language,
  });

  final int projectCount;
  final int sectionCount;
  final PortfolioLanguage language;

  @override
  Widget build(BuildContext context) {
    final isEnglish = language == PortfolioLanguage.en;
    final metrics = [
      ('$projectCount', isEnglish ? 'Projects' : 'Proyek'),
      ('$sectionCount', isEnglish ? 'CV sections' : 'Bagian CV'),
      ('ID / EN', isEnglish ? 'Languages' : 'Bahasa'),
    ];
    return Row(
      children: [
        for (var index = 0; index < metrics.length; index++) ...[
          if (index > 0)
            Container(
              width: 1,
              height: 34,
              margin: const EdgeInsets.symmetric(horizontal: MoruSpacing.lg),
              color: Theme.of(context).dividerColor,
            ),
          Expanded(
            child: _HeroMetric(
              value: metrics[index].$1,
              label: metrics[index].$2,
            ),
          ),
        ],
      ],
    );
  }
}

class _HeroMetric extends StatelessWidget {
  const _HeroMetric({required this.value, required this.label});

  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          value,
          style: theme.textTheme.titleMedium?.copyWith(
            color: theme.colorScheme.onSurface,
          ),
        ),
        Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: theme.textTheme.bodySmall?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }
}

class _HeroPortrait extends StatelessWidget {
  const _HeroPortrait({super.key, required this.size});

  static const _assetPath = 'assets/images/profile_portrait.png';
  static const _semanticLabel = 'Foto profil Muhammad Varian Warrick';

  final double size;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Semantics(
      key: const ValueKey('profile-portrait'),
      container: true,
      image: true,
      label: _semanticLabel,
      child: Container(
        width: size,
        height: size,
        padding: const EdgeInsets.all(MoruSpacing.xs),
        decoration: BoxDecoration(
          color: theme.scaffoldBackgroundColor,
          shape: BoxShape.circle,
          border: Border.all(color: theme.colorScheme.outlineVariant),
          boxShadow: NeumorphicTokens.decoration(
            context,
            radius: size,
            depth: 5,
          ).boxShadow,
        ),
        child: ClipOval(
          child: Image.asset(
            _assetPath,
            excludeFromSemantics: true,
            fit: BoxFit.cover,
            alignment: const Alignment(0, -0.2),
            errorBuilder: (context, error, stackTrace) => ColoredBox(
              color: theme.colorScheme.surfaceContainerHighest,
              child: Icon(
                Icons.person_outline_rounded,
                size: 40,
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _LewiusIntroSection extends StatelessWidget {
  const _LewiusIntroSection({required this.language, required this.onContact});

  final PortfolioLanguage language;
  final VoidCallback onContact;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(top: MoruSpacing.xxxxl),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _EditorialEyebrow(
            text: language == PortfolioLanguage.en
                ? 'ABOUT / APPROACH'
                : 'TENTANG / PENDEKATAN',
          ),
          const SizedBox(height: MoruSpacing.lg),
          Text(
            language == PortfolioLanguage.en
                ? 'Turning complex needs into clear, useful digital experiences.'
                : 'Mengubah kebutuhan yang kompleks menjadi pengalaman digital yang jelas dan berguna.',
            style: theme.textTheme.headlineLarge,
          ),
          const SizedBox(height: MoruSpacing.lg),
          Text(
            language == PortfolioLanguage.en
                ? 'I combine information systems thinking, interface design, application development, and data work to shape solutions that people can understand and use.'
                : 'Saya menggabungkan cara berpikir sistem informasi, desain antarmuka, pengembangan aplikasi, dan pekerjaan data untuk membangun solusi yang mudah dipahami dan digunakan.',
            style: theme.textTheme.bodyLarge?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
              height: 1.7,
            ),
          ),
          const SizedBox(height: MoruSpacing.xl),
          OutlinedButton.icon(
            onPressed: onContact,
            icon: const Icon(Icons.arrow_outward_rounded, size: 16),
            label: Text(
              language == PortfolioLanguage.en
                  ? 'Start a conversation'
                  : 'Mulai percakapan',
            ),
          ),
        ],
      ),
    );
  }
}

class _LewiusProcessSection extends StatelessWidget {
  const _LewiusProcessSection({required this.language});

  final PortfolioLanguage language;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final steps = language == PortfolioLanguage.en
        ? const [
            ('01', 'Understand', 'Research, context, and user needs.'),
            ('02', 'Shape', 'Flows, structure, and visual direction.'),
            ('03', 'Build', 'Interfaces, prototypes, and working systems.'),
            ('04', 'Refine', 'Review, iterate, and prepare the handoff.'),
          ]
        : const [
            ('01', 'Pahami', 'Riset, konteks, dan kebutuhan pengguna.'),
            ('02', 'Rancang', 'Alur, struktur, dan arah visual.'),
            ('03', 'Bangun', 'Interface, prototype, dan sistem kerja.'),
            ('04', 'Sempurnakan', 'Review, iterasi, dan persiapan handoff.'),
          ];
    return Padding(
      padding: const EdgeInsets.only(top: MoruSpacing.xxxxl),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _EditorialEyebrow(
            text: language == PortfolioLanguage.en
                ? 'PROCESS / 04 STEPS'
                : 'PROSES / 04 LANGKAH',
          ),
          const SizedBox(height: MoruSpacing.lg),
          Text(
            language == PortfolioLanguage.en
                ? 'From direction to delivery.'
                : 'Dari arah hingga solusi siap digunakan.',
            style: theme.textTheme.headlineMedium,
          ),
          const SizedBox(height: MoruSpacing.xl),
          LayoutBuilder(
            builder: (context, constraints) {
              final columns = constraints.maxWidth >= MoruBreakpoint.expanded
                  ? 4
                  : 2;
              final width =
                  (constraints.maxWidth - (columns - 1) * MoruSpacing.md) /
                  columns;
              return Wrap(
                spacing: MoruSpacing.md,
                runSpacing: MoruSpacing.md,
                children: [
                  for (final step in steps)
                    SizedBox(
                      width: width,
                      child: _ProcessCard(step: step),
                    ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}

class _ProcessCard extends StatelessWidget {
  const _ProcessCard({required this.step});

  final (String, String, String) step;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.all(MoruSpacing.lg),
      decoration: NeumorphicTokens.decoration(
        context,
        radius: MoruRadius.control,
        depth: 4,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            step.$1,
            style: theme.textTheme.labelSmall?.copyWith(
              color: theme.colorScheme.primary,
            ),
          ),
          const SizedBox(height: MoruSpacing.xl),
          Text(step.$2, style: theme.textTheme.titleMedium),
          const SizedBox(height: MoruSpacing.sm),
          Text(
            step.$3,
            style: theme.textTheme.bodySmall?.copyWith(height: 1.5),
          ),
        ],
      ),
    );
  }
}

class _LewiusCtaSection extends StatelessWidget {
  const _LewiusCtaSection({
    required this.language,
    required this.onContact,
    required this.onCopyEmail,
  });

  final PortfolioLanguage language;
  final VoidCallback onContact;
  final VoidCallback onCopyEmail;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(top: MoruSpacing.xxxxl),
      child: Container(
        padding: const EdgeInsets.all(MoruSpacing.xxl),
        decoration: NeumorphicTokens.decoration(
          context,
          radius: MoruRadius.floating,
          depth: 7,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              language == PortfolioLanguage.en
                  ? 'Let’s build something useful.'
                  : 'Mari bangun sesuatu yang berguna.',
              style: theme.textTheme.headlineMedium,
            ),
            const SizedBox(height: MoruSpacing.md),
            Text(
              language == PortfolioLanguage.en
                  ? 'Open to conversations about UI/UX, applications, information systems, and data.'
                  : 'Terbuka untuk percakapan tentang UI/UX, aplikasi, sistem informasi, dan data.',
              style: theme.textTheme.bodyLarge?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
                height: 1.55,
              ),
            ),
            const SizedBox(height: MoruSpacing.xl),
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: [
                FilledButton(
                  onPressed: onContact,
                  child: Text(
                    language == PortfolioLanguage.en
                        ? 'Contact me'
                        : 'Hubungi saya',
                  ),
                ),
                OutlinedButton(
                  onPressed: onCopyEmail,
                  child: Text(
                    language == PortfolioLanguage.en
                        ? 'Copy email'
                        : 'Salin email',
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _EditorialEyebrow extends StatelessWidget {
  const _EditorialEyebrow({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: Theme.of(context).textTheme.labelSmall?.copyWith(
        color: Theme.of(context).colorScheme.primary,
        letterSpacing: 1.7,
      ),
    );
  }
}

class _LanguageToggle extends StatelessWidget {
  const _LanguageToggle({required this.language, required this.onChanged});
  final PortfolioLanguage language;
  final ValueChanged<PortfolioLanguage> onChanged;
  @override
  Widget build(BuildContext context) {
    final colors = _PanelColors.of(context);
    return Align(
      alignment: Alignment.center,
      child: SegmentedButton<PortfolioLanguage>(
        segments: const [
          ButtonSegment(value: PortfolioLanguage.id, label: Text('ID')),
          ButtonSegment(value: PortfolioLanguage.en, label: Text('EN')),
        ],
        selected: {language},
        onSelectionChanged: (s) => onChanged(s.first),
        style: ButtonStyle(
          foregroundColor: WidgetStateProperty.resolveWith(
            (states) => states.contains(WidgetState.selected)
                ? colors.ink
                : colors.muted,
          ),
          backgroundColor: WidgetStateProperty.resolveWith(
            (states) => states.contains(WidgetState.selected)
                ? colors.selectedSurface
                : colors.surface,
          ),
          side: WidgetStatePropertyAll(BorderSide(color: colors.border)),
        ),
      ),
    );
  }
}

class _QuickActions extends StatelessWidget {
  const _QuickActions({
    required this.onCopyEmail,
    required this.onOpenCv,
    required this.onOpenLinkedIn,
    required this.onContactMe,
  });
  final VoidCallback onCopyEmail;
  final VoidCallback onOpenCv;
  final VoidCallback onOpenLinkedIn;
  final VoidCallback onContactMe;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      alignment: WrapAlignment.center,
      spacing: 8,
      runSpacing: 8,
      children: [
        _ActionButton(
          icon: Icons.copy_rounded,
          label: 'Copy Email',
          onPressed: onCopyEmail,
        ),
        _ActionButton(
          icon: Icons.work_outline_rounded,
          label: 'LinkedIn',
          onPressed: onOpenLinkedIn,
        ),
        _ActionButton(
          icon: Icons.mail_outline_rounded,
          label: 'Contact',
          onPressed: onContactMe,
          filled: true,
        ),
        _ActionButton(
          icon: Icons.picture_as_pdf_outlined,
          label: 'CV / PDF',
          onPressed: onOpenCv,
          tonal: true,
        ),
      ],
    );
  }
}

class _ActionButton extends StatelessWidget {
  const _ActionButton({
    required this.icon,
    required this.label,
    required this.onPressed,
    this.filled = false,
    this.tonal = false,
  });
  final IconData icon;
  final String label;
  final VoidCallback onPressed;
  final bool filled;
  final bool tonal;

  @override
  Widget build(BuildContext context) {
    if (filled) {
      return NeumorphicAction(
        label: label,
        icon: icon,
        primary: true,
        onPressed: onPressed,
      );
    }
    if (tonal) {
      return NeumorphicAction(label: label, icon: icon, onPressed: onPressed);
    }
    return NeumorphicAction(label: label, icon: icon, onPressed: onPressed);
  }
}

class _ThemeToggle extends StatelessWidget {
  const _ThemeToggle({required this.themeMode, required this.onChanged});
  final ThemeMode themeMode;
  final ValueChanged<ThemeMode> onChanged;
  @override
  Widget build(BuildContext context) {
    final colors = _PanelColors.of(context);
    return SegmentedButton<ThemeMode>(
      segments: const [
        ButtonSegment(
          value: ThemeMode.system,
          icon: Icon(Icons.brightness_auto_rounded, size: 16),
          label: Text('System'),
        ),
        ButtonSegment(
          value: ThemeMode.light,
          icon: Icon(Icons.light_mode_rounded, size: 16),
          label: Text('Light'),
        ),
        ButtonSegment(
          value: ThemeMode.dark,
          icon: Icon(Icons.dark_mode_rounded, size: 16),
          label: Text('Dark'),
        ),
      ],
      selected: {themeMode},
      onSelectionChanged: (s) => onChanged(s.first),
      style: ButtonStyle(
        foregroundColor: WidgetStateProperty.resolveWith(
          (states) =>
              states.contains(WidgetState.selected) ? colors.ink : colors.muted,
        ),
        backgroundColor: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.selected)
              ? colors.selectedSurface
              : colors.surface,
        ),
        side: WidgetStatePropertyAll(BorderSide(color: colors.border)),
      ),
    );
  }
}

class _PanelColors {
  const _PanelColors({
    required this.ink,
    required this.muted,
    required this.surface,
    required this.selectedSurface,
    required this.border,
    required this.field,
  });

  final Color ink;
  final Color muted;
  final Color surface;
  final Color selectedSurface;
  final Color border;
  final Color field;

  static _PanelColors of(BuildContext context) {
    final theme = Theme.of(context);
    return _PanelColors(
      ink: theme.colorScheme.onSurface,
      muted: theme.colorScheme.onSurfaceVariant,
      surface: theme.scaffoldBackgroundColor,
      selectedSurface: theme.colorScheme.primaryContainer,
      border: theme.colorScheme.outlineVariant,
      field: MoruTokens.colorsFor(theme.brightness).subtle,
    );
  }
}

class _ControlPanel extends StatelessWidget {
  const _ControlPanel({
    required this.controller,
    required this.searchController,
    required this.onSkills,
    required this.onFeatured,
    required this.onSectionSelected,
    required this.onCopyEmail,
    required this.onOpenCv,
    required this.onOpenLinkedIn,
    required this.onContactMe,
    required this.onCollapse,
  });
  final PortfolioController controller;
  final TextEditingController searchController;
  final VoidCallback onSkills, onFeatured;
  final ValueChanged<String> onSectionSelected;
  final VoidCallback onCopyEmail, onOpenCv, onOpenLinkedIn, onContactMe;
  final VoidCallback onCollapse;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isCompact = MediaQuery.sizeOf(context).width < MoruBreakpoint.wide;
    final colors = _PanelColors.of(context);
    return Container(
      decoration: BoxDecoration(color: theme.scaffoldBackgroundColor),
      padding: EdgeInsets.fromLTRB(
        isCompact ? MoruSpacing.lg : MoruSpacing.xl,
        MoruSpacing.md,
        isCompact ? MoruSpacing.lg : MoruSpacing.xl,
        MoruSpacing.xl,
      ),
      child: DefaultTextStyle(
        style: TextStyle(color: colors.ink),
        child: isCompact
            ? _buildCompactPanel(context, theme)
            : _buildDesktopPanel(context, theme),
      ),
    );
  }

  Widget _buildDesktopPanel(BuildContext context, ThemeData theme) {
    final colors = _PanelColors.of(context);
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _PanelHeader(onCollapse: onCollapse),
        const SizedBox(height: MoruSpacing.lg),
        const _PanelProfileCard(),
        const SizedBox(height: MoruSpacing.xl),
        _PanelSection(
          icon: Icons.menu_book_rounded,
          title: 'Jelajahi',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _NavTextButton(
                label: controller.language == PortfolioLanguage.en
                    ? 'Skills'
                    : 'Keahlian',
                onPressed: onSkills,
              ),
              _NavTextButton(label: 'Featured', onPressed: onFeatured),
              for (final section in controller.sections)
                _NavTextButton(
                  label: section.titleFor(controller.language),
                  onPressed: () => onSectionSelected(section.id),
                ),
            ],
          ),
        ),
        const SizedBox(height: MoruSpacing.md),
        _PanelSection(
          icon: Icons.tune_rounded,
          title: 'Preferensi',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _LanguageToggle(
                language: controller.language,
                onChanged: controller.setLanguage,
              ),
              const SizedBox(height: MoruSpacing.md),
              _ThemeToggle(
                themeMode: controller.themeMode,
                onChanged: controller.setThemeMode,
              ),
            ],
          ),
        ),
        const SizedBox(height: MoruSpacing.md),
        _PanelSection(
          icon: Icons.manage_search_rounded,
          title: 'Cari proyek',
          child: _ProjectControls(
            controller: searchController,
            selectedFilterId: controller.selectedFilterId,
            onSearchChanged: controller.setQuery,
            onFilterChanged: controller.setFilter,
          ),
        ),
        const SizedBox(height: MoruSpacing.md),
        _PanelSection(
          icon: Icons.bolt_rounded,
          title: 'Hubungi',
          child: _QuickActions(
            onCopyEmail: onCopyEmail,
            onOpenCv: onOpenCv,
            onOpenLinkedIn: onOpenLinkedIn,
            onContactMe: onContactMe,
          ),
        ),
        const SizedBox(height: MoruSpacing.md),
        FilledButton.tonalIcon(
          onPressed: () => Navigator.of(context).pushNamed('/admin'),
          icon: const Icon(Icons.edit_note_rounded, size: 18),
          label: const Text('Edit Panel'),
          style: FilledButton.styleFrom(
            backgroundColor: theme.colorScheme.primary,
            foregroundColor: theme.colorScheme.onPrimary,
          ),
        ),
        if (controller.statusMessage != null) ...[
          const SizedBox(height: MoruSpacing.md),
          Text(
            controller.statusMessage!,
            style: theme.textTheme.bodySmall?.copyWith(color: colors.muted),
          ),
        ],
      ],
    );
  }

  Widget _buildCompactPanel(BuildContext context, ThemeData theme) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _PanelHeader(onCollapse: onCollapse),
        const SizedBox(height: MoruSpacing.lg),
        const _PanelProfileCard(compact: true),
        const SizedBox(height: MoruSpacing.lg),
        _PanelSection(
          icon: Icons.menu_book_rounded,
          title: 'Jelajahi',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _NavTextButton(
                label: controller.language == PortfolioLanguage.en
                    ? 'Skills'
                    : 'Keahlian',
                onPressed: onSkills,
              ),
              _NavTextButton(label: 'Featured', onPressed: onFeatured),
              for (final section in controller.sections)
                _NavTextButton(
                  label: section.titleFor(controller.language),
                  onPressed: () => onSectionSelected(section.id),
                ),
            ],
          ),
        ),
        const SizedBox(height: MoruSpacing.md),
        _PanelSection(
          icon: Icons.tune_rounded,
          title: 'Preferensi',
          child: Column(
            children: [
              _LanguageToggle(
                language: controller.language,
                onChanged: controller.setLanguage,
              ),
              const SizedBox(height: MoruSpacing.md),
              _ThemeToggle(
                themeMode: controller.themeMode,
                onChanged: controller.setThemeMode,
              ),
            ],
          ),
        ),
        const SizedBox(height: MoruSpacing.md),
        _PanelSection(
          icon: Icons.manage_search_rounded,
          title: 'Cari proyek',
          child: _ProjectControls(
            controller: searchController,
            selectedFilterId: controller.selectedFilterId,
            onSearchChanged: controller.setQuery,
            onFilterChanged: controller.setFilter,
          ),
        ),
        const SizedBox(height: MoruSpacing.md),
        _PanelSection(
          icon: Icons.bolt_rounded,
          title: 'Hubungi',
          child: _QuickActions(
            onCopyEmail: onCopyEmail,
            onOpenCv: onOpenCv,
            onOpenLinkedIn: onOpenLinkedIn,
            onContactMe: onContactMe,
          ),
        ),
        const SizedBox(height: MoruSpacing.sm),
        FilledButton.tonalIcon(
          onPressed: () => Navigator.of(context).pushNamed('/admin'),
          icon: const Icon(Icons.edit_note_rounded, size: 18),
          label: const Text('Edit Panel'),
          style: FilledButton.styleFrom(
            backgroundColor: theme.colorScheme.primary,
            foregroundColor: theme.colorScheme.onPrimary,
          ),
        ),
      ],
    );
  }
}

class _CollapsedPanelButton extends StatelessWidget {
  const _CollapsedPanelButton({required this.onPressed});

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return NeumorphicIconButton(
      icon: Icons.tune_rounded,
      tooltip: 'Buka panel samping',
      onPressed: onPressed,
      size: 54,
    );
  }
}

class _PanelSection extends StatelessWidget {
  const _PanelSection({
    required this.icon,
    required this.title,
    required this.child,
  });

  final IconData icon;
  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(vertical: MoruSpacing.lg),
      decoration: BoxDecoration(
        border: Border(
          top: BorderSide(
            color: theme.colorScheme.outlineVariant.withValues(alpha: 0.4),
          ),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Icon(icon, size: 16, color: theme.colorScheme.primary),
              const SizedBox(width: MoruSpacing.sm),
              Text(title, style: theme.textTheme.labelLarge),
            ],
          ),
          const SizedBox(height: MoruSpacing.md),
          child,
        ],
      ),
    );
  }
}

class _PanelProfileCard extends StatelessWidget {
  const _PanelProfileCard({this.compact = false});

  final bool compact;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: compact ? 56 : 72,
          height: compact ? 56 : 72,
          decoration: BoxDecoration(
            color: theme.colorScheme.surfaceContainerHighest,
            borderRadius: BorderRadius.circular(MoruRadius.control),
            border: Border.all(color: theme.colorScheme.outlineVariant),
          ),
          clipBehavior: Clip.antiAlias,
          child: compact
              ? Icon(
                  Icons.person_outline_rounded,
                  color: theme.colorScheme.onSurfaceVariant,
                  size: 28,
                )
              : Image.asset(
                  'assets/images/profile_portrait.png',
                  fit: BoxFit.cover,
                  errorBuilder: (_, _, _) => Icon(
                    Icons.person_outline_rounded,
                    color: theme.colorScheme.onSurfaceVariant,
                    size: 32,
                  ),
                ),
        ),
        const SizedBox(height: MoruSpacing.lg),
        Text(
          'Muhammad Varian Warrick',
          style: theme.textTheme.titleMedium?.copyWith(
            color: theme.colorScheme.onSurface,
          ),
        ),
        const SizedBox(height: MoruSpacing.xs),
        Container(
          padding: const EdgeInsets.symmetric(
            horizontal: MoruSpacing.md,
            vertical: MoruSpacing.xs,
          ),
          decoration: NeumorphicTokens.decoration(
            context,
            radius: MoruRadius.control,
            depth: 2,
            inset: true,
          ),
          child: Text(
            'Information Systems · UI/UX',
            style: theme.textTheme.labelSmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ),
        if (!compact) ...[
          const SizedBox(height: MoruSpacing.lg),
          Text(
            'Portfolio yang menggabungkan desain antarmuka, pengembangan aplikasi, dan insight berbasis data.',
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ],
    );
  }
}

class _PanelHeader extends StatelessWidget {
  const _PanelHeader({required this.onCollapse});

  final VoidCallback onCollapse;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = _PanelColors.of(context);
    return Row(
      children: [
        Container(
          width: MoruControlSize.compact,
          height: MoruControlSize.compact,
          decoration: BoxDecoration(
            color: theme.colorScheme.primary.withValues(alpha: 0.10),
            borderRadius: BorderRadius.circular(MoruRadius.control),
          ),
          child: Icon(
            Icons.space_dashboard_outlined,
            color: theme.colorScheme.primary,
            size: 18,
          ),
        ),
        const SizedBox(width: MoruSpacing.md),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Navigasi',
                style: theme.textTheme.titleSmall?.copyWith(color: colors.ink),
              ),
              Text(
                'Daftar isi & tools',
                style: theme.textTheme.bodySmall?.copyWith(color: colors.muted),
              ),
            ],
          ),
        ),
        IconButton(
          tooltip: 'Tutup panel',
          onPressed: onCollapse,
          icon: const Icon(Icons.close_rounded, size: 19),
          style: IconButton.styleFrom(
            backgroundColor: colors.surface,
            foregroundColor: colors.ink,
            side: BorderSide(color: colors.border),
            shape: const CircleBorder(),
          ),
        ),
      ],
    );
  }
}

class _NavTextButton extends StatefulWidget {
  const _NavTextButton({required this.label, required this.onPressed});
  final String label;
  final VoidCallback onPressed;

  @override
  State<_NavTextButton> createState() => _NavTextButtonState();
}

class _NavTextButtonState extends State<_NavTextButton> {
  bool _hovered = false;
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = _PanelColors.of(context);
    final cleanLabel = _formatPanelLabel(_cleanPanelText(widget.label));
    return Padding(
      padding: const EdgeInsets.only(bottom: MoruSpacing.xs),
      child: MouseRegion(
        onEnter: (_) => setState(() => _hovered = true),
        onExit: (_) => setState(() => _hovered = false),
        cursor: SystemMouseCursors.click,
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: widget.onPressed,
            borderRadius: BorderRadius.circular(MoruRadius.control),
            child: AnimatedContainer(
              duration: MoruMotion.base,
              curve: MoruMotion.enter,
              padding: const EdgeInsets.symmetric(
                horizontal: MoruSpacing.md,
                vertical: MoruSpacing.sm,
              ),
              decoration: BoxDecoration(
                color: _hovered
                    ? theme.colorScheme.primaryContainer.withValues(alpha: 0.45)
                    : colors.surface,
                borderRadius: BorderRadius.circular(MoruRadius.control),
                border: Border.all(
                  color: _hovered ? theme.colorScheme.primary : colors.border,
                ),
                boxShadow: NeumorphicTokens.decoration(
                  context,
                  radius: MoruRadius.control,
                  depth: _hovered ? 2 : 4,
                  inset: _hovered,
                ).boxShadow,
              ),
              child: Row(
                children: [
                  Container(
                    width: 28,
                    height: 28,
                    decoration: NeumorphicTokens.decoration(
                      context,
                      radius: MoruRadius.control,
                      depth: 2,
                      inset: true,
                    ),
                    child: Icon(
                      _navIcon(cleanLabel),
                      size: 16,
                      color: _hovered
                          ? theme.colorScheme.primary
                          : colors.muted,
                    ),
                  ),
                  const SizedBox(width: MoruSpacing.md),
                  Expanded(
                    child: Text(
                      cleanLabel,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.labelMedium?.copyWith(
                        color: _hovered
                            ? theme.colorScheme.primary
                            : colors.ink,
                      ),
                    ),
                  ),
                  AnimatedOpacity(
                    opacity: _hovered ? 1 : 0,
                    duration: MoruMotion.fast,
                    child: Icon(
                      Icons.arrow_forward_rounded,
                      size: 16,
                      color: theme.colorScheme.primary,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

String _cleanPanelText(String value) {
  final withoutBrokenEmoji = value.replaceAll(RegExp(r'[^\x20-\x7E]+'), ' ');
  return withoutBrokenEmoji
      .replaceAll(RegExp(r'^[\s\-]+'), '')
      .replaceAll(RegExp(r'\s+'), ' ')
      .trim();
}

IconData _navIcon(String label) {
  final lower = label.toLowerCase();
  if (lower.contains('profil')) return Icons.person_outline_rounded;
  if (lower.contains('featured')) return Icons.star_outline_rounded;
  if (lower.contains('pendidikan') || lower.contains('education')) {
    return Icons.school_outlined;
  }
  if (lower.contains('internship')) return Icons.business_center_outlined;
  if (lower.contains('project')) return Icons.folder_copy_outlined;
  if (lower.contains('volunteering')) return Icons.diversity_3_outlined;
  if (lower.contains('skill')) return Icons.psychology_alt_outlined;
  if (lower.contains('qualification') || lower.contains('extra')) {
    return Icons.workspace_premium_outlined;
  }
  return Icons.article_outlined;
}

String _formatPanelLabel(String value) {
  final normalized = value.trim().replaceAll(RegExp(r'\s+'), ' ');
  if (normalized.isEmpty) return value;

  final isAllCaps = normalized == normalized.toUpperCase();
  if (!isAllCaps) return normalized;

  return normalized
      .toLowerCase()
      .split(' ')
      .map((word) {
        if (word.isEmpty) return word;
        final parts = word.split('/');
        if (parts.length > 1) {
          return parts.map((part) => part.toUpperCase()).join('/');
        }
        return '${word[0].toUpperCase()}${word.substring(1)}';
      })
      .join(' ');
}

class _CurrentlyExploring extends StatelessWidget {
  const _CurrentlyExploring({required this.items});
  final List<String> items;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SectionHeading(title: 'Currently Exploring'),
        Wrap(
          spacing: MoruSpacing.sm,
          runSpacing: MoruSpacing.sm,
          children: [
            for (final item in items)
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: MoruSpacing.lg,
                  vertical: MoruSpacing.sm,
                ),
                decoration: BoxDecoration(
                  color: theme.colorScheme.primaryContainer,
                  borderRadius: BorderRadius.circular(MoruRadius.control),
                  border: Border.all(
                    color: theme.colorScheme.outlineVariant.withValues(
                      alpha: 0.5,
                    ),
                  ),
                  boxShadow: NeumorphicTokens.decoration(
                    context,
                    radius: MoruRadius.control,
                    depth: 2,
                    inset: true,
                  ).boxShadow,
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.auto_awesome_rounded,
                      size: MoruControlSize.compact / 2,
                      color: theme.colorScheme.primary,
                    ),
                    const SizedBox(width: MoruSpacing.xs),
                    Text(
                      item,
                      style: theme.textTheme.bodySmall?.copyWith(
                        fontWeight: FontWeight.w600,
                        color: theme.colorScheme.primary,
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ],
    );
  }
}

class _FeaturedProjects extends StatelessWidget {
  const _FeaturedProjects({required this.entries, required this.language});
  final List<PortfolioEntry> entries;
  final PortfolioLanguage language;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(
            top: MoruSpacing.xxxxl,
            bottom: MoruSpacing.xl,
          ),
          child: Row(
            children: [
              Text(
                'Featured Projects',
                style: theme.textTheme.labelSmall?.copyWith(
                  color: theme.colorScheme.primary,
                  letterSpacing: 1.8,
                ),
              ),
              const SizedBox(width: MoruSpacing.lg),
              Expanded(child: Divider(color: theme.dividerColor)),
            ],
          ),
        ),
        if (entries.isEmpty)
          Text(
            'Tidak ada proyek yang cocok dengan pencarian atau filter.',
            style: Theme.of(context).textTheme.bodyMedium,
          )
        else
          for (var index = 0; index < entries.length; index++)
            _FeaturedProjectRow(
              index: index + 1,
              entry: entries[index],
              language: language,
            ),
      ],
    );
  }
}

class _FeaturedProjectRow extends StatelessWidget {
  const _FeaturedProjectRow({
    required this.index,
    required this.entry,
    required this.language,
  });

  final int index;
  final PortfolioEntry entry;
  final PortfolioLanguage language;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: MoruSpacing.sm),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 34,
            child: Text(
              index.toString().padLeft(2, '0'),
              style: theme.textTheme.labelSmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ),
          Expanded(
            child: EntryLink.withLanguage(entry: entry, language: language),
          ),
        ],
      ),
    );
  }
}

class _ProjectControls extends StatelessWidget {
  const _ProjectControls({
    required this.controller,
    required this.selectedFilterId,
    required this.onSearchChanged,
    required this.onFilterChanged,
  });
  final TextEditingController controller;
  final String selectedFilterId;
  final ValueChanged<String> onSearchChanged;
  final ValueChanged<String> onFilterChanged;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = _PanelColors.of(context);
    return Padding(
      padding: const EdgeInsets.only(top: MoruSpacing.xs),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          TextField(
            controller: controller,
            onChanged: onSearchChanged,
            style: theme.textTheme.bodyMedium,
            decoration: InputDecoration(
              labelText: 'Search',
              labelStyle: theme.textTheme.bodySmall,
              floatingLabelStyle: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.primary,
              ),
              prefixIcon: Icon(Icons.search_rounded, color: colors.muted),
              fillColor: colors.field,
              isDense: true,
            ),
          ),
          const SizedBox(height: MoruSpacing.md),
          Wrap(
            spacing: MoruSpacing.xs,
            runSpacing: MoruSpacing.xs,
            children: [
              for (final filter in projectFilters)
                NeumorphicChoice(
                  label: filter.label,
                  selected: selectedFilterId == filter.id,
                  onSelected: (_) => onFilterChanged(filter.id),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
