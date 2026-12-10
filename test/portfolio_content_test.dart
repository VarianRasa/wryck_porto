import 'dart:convert';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wryck_porto/controllers/portfolio_controller.dart';
import 'package:wryck_porto/data/portfolio_content.dart';
import 'package:wryck_porto/models/portfolio_models.dart';
import 'package:wryck_porto/services/firebase_portfolio_backend.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('all portfolio entry slugs are unique', () {
    final slugs = portfolioEntries.map((entry) => entry.slug).toList();

    expect(slugs.toSet(), hasLength(slugs.length));
  });

  test('all section references point to existing portfolio entries', () {
    final slugs = portfolioEntries.map((entry) => entry.slug).toSet();

    for (final section in portfolioSections) {
      for (final entrySlug in section.entrySlugs) {
        expect(
          slugs,
          contains(entrySlug),
          reason: '${section.id} references $entrySlug',
        );
      }
    }
  });

  test('all section ids are unique and have editable titles', () {
    final ids = portfolioSections.map((section) => section.id).toList();

    expect(ids.toSet(), hasLength(ids.length));
    for (final section in portfolioSections) {
      expect(section.title.trim(), isNotEmpty);
      expect(section.titleFor(PortfolioLanguage.en).trim(), isNotEmpty);
    }
  });

  test('featured projects and filters reference valid project entries', () {
    final projectSlugs = portfolioEntries
        .where((entry) => entry.kind == PortfolioEntryKind.project)
        .map((entry) => entry.slug)
        .toSet();

    for (final slug in featuredProjectSlugs) {
      expect(projectSlugs, contains(slug), reason: 'featured project $slug');
    }

    for (final filter in projectFilters) {
      for (final slug in filter.projectSlugs) {
        expect(projectSlugs, contains(slug), reason: '${filter.id} uses $slug');
      }
    }
  });

  test('featured projects include new repos and retain existing projects', () {
    expect(
      featuredProjectSlugs,
      containsAll([
        'smart-employee-jsc-redesign',
        'data-warehouse-olap',
        'sim-online-ui',
        'necliv-application',
        'wryck-porto',
        'varian-canvas',
        'var-lifeos',
        'warrieck-timer',
        'warrieck-studio',
        'focusbro',
        'varian-careers-website',
      ]),
    );
    final simOnline = portfolioEntryBySlug['sim-online-ui']!;
    expect(simOnline.title, 'SIM Online');
    expect(simOnline.subtitle, 'UPNVJ');
    expect(simOnline.period, '2023');
    expect(
      simOnline.mediaItems.map((m) => m.url),
      contains(
        'https://www.figma.com/design/lOqvKNU28j8BrzPG9xUe03/Kelompok-5-UAS-SIM-Online?m=auto&t=fBdxT9K5l0NHTiLR-1',
      ),
    );
  });

  test('profile and education reflect the supplied CV', () {
    final profile = portfolioEntryBySlug['profile']!;
    final education = portfolioEntryBySlug['upnvj-information-system']!;
    final internship = portfolioEntryBySlug['jakarta-smart-city-internship']!;

    expect(profile.summary, contains('desain UI/UX'));
    expect(profile.summaryEn, contains('UI/UX design'));
    expect(profile.detailParagraphsEn.join(' '), contains('AI-assisted'));
    expect(education.period, 'Agustus 2022 – September 2026');
    expect(education.subtitle, 'Sarjana Sistem Informasi');
    expect(education.subtitleEn, 'Bachelor of Information Systems');
    expect(education.summary, contains('3.89/4.00'));
    expect(education.bullets.join(' '), contains('Human-Computer Interaction'));
    expect(internship.period, 'Sept 2024 - Jan 2025');
    expect(
      internship.bulletsEn.join(' '),
      contains('cross-functional collaboration'),
    );
  });

  test('CV-backed skill, interest, certificate, and tool facts are complete', () {
    final skills = portfolioEntryBySlug['skills']!;
    final interests = portfolioEntryBySlug['interests']!;
    final certification = portfolioEntryBySlug['certification']!;
    final tools = portfolioEntryBySlug['tools']!;

    expect(skills.bullets.join(' '), contains('Creativity'));
    expect(skills.bullets.join(' '), contains('Flutter'));
    expect(skills.bullets.join(' '), contains('Rust'));
    expect(skills.bullets.join(' '), contains('PostgreSQL'));
    expect(interests.bullets, [
      'Software Development, System Analysis, UI/UX Design, Database Management, Artificial Intelligence.',
    ]);
    expect(
      interests.summary,
      'Software Development, System Analysis, UI/UX Design, Database Management, dan Artificial Intelligence.',
    );
    expect(certification.bullets, hasLength(5));
    expect(
      certification.bullets,
      contains('Code Generations and Optimization Certificate.'),
    );
    expect(
      certification.mediaItems.map((item) => item.title),
      containsAll([
        'BNSP — Junior Web Programmer',
        'IBM — Code Generation and Optimization Using IBM Granite',
        'IBM SkillsBuild — Code Generation & Optimization (MDL-566)',
        'IBM SkillsBuild — Use Generative AI for Software Development (MDL-504)',
        'IBM SkillsBuild — IBM Granite Models for Software Development (MDL-567)',
        'IBM × Hacktiv8 — Certification Milestone',
        'IBM — Google Drive Folder',
      ]),
    );
    expect(tools.bullets.join(' '), contains('Pencil'));
    expect(tools.bullets.join(' '), contains('Hermes Agent'));
    expect(tools.bullets.join(' '), contains('Factory Droid'));
    expect(tools.bullets.join(' '), contains('Microsoft Office'));
  });

  test(
    'CV project entries include Var and Varian while retaining extra projects',
    () {
      final chemTwist = portfolioEntryBySlug['chemtwist-application-ui']!;
      final necliv = portfolioEntryBySlug['necliv-application']!;
      final smartEmployee =
          portfolioEntryBySlug['smart-employee-jsc-redesign']!;
      final varLifeOs = portfolioEntryBySlug['var-lifeos']!;
      final varian = portfolioEntryBySlug['varian-canvas']!;

      expect(chemTwist.period, 'Mei 2022 - Juni 2022');
      expect(necliv.period, 'Februari 2023');
      expect(smartEmployee.period, 'Sept 2024 - Jan 2025');
      expect(smartEmployee.bulletsEn.join(' '), contains('responsive design'));
      expect(smartEmployee.summaryEn, contains('functionality gaps'));
      expect(varLifeOs.period, 'May 2026 - Present');
      expect(
        varLifeOs.bulletsEn.join(' '),
        contains('AI-assisted implementation'),
      );
      expect(varian.period, 'Aug 2026 - Present');
      expect(varian.bulletsEn.join(' '), contains('AI coding agents'));
      expect(portfolioEntryBySlug, contains('warrieck-timer'));
      expect(portfolioEntryBySlug, contains('warrieck-studio'));
      expect(portfolioEntryBySlug, contains('focusbro'));
      expect(portfolioEntryBySlug, contains('varian-careers-website'));
      expect(portfolioEntryBySlug, contains('focusbro'));
      expect(portfolioEntryBySlug, contains('varian-careers-website'));
      expect(
        portfolioEntryBySlug['focusbro']!.summaryEn,
        contains('productivity and focus application'),
      );
      expect(
        portfolioEntryBySlug['varian-careers-website']!.summaryEn,
        contains('careers website for Varian'),
      );
    },
  );

  test('hosted CV asset is a bundled PDF', () async {
    final bytes = await File(
      'web/cv_muhammad_varian_warrick.pdf',
    ).readAsBytes();

    expect(utf8.decode(bytes.take(5).toList()), '%PDF-');
    expect(
      latin1.decode(bytes),
      contains('/Title (CV_General IT_Muhammad Varian Warrick)'),
    );
    expect(bytes.length, greaterThan(100000));
    expect(File('web/videos/focusbro-demo.mp4').existsSync(), isTrue);
  });

  test('English proficiency matches the latest CV in both languages', () {
    final language = portfolioEntryBySlug['languages']!;

    expect(language.summary, contains('English (Intermediate Proficiency)'));
    expect(language.summaryEn, contains('English (Intermediate Proficiency)'));
    expect(language.bullets, contains('English (Intermediate Proficiency).'));
    expect(language.bulletsEn, contains('English (Intermediate Proficiency).'));
    expect(language.detailParagraphs.single, contains('intermediate'));
    expect(language.detailParagraphsEn.single, contains('intermediate'));
  });

  test('Smart Employee project includes the current CV contribution', () {
    final project = portfolioEntryBySlug['smart-employee-jsc-redesign']!;

    expect(project.period, 'Sept 2024 - Jan 2025');
    expect(
      project.bullets.last,
      'Membuat antarmuka Smart Employee menggunakan Figma.',
    );
    expect(project.bulletsEn.join(' '), contains('functionality gaps'));
  });

  test('updated entries survive JSON serialization', () {
    final original = portfolioEntryBySlug['certification']!;
    final restored = PortfolioEntry.fromJson(
      Map<String, dynamic>.from(original.toJson()),
    );

    expect(restored.title, original.title);
    expect(restored.bullets, original.bullets);
    expect(restored.detailParagraphs, original.detailParagraphs);
  });

  test('deployed web projects wire existing local preview screenshots', () {
    for (final slug in [
      'varian-canvas',
      'var-lifeos',
      'warrieck-timer',
      'warrieck-studio',
      'wryck-porto',
    ]) {
      final entry = portfolioEntryBySlug[slug]!;
      expect(entry.previewAssetPath, isNotNull, reason: slug);
      expect(
        File(entry.previewAssetPath!).existsSync(),
        isTrue,
        reason: '${entry.previewAssetPath} should exist for $slug',
      );
    }
    expect(
      portfolioEntryBySlug['wryck-porto']!.mediaItems.map((m) => m.url),
      contains('https://varianwarrick.web.app/'),
    );
    expect(
      portfolioEntryBySlug['smart-employee-jsc-redesign']!.mediaItems.map(
        (m) => m.url,
      ),
      containsAll([
        'https://smartemployee-app-59c4f.web.app/',
        'https://www.figma.com/design/r10lGMOZeP6sKeAgdUPUNj/CloneSmartEmployee?node-id=0-1&t=b0FeIjReUYajnvC4-1',
      ]),
    );
  });

  test('gallery preview items reference existing assets and hosted videos', () {
    const slugsWithGallery = [
      'warrieck-timer',
      'var-lifeos',
      'warrieck-studio',
      'focusbro',
      'varian-canvas',
      'smart-employee-jsc-redesign',
      'sim-online-ui',
      'wryck-porto',
    ];
    for (final slug in slugsWithGallery) {
      final entry = portfolioEntryBySlug[slug]!;
      expect(
        entry.previewItems,
        isNotEmpty,
        reason: '$slug should expose a preview gallery',
      );
      expect(
        entry.previewItems.first.kind,
        PortfolioMediaKind.video,
        reason: '$slug gallery should start with the walkthrough video',
      );
      for (final item in entry.previewItems) {
        if (item.kind == PortfolioMediaKind.image) {
          expect(item.url, startsWith('assets/images/projects/$slug/'));
          expect(
            File(item.url).existsSync(),
            isTrue,
            reason: '${item.url} should exist for $slug',
          );
        } else if (item.kind == PortfolioMediaKind.video) {
          expect(
            item.url,
            'https://varianwarrick.web.app/videos/projects/$slug/hero.mp4',
            reason: '$slug hero video URL',
          );
          final localPath = item.url.replaceFirst(
            'https://varianwarrick.web.app/',
            'web/',
          );
          expect(
            File(localPath).existsSync(),
            isTrue,
            reason: '$localPath should exist for $slug',
          );
          final poster = item.description;
          expect(poster, isNotNull, reason: '$slug video needs a poster');
          expect(
            File(poster!).existsSync(),
            isTrue,
            reason: 'poster $poster should exist for $slug',
          );
        }
      }
    }

    for (final slug in [
      'chemtwist-application-ui',
      'necliv-application',
      'data-warehouse-olap',
      'varian-careers-website',
    ]) {
      expect(
        portfolioEntryBySlug[slug]!.previewItems,
        isEmpty,
        reason: '$slug has no obtainable visuals and stays gallery-free',
      );
    }
  });

  test('gallery allowlist accepts curated asset and hero video paths', () {
    expect(
      isCuratedGalleryAssetPath(
        'assets/images/projects/warrieck-timer/01-dashboard.webp',
        'warrieck-timer',
      ),
      isTrue,
    );
    expect(
      isCuratedGalleryVideoUrl(
        'https://varianwarrick.web.app/videos/projects/warrieck-timer/hero.mp4',
        'warrieck-timer',
      ),
      isTrue,
    );
  });

  test('gallery allowlist rejects non-curated URLs', () {
    // Images must be bundled assets of the owning entry.
    expect(
      isCuratedGalleryAssetPath(
        'https://evil.example/a.webp',
        'warrieck-timer',
      ),
      isFalse,
    );
    expect(
      isCuratedGalleryAssetPath(
        'http://169.254.169.254/a.webp',
        'warrieck-timer',
      ),
      isFalse,
    );
    expect(
      isCuratedGalleryAssetPath(
        'https://varianwarrick.web.app/videos/projects/warrieck-timer/hero.mp4',
        'warrieck-timer',
      ),
      isFalse,
    );
    expect(
      isCuratedGalleryAssetPath(
        'assets/images/projects/var-lifeos/01-landing.webp',
        'warrieck-timer',
      ),
      isFalse,
      reason: 'asset of another entry',
    );
    expect(
      isCuratedGalleryAssetPath(
        'assets/images/projects/warrieck-timer/../secret.webp',
        'warrieck-timer',
      ),
      isFalse,
    );
    expect(
      isCuratedGalleryAssetPath(
        'assets/images/projects/warrieck-timer\\evil.webp',
        'warrieck-timer',
      ),
      isFalse,
    );
    expect(
      isCuratedGalleryAssetPath(
        'assets/images/projects/warrieck-timer/01-dashboard.webp',
        '',
      ),
      isFalse,
    );

    // Videos must be the first-party hero for the owning entry.
    expect(
      isCuratedGalleryVideoUrl(
        'https://evil.example/videos/projects/warrieck-timer/hero.mp4',
        'warrieck-timer',
      ),
      isFalse,
    );
    expect(
      isCuratedGalleryVideoUrl(
        'http://varianwarrick.web.app/videos/projects/warrieck-timer/hero.mp4',
        'warrieck-timer',
      ),
      isFalse,
      reason: 'http is not allowed',
    );
    expect(
      isCuratedGalleryVideoUrl(
        'https://varianwarrick.web.app/videos/projects/var-lifeos/hero.mp4',
        'warrieck-timer',
      ),
      isFalse,
      reason: 'video of another entry',
    );
    expect(
      isCuratedGalleryVideoUrl(
        'https://varianwarrick.web.app/videos/projects/warrieck-timer/hero.mp4?token=abc',
        'warrieck-timer',
      ),
      isFalse,
      reason: 'query params are not allowed',
    );
    expect(
      isCuratedGalleryVideoUrl(
        'https://user:pass@varianwarrick.web.app/videos/projects/warrieck-timer/hero.mp4',
        'warrieck-timer',
      ),
      isFalse,
      reason: 'user info is not allowed',
    );
    expect(
      isCuratedGalleryVideoUrl(
        'assets/images/projects/warrieck-timer/01-dashboard.webp',
        'warrieck-timer',
      ),
      isFalse,
    );
  });

  test('remote previewItems are sanitized on JSON read', () {
    final json = <String, dynamic>{
      'slug': 'warrieck-timer',
      'kind': 'project',
      'title': 'Timer',
      'summary': 'Summary',
      'detailParagraphs': <String>[],
      'previewItems': <Map<String, dynamic>>[
        {
          'kind': 'video',
          'title': 'Walkthrough',
          'url':
              'https://varianwarrick.web.app/videos/projects/warrieck-timer/hero.mp4',
          'description':
              'assets/images/projects/warrieck-timer/01-dashboard.webp',
          'contentType': 'video/mp4',
          'fileName': 'hero.mp4',
        },
        {
          'kind': 'image',
          'title': 'Dashboard',
          'url': 'assets/images/projects/warrieck-timer/01-dashboard.webp',
        },
        {
          'kind': 'image',
          'title': 'Remote tracking pixel',
          'url': 'https://evil.example/track.webp',
        },
        {
          'kind': 'video',
          'title': 'Foreign video',
          'url': 'https://evil.example/movie.mp4',
          'description': 'https://evil.example/poster.webp',
        },
        {
          'kind': 'image',
          'title': 'Other project asset',
          'url': 'assets/images/projects/var-lifeos/01-landing.webp',
        },
      ],
    };

    final restored = PortfolioEntry.fromJson(Map<String, dynamic>.from(json));

    expect(restored.previewItems.map((item) => item.url), [
      'https://varianwarrick.web.app/videos/projects/warrieck-timer/hero.mp4',
      'assets/images/projects/warrieck-timer/01-dashboard.webp',
    ]);
    expect(restored.previewItems.first.description, isNotNull);
  });

  test('gallery video with hostile poster keeps video but drops poster', () {
    final sanitized = sanitizeGalleryItems(const [
      PortfolioMediaItem(
        kind: PortfolioMediaKind.video,
        title: 'Walkthrough',
        url:
            'https://varianwarrick.web.app/videos/projects/warrieck-timer/hero.mp4',
        description: 'https://evil.example/poster.webp',
        contentType: 'video/mp4',
        fileName: 'hero.mp4',
      ),
    ], 'warrieck-timer');

    expect(sanitized, hasLength(1));
    expect(sanitized.single.description, isNull);
  });

  test('gallery sanitizer caps item count and title length', () {
    final longTitle = 'x' * (kMaxGalleryTextLength + 50);
    final items = <PortfolioMediaItem>[
      PortfolioMediaItem(
        kind: PortfolioMediaKind.image,
        title: longTitle,
        url: 'assets/images/projects/warrieck-timer/01-dashboard.webp',
      ),
      for (var i = 0; i < kMaxGalleryItems + 5; i++)
        PortfolioMediaItem(
          kind: PortfolioMediaKind.image,
          title: 'Page $i',
          url: 'assets/images/projects/warrieck-timer/page-$i.webp',
        ),
    ];

    final sanitized = sanitizeGalleryItems(items, 'warrieck-timer');

    expect(sanitized, hasLength(kMaxGalleryItems));
    expect(sanitized.first.title.length, kMaxGalleryTextLength);
  });

  test('gallery JSON round-trip preserves curated items', () {
    final original = portfolioEntryBySlug['warrieck-timer']!;

    final restored = PortfolioEntry.fromJson(
      Map<String, dynamic>.from(original.toJson()),
    );

    expect(restored.previewItems, hasLength(original.previewItems.length));
    expect(
      restored.previewItems.map((item) => item.url),
      original.previewItems.map((item) => item.url),
    );
  });

  test('remote gallery injection cannot change merged entries', () async {
    const channel = MethodChannel('posthog_flutter');
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, (_) async => null);
    addTearDown(
      () => TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(channel, null),
    );

    final controller = PortfolioController(backend: _HostileGalleryBackend());
    addTearDown(controller.dispose);

    await controller.loadRemoteEntries();

    // Local gallery wins for curated projects.
    final timer = controller.entryBySlug['warrieck-timer']!;
    expect(
      timer.previewItems.map((item) => item.url),
      portfolioEntryBySlug['warrieck-timer']!.previewItems.map(
        (item) => item.url,
      ),
    );

    // A slug with no local gallery stays gallery-free.
    expect(
      controller.entryBySlug['chemtwist-application-ui']!.previewItems,
      isEmpty,
    );

    // Remote-only entries never gain a gallery from Firestore.
    expect(
      controller.entryBySlug['remote-gallery-project']!.previewItems,
      isEmpty,
    );
  });

  test('filters cover all web projects including FocusBro and Careers', () {
    final controller = PortfolioController();
    addTearDown(controller.dispose);

    controller.setFilter('mobile-web');
    final mobileWebSlugs = controller.visibleProjects.map((e) => e.slug);
    expect(mobileWebSlugs, contains('focusbro'));
    expect(mobileWebSlugs, contains('varian-careers-website'));

    controller.setFilter('productivity');
    final productivitySlugs = controller.visibleProjects.map((e) => e.slug);
    expect(productivitySlugs, containsAll(['var-lifeos', 'focusbro']));
  });

  test('remote Firestore merge retains newly added remote entries', () async {
    const channel = MethodChannel('posthog_flutter');
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, (_) async => null);
    addTearDown(
      () => TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(channel, null),
    );

    final backend = _RemoteNewEntryBackend();
    final controller = PortfolioController(backend: backend);
    addTearDown(controller.dispose);

    await controller.loadRemoteEntries();
    expect(controller.entryBySlug['remote-only-project'], isNotNull);
    expect(controller.entryBySlug['var-lifeos'], isNotNull);
    expect(
      controller.entryBySlug['languages']!.summaryFor(PortfolioLanguage.en),
      contains('Intermediate Proficiency'),
    );
    expect(
      controller.entryBySlug['profile']!.summaryFor(PortfolioLanguage.en),
      contains('Information Technology and digital solutions'),
    );
  });
}

