import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wryck_porto/main.dart';
import 'package:wryck_porto/models/portfolio_models.dart';
import 'package:wryck_porto/theme/quiet_editorial_theme.dart';
import 'package:wryck_porto/widgets/entry_detail_view.dart';
import 'package:wryck_porto/widgets/neumorphic_controls.dart';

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

  testWidgets('certification detail previews BNSP and IBM Drive sources', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MyApp(initialRoute: '/detail/certification'),
    );
    await tester.pumpAndSettle();

    expect(find.text('Pratinjau langsung'), findsWidgets);
    expect(find.text('BNSP — Junior Web Programmer'), findsWidgets);
    expect(find.text('IBM — SkillsBuild & Granite'), findsWidgets);
    expect(
      find.byKey(const ValueKey('inline-preview-open-original')),
      findsOneWidget,
    );

    final ibmTab = find.byKey(
      const ValueKey(
        'inline-preview-document:https://drive.google.com/drive/folders/1DKGN-rEFUwcynGI3diiBG0pEBD_D5x9H?usp=sharing:IBM — SkillsBuild & Granite',
      ),
    );
    await tester.ensureVisible(ibmTab);
    await tester.pumpAndSettle();
    await tester.tap(ibmTab);
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });
}
