import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wryck_porto/data/portfolio_content.dart';
import 'package:wryck_porto/main.dart';
import 'package:wryck_porto/models/portfolio_models.dart';
import 'package:wryck_porto/theme/quiet_editorial_theme.dart';
import 'package:wryck_porto/widgets/entry_detail_view.dart';
import 'package:wryck_porto/widgets/neumorphic_controls.dart';
import 'package:wryck_porto/widgets/platform_link_preview.dart';
import 'package:wryck_porto/widgets/skill_directory.dart';

void main() {
  testWidgets('public project detail uses a quiet editorial article layout', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MyApp(initialRoute: '/projects/necliv-application'),
    );
    await tester.pumpAndSettle();

    expect(find.byType(NeumorphicIconButton), findsNothing);
    expect(find.byKey(const ValueKey('quiet-detail-back')), findsOneWidget);
    expect(find.widgetWithText(TextButton, 'Kembali'), findsOneWidget);
    expect(find.text('Necliv Application'), findsWidgets);
  });

  testWidgets('broken project preview keeps detail and media actions', (
    tester,
  ) async {
    const entry = PortfolioEntry(
      slug: 'editorial-detail-test',
      kind: PortfolioEntryKind.project,
      title: 'Project with a missing preview',
      summary: 'The project summary stays available when media is missing.',
      detailParagraphs: [],
      tags: ['Flutter', 'Product design'],
      previewAssetPath: 'assets/not-a-real-preview.png',
      mediaItems: [
        PortfolioMediaItem(
          kind: PortfolioMediaKind.link,
          title: 'Live project',
          url: 'https://example.com/project',
        ),
      ],
    );
    await tester.pumpWidget(
      MaterialApp(
        theme: QuietEditorialTheme.build(Brightness.light),
        home: const Scaffold(
          body: SingleChildScrollView(
            child: EntryDetailView(
              entry: entry,
              language: PortfolioLanguage.id,
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Project with a missing preview'), findsOneWidget);
    expect(
      find.text('The project summary stays available when media is missing.'),
      findsOneWidget,
    );
    expect(find.textContaining('Gambar tidak ditemukan'), findsOneWidget);
    expect(find.text('Live project'), findsOneWidget);
    expect(find.byType(NeumorphicTag), findsNothing);
    final action = tester.widget<InkWell>(
      find
          .ancestor(
            of: find.text('Live project'),
            matching: find.byType(InkWell),
          )
          .first,
    );
    expect(action.onTap, isNotNull);
    final actionFinder = find
        .ancestor(of: find.text('Live project'), matching: find.byType(InkWell))
        .first;
    expect(tester.getSize(actionFinder).width, greaterThan(500));
    expect(tester.takeException(), isNull);
  });

  testWidgets('long English project detail reflows at 320px and 200% text', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(320, 568);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      MediaQuery(
        data: const MediaQueryData(
          size: Size(320, 568),
          textScaler: TextScaler.linear(2),
        ),
        child: const MyApp(
          initialRoute: '/projects/necliv-application?lang=en',
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Necliv Application'), findsWidgets);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'certification detail separates BNSP and all IBM Drive previews',
    (tester) async {
      await tester.pumpWidget(
        const MyApp(initialRoute: '/detail/certification'),
      );
      await tester.pumpAndSettle();

      expect(find.text('Pratinjau langsung'), findsWidgets);
      expect(
        find.byKey(const ValueKey('certification-preview-groups')),
        findsOneWidget,
      );
      expect(
        find.byKey(const ValueKey('certification-issuer-bnsp')),
        findsOneWidget,
      );
      expect(
        find.byKey(const ValueKey('certification-issuer-divider')),
        findsOneWidget,
      );
      expect(
        find.byKey(const ValueKey('certification-issuer-ibm')),
        findsOneWidget,
      );
      expect(find.text('BNSP — Junior Web Programmer'), findsWidgets);
      expect(
        find.text('IBM — Code Generation and Optimization Using IBM Granite'),
        findsWidgets,
      );
      expect(
        find.text('IBM SkillsBuild — Code Generation & Optimization (MDL-566)'),
        findsWidgets,
      );
      expect(
        find.text('IBM × Hacktiv8 — Certification Milestone'),
        findsWidgets,
      );
      expect(find.text('Buka folder'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );

  test('every skills-group entry resolves icons and official links', () {
    for (final slug in [
      'skills',
      'interests',
      'certification',
      'tools',
      'languages',
    ]) {
      final entry = portfolioEntryBySlug[slug]!;
      final groups = SkillDirectory.groupsForEntry(entry, PortfolioLanguage.id);
      expect(groups, isNotEmpty, reason: 'Expected skill links for $slug');
      final allSpecs = [for (final g in groups) ...g.items];
      expect(
        allSpecs.any((spec) => spec.officialUrl != null),
        isTrue,
        reason: 'Expected official URLs for $slug',
      );
    }

    final skills = portfolioEntryBySlug['skills']!;
    final skillIds = SkillDirectory.groupsForEntry(
      skills,
      PortfolioLanguage.en,
    ).expand((g) => g.items).map((s) => s.id).toList();
    expect(
      skillIds,
      containsAll([
        'python',
        'javascript',
        'dart',
        'rust',
        'html',
        'css',
        'flutter',
        'sql',
        'sqlite',
        'supabase',
        'firebase',
        'postgresql',
      ]),
    );

    final tools = portfolioEntryBySlug['tools']!;
    final toolIds = SkillDirectory.groupsForEntry(
      tools,
      PortfolioLanguage.en,
    ).expand((g) => g.items).map((s) => s.id).toList();
    expect(
      toolIds,
      containsAll([
        'vscode',
        'android-studio',
        'zed',
        'git',
        'github',
        'figma',
        'pencil',
        'figcraft',
        'canva',
        'drawio',
        'capcut',
        'claude-code',
        'codex',
        'opencode',
        'hermes-agent',
        'pi-agent',
        'factory-droid',
        'word',
        'excel',
        'powerpoint',
        'google-workspace',
        'trello',
        'notion',
        'zoom',
      ]),
    );
  });

  testWidgets(
    'skills and tools detail pages render clickable brand icon links',
    (tester) async {
      await tester.pumpWidget(const MyApp(initialRoute: '/detail/skills'));
      await tester.pumpAndSettle();

      expect(find.byKey(const ValueKey('skill-links-section')), findsOneWidget);
      expect(find.byKey(const ValueKey('skill-link-python')), findsOneWidget);
      expect(find.byKey(const ValueKey('skill-link-rust')), findsOneWidget);
      expect(find.byKey(const ValueKey('skill-link-flutter')), findsOneWidget);
      expect(
        find.byKey(const ValueKey('skill-link-postgresql')),
        findsOneWidget,
      );
      expect(tester.takeException(), isNull);

      await tester.pumpWidget(
        const MyApp(
          key: ValueKey('app-tools-en'),
          initialRoute: '/detail/tools?lang=en',
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Official links'), findsWidgets);
      expect(find.byKey(const ValueKey('skill-link-vscode')), findsOneWidget);
      expect(find.byKey(const ValueKey('skill-link-pencil')), findsOneWidget);
      expect(
        find.byKey(const ValueKey('skill-link-hermes-agent')),
        findsOneWidget,
      );
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'projects show live web or Figma embeds when available and text-only otherwise',
    (tester) async {
      for (final slug in [
        'varian-canvas',
        'var-lifeos',
        'wryck-porto',
        'warrieck-timer',
        'warrieck-studio',
        'smart-employee-jsc-redesign',
        'sim-online-ui',
      ]) {
        await tester.pumpWidget(
          MyApp(
            key: ValueKey('project-embed-$slug'),
            initialRoute: '/projects/$slug',
          ),
        );
        await tester.pumpAndSettle();
        expect(
          find.text('Pratinjau langsung'),
          findsWidgets,
          reason: '$slug should expose an interactive live preview',
        );
        expect(
          find.byKey(const ValueKey('inline-preview-maximize')),
          findsOneWidget,
          reason: '$slug should provide a maximize button for its live preview',
        );
        final aspectFinder = find.byKey(
          const ValueKey('inline-preview-aspect-16-9'),
        );
        expect(aspectFinder, findsOneWidget, reason: '$slug should be 16:9');
        final size = tester.getSize(aspectFinder);
        expect(
          size.width / size.height,
          closeTo(16 / 9, 0.05),
          reason: '$slug inline preview should preserve 16:9 ratio',
        );
      }

      for (final slug in ['warrieck-timer', 'sim-online-ui']) {
        await tester.pumpWidget(
          MyApp(
            key: ValueKey('project-maximize-$slug'),
            initialRoute: '/projects/$slug',
          ),
        );
        await tester.pumpAndSettle();
        await tester.ensureVisible(
          find.byKey(const ValueKey('inline-preview-maximize')),
        );
        await tester.tap(find.byKey(const ValueKey('inline-preview-maximize')));
        await tester.pumpAndSettle();
        expect(
          find.byType(Dialog),
          findsOneWidget,
          reason: '$slug maximize should open preview dialog',
        );
        expect(
          find.descendant(
            of: find.byType(Dialog),
            matching: find.byType(PlatformLinkPreview),
          ),
          findsOneWidget,
          reason: '$slug maximize dialog should embed preview directly',
        );
        await tester.tap(find.byTooltip('Tutup pratinjau'));
        await tester.pumpAndSettle();
        expect(find.byType(Dialog), findsNothing);
      }

      await tester.pumpWidget(
        const MyApp(
          key: ValueKey('project-varian-live-embed'),
          initialRoute: '/projects/varian-canvas',
        ),
      );
      await tester.pumpAndSettle();
      expect(
        find.byKey(const ValueKey('blocked-website-live-card')),
        findsNothing,
      );
      expect(
        find.byKey(const ValueKey('inline-preview-aspect-16-9')),
        findsOneWidget,
      );

      await tester.pumpWidget(
        const MyApp(
          key: ValueKey('project-focusbro-web-and-video'),
          initialRoute: '/projects/focusbro',
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Pratinjau langsung'), findsWidgets);
      expect(find.text('Pratinjau proyek'), findsWidgets);
      final web16x9Finder = find.byKey(
        const ValueKey('inline-preview-aspect-16-9'),
      );
      expect(web16x9Finder, findsOneWidget);
      expect(
        tester.getSize(web16x9Finder).width /
            tester.getSize(web16x9Finder).height,
        closeTo(16 / 9, 0.05),
      );
      // The Android demo video now lives inside the project gallery
      // (stage + thumbnail strip) instead of a standalone 9:16 frame.
      expect(
        find.byKey(const ValueKey('inline-preview-video-9-16')),
        findsNothing,
      );
      expect(
        find.byKey(const ValueKey('project-gallery-stage')),
        findsOneWidget,
      );
      expect(
        find.byKey(const ValueKey('inline-preview-maximize')),
        findsOneWidget,
      );

      for (final slug in [
        'chemtwist-application-ui',
        'necliv-application',
        'data-warehouse-olap',
        'varian-careers-website',
      ]) {
        await tester.pumpWidget(
          MyApp(
            key: ValueKey('project-plain-$slug'),
            initialRoute: '/projects/$slug',
          ),
        );
        await tester.pumpAndSettle();
        expect(
          find.text('Pratinjau langsung'),
          findsNothing,
          reason: '$slug should not show an embed preview frame',
        );
      }
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'project gallery switches stage via thumbnails and arrow buttons',
    (tester) async {
      tester.view.physicalSize = const Size(1440, 900);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        const MyApp(
          key: ValueKey('project-gallery-warrieck-timer'),
          initialRoute: '/projects/warrieck-timer',
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Pratinjau proyek'), findsWidgets);
      final stageFinder = find.byKey(const ValueKey('project-gallery-stage'));
      await tester.ensureVisible(stageFinder);
      await tester.pumpAndSettle();
      expect(stageFinder, findsOneWidget);
      expect(
        tester.getSize(stageFinder).width / tester.getSize(stageFinder).height,
        closeTo(16 / 9, 0.05),
      );
      expect(find.byKey(const ValueKey('project-gallery-prev')), findsWidgets);
      expect(find.byKey(const ValueKey('project-gallery-next')), findsWidgets);
      // First item is the walkthrough video; its caption shows "1 / 19".
      expect(find.text('1 / 19'), findsOneWidget);
      expect(
        find.byKey(const ValueKey('project-gallery-thumb-0')),
        findsOneWidget,
      );

      // Thumbnail tap switches the stage to a still image.
      await tester.ensureVisible(
        find.byKey(const ValueKey('project-gallery-thumb-2')),
      );
      await tester.tap(find.byKey(const ValueKey('project-gallery-thumb-2')));
      await tester.pumpAndSettle();
      expect(find.text('3 / 19'), findsOneWidget);
      expect(find.textContaining('Sesi siap'), findsWidgets);

      // Inactive thumbnails are dimmed (opacity + grayscale wrapper
      // inside the thumbnail's own subtree).
      final dimmed = find.descendant(
        of: find.byKey(const ValueKey('project-gallery-thumb-0')),
        matching: find.byType(Opacity),
      );
      expect(dimmed, findsWidgets);
      expect(tester.widget<Opacity>(dimmed.first).opacity, lessThan(0.6));
      expect(
        find.descendant(
          of: find.byKey(const ValueKey('project-gallery-thumb-0')),
          matching: find.byType(ColorFiltered),
        ),
        findsWidgets,
      );

      // Prev button moves back; next wraps around at the end.
      await tester.ensureVisible(stageFinder);
      await tester.tap(find.byKey(const ValueKey('project-gallery-prev')));
      await tester.pumpAndSettle();
      expect(find.text('2 / 19'), findsOneWidget);
      expect(find.text('19 / 19'), findsNothing);
      // Scroll the horizontal strip so the last thumbnail gets built.
      for (var attempt = 0; attempt < 6; attempt++) {
        if (find
            .byKey(const ValueKey('project-gallery-thumb-18'))
            .evaluate()
            .isNotEmpty) {
          break;
        }
        await tester.drag(find.byType(ListView).first, const Offset(-600, 0));
        await tester.pumpAndSettle();
      }
      await tester.tap(find.byKey(const ValueKey('project-gallery-thumb-18')));
      await tester.pumpAndSettle();
      expect(find.text('19 / 19'), findsOneWidget);
      await tester.ensureVisible(
        find.byKey(const ValueKey('project-gallery-next')),
      );
      await tester.tap(find.byKey(const ValueKey('project-gallery-next')));
      await tester.pumpAndSettle();
      expect(find.text('1 / 19'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('desktop detail TOC sidebar items use compact vertical spacing', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1440, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      const MyApp(
        key: ValueKey('toc-compact-desktop'),
        initialRoute: '/projects/warrieck-timer',
      ),
    );
    await tester.pumpAndSettle();

    final firstTop = tester
        .getTopLeft(find.byKey(const ValueKey('quiet-toc-live-preview')))
        .dy;
    final secondTop = tester
        .getTopLeft(find.byKey(const ValueKey('quiet-toc-preview')))
        .dy;
    expect(secondTop - firstTop, lessThanOrEqualTo(28));
    expect(tester.takeException(), isNull);
  });
}