class _RemoteNewEntryBackend extends DisabledPortfolioBackend {
  @override
  bool get isConfigured => true;

  @override
  Future<List<PortfolioEntry>?> loadEntries() async => const [
    PortfolioEntry(
      slug: 'languages',
      kind: PortfolioEntryKind.language,
      title: 'Language',
      summary: 'Indonesia (Native) dan English (Basic).',
      summaryEn: 'Indonesian (Native) and English (Basic).',
      detailParagraphs: [],
    ),
    PortfolioEntry(
      slug: 'profile',
      kind: PortfolioEntryKind.profile,
      title: 'Muhammad Varian Warrick',
      subtitle: 'Lulusan Sistem Informasi',
      subtitleEn: 'Fresh Graduate in Information Systems',
      summary: 'Fresh graduate...',
      summaryEn: 'Fresh graduate ... data science ...',
      detailParagraphs: [],
    ),
    PortfolioEntry(
      slug: 'remote-only-project',
      kind: PortfolioEntryKind.project,
      title: 'Remote Only Project',
      summary: 'Added via admin.',
      detailParagraphs: [],
    ),
  ];
}

/// Tries to inject non-curated gallery URLs through Firestore data.
class _HostileGalleryBackend extends DisabledPortfolioBackend {
  @override
  bool get isConfigured => true;

  @override
  Future<List<PortfolioEntry>?> loadEntries() async => const [
    PortfolioEntry(
      slug: 'warrieck-timer',
      kind: PortfolioEntryKind.project,
      title: 'Remote Timer',
      summary: 'Remote summary',
      detailParagraphs: [],
      previewItems: [
        PortfolioMediaItem(
          kind: PortfolioMediaKind.video,
          title: 'Injected video',
          url: 'https://evil.example/movie.mp4',
        ),
        PortfolioMediaItem(
          kind: PortfolioMediaKind.image,
          title: 'Injected image',
          url: 'https://evil.example/track.webp',
        ),
      ],
    ),
    PortfolioEntry(
      slug: 'chemtwist-application-ui',
      kind: PortfolioEntryKind.project,
      title: 'Remote ChemTwist',
      summary: 'Remote summary',
      detailParagraphs: [],
      previewItems: [
        PortfolioMediaItem(
          kind: PortfolioMediaKind.image,
          title: 'Injected image',
          url: 'assets/images/projects/chemtwist-application-ui/01.webp',
        ),
      ],
    ),
    PortfolioEntry(
      slug: 'remote-gallery-project',
      kind: PortfolioEntryKind.project,
      title: 'Remote Only Project',
      summary: 'Added via admin.',
      detailParagraphs: [],
      previewItems: [
        PortfolioMediaItem(
          kind: PortfolioMediaKind.image,
          title: 'Injected image',
          url: 'assets/images/projects/remote-gallery-project/01.webp',
        ),
      ],
    ),
  ];
}
