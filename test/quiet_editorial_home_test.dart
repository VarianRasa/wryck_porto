import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wryck_porto/controllers/portfolio_controller.dart';
import 'package:wryck_porto/main.dart';
import 'package:wryck_porto/theme/quiet_editorial_theme.dart';
import 'package:wryck_porto/widgets/editorial/jakarta_realtime_footer.dart';
import 'package:wryck_porto/widgets/editorial/quiet_editorial_home.dart';

void main() {
  testWidgets('home shows the identity and compact project index', (
    tester,
  ) async {
    await tester.pumpWidget(const MyApp());
    await tester.pumpAndSettle();

    expect(find.byKey(const ValueKey('quiet-editorial-home')), findsOneWidget);
    expect(
      find.byKey(const ValueKey('quiet-editorial-identity-name')),
      findsOneWidget,
    );
    expect(find.text('Muhammad Varian Warrick'), findsOneWidget);
    expect(
      find.textContaining(
        'Lulusan Sistem Informasi Fakultas Ilmu Komputer UPN Veteran Jakarta',
      ),
      findsOneWidget,
    );
    expect(
      find.byKey(const ValueKey('quiet-project-row-necliv-application')),
      findsOneWidget,
    );
    expect(find.text('Selected work'), findsOneWidget);
    expect(find.textContaining('2026'), findsWidgets);
    expect(find.text('2024–25'), findsOneWidget);
    expect(find.text('2023'), findsWidgets);
    expect(find.text('2022'), findsWidgets);
    expect(
      find.byKey(const ValueKey('quiet-project-year-wryck-porto')),
      findsOneWidget,
    );
    expect(
      find.byKey(const ValueKey('quiet-background-index-heading')),
      findsOneWidget,
    );
    expect(
      find.byKey(
        const ValueKey('quiet-background-row-jakarta-smart-city-internship'),
      ),
      findsOneWidget,
    );
    expect(
      find.byKey(const ValueKey('quiet-currently-exploring')),
      findsOneWidget,
    );
    expect(find.byKey(const ValueKey('portrait-stage')), findsNothing);
  });

  testWidgets('project search and category filter narrow the index', (
    tester,
  ) async {
    await tester.pumpWidget(const MyApp());
    await tester.pumpAndSettle();

    final search = find.byKey(const ValueKey('editorial-project-search'));
    await tester.enterText(search, 'warehouse');
    await tester.pumpAndSettle();
    expect(find.text('Project Data Warehouse and OLAP'), findsOneWidget);
    expect(find.text('Necliv Application'), findsNothing);

    await tester.enterText(search, '');
    await tester.pumpAndSettle();
    final filter = find.byKey(const ValueKey('editorial-project-filter'));
    await tester.ensureVisible(filter);
    await tester.pumpAndSettle();
    await tester.tap(filter);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Data').last);
    await tester.pumpAndSettle();
    expect(find.text('Project Data Warehouse and OLAP'), findsOneWidget);
    expect(find.text('ChemTwist Application UI'), findsNothing);
  });

  testWidgets('reset restores all projects in both the list and filter', (
    tester,
  ) async {
    await tester.pumpWidget(const MyApp());
    await tester.pumpAndSettle();

    final filter = find.byKey(const ValueKey('editorial-project-filter'));
    await tester.ensureVisible(filter);
    await tester.pumpAndSettle();
    await tester.tap(filter);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Data').last);
    await tester.pumpAndSettle();
    expect(find.text('Project Data Warehouse and OLAP'), findsOneWidget);
    expect(find.text('Necliv Application'), findsNothing);
    expect(
      find.descendant(of: filter, matching: find.text('Data')),
      findsOneWidget,
    );

    await tester.enterText(
      find.byKey(const ValueKey('editorial-project-search')),
      'no-matching-project',
    );
    await tester.pumpAndSettle();
    expect(find.textContaining('Tidak ada proyek'), findsOneWidget);

    final reset = find.byKey(const ValueKey('editorial-filter-reset'));
    await tester.ensureVisible(reset);
    await tester.pumpAndSettle();
    await tester.tap(reset);
    await tester.pumpAndSettle();

    expect(find.text('Necliv Application'), findsOneWidget);
    expect(
      find.descendant(of: filter, matching: find.text('Semua proyek')),
      findsOneWidget,
    );
  });

  testWidgets('project index opens the readable detail route and returns', (
    tester,
  ) async {
    await tester.pumpWidget(const MyApp());
    await tester.pumpAndSettle();
    final project = find.byKey(
      const ValueKey('quiet-project-row-necliv-application'),
    );
    await tester.ensureVisible(project);
    await tester.pumpAndSettle();
    await tester.tap(project);
    await tester.pumpAndSettle();

    expect(find.text('Necliv Application'), findsWidgets);
    expect(find.text('Detail Proyek'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('quiet-detail-back')));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('quiet-editorial-home')), findsOneWidget);
  });

  testWidgets('background index keeps education and experience navigable', (
    tester,
  ) async {
    await tester.pumpWidget(const MyApp());
    await tester.pumpAndSettle();
    final education = find.byKey(
      const ValueKey('quiet-background-row-upnvj-information-system'),
    );
    await tester.ensureVisible(education);
    await tester.pumpAndSettle();
    await tester.tap(education);
    await tester.pumpAndSettle();

    expect(
      find.text('Universitas Pembangunan Nasional Veteran Jakarta'),
      findsOneWidget,
    );
    expect(find.textContaining('GPA: 3.89/4.00'), findsWidgets);
  });

  testWidgets('language and theme controls update the public presentation', (
    tester,
  ) async {
    await tester.pumpWidget(const MyApp());
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const ValueKey('quiet-language-en')));
    await tester.pumpAndSettle();
    expect(
      find.textContaining(
        'Information Systems graduate from the Faculty of Computer Science',
      ),
      findsOneWidget,
    );

    final home = find.byKey(const ValueKey('quiet-editorial-home'));
    expect(
      Theme.of(tester.element(home)).extension<QuietEditorialTokens>()!.canvas,
      QuietEditorialTokens.light.canvas,
    );
    await tester.tap(find.byKey(const ValueKey('quiet-theme-menu')));
    await tester.pumpAndSettle();
    expect(find.byType(PopupMenuItem<ThemeMode>), findsNothing);
    expect(
      Theme.of(tester.element(home)).extension<QuietEditorialTokens>()!.canvas,
      QuietEditorialTokens.dark.canvas,
    );
    await tester.tap(find.byKey(const ValueKey('quiet-theme-menu')));
    await tester.pumpAndSettle();
    expect(
      Theme.of(tester.element(home)).extension<QuietEditorialTokens>()!.canvas,
      QuietEditorialTokens.light.canvas,
    );
  });

  testWidgets('email copy and CV preview actions remain available', (
    tester,
  ) async {
    String? copiedText;
    final messenger =
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    messenger.setMockMethodCallHandler(SystemChannels.platform, (call) async {
      if (call.method == 'Clipboard.setData') {
        copiedText = (call.arguments as Map)['text'] as String?;
      }
      return null;
    });
    addTearDown(
      () => messenger.setMockMethodCallHandler(SystemChannels.platform, null),
    );

    await tester.pumpWidget(const MyApp());
    await tester.pumpAndSettle();

    final copyEmail = find.byKey(const ValueKey('quiet-contact-copy-email'));
    await tester.ensureVisible(copyEmail);
    await tester.pumpAndSettle();
    await tester.tap(copyEmail);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));
    expect(copiedText, 'm.varianwarrick04@gmail.com');

    final cvAction = find.byKey(const ValueKey('quiet-contact-cv'));
    await tester.ensureVisible(cvAction);
    await tester.pumpAndSettle();
    await tester.tap(cvAction);
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('quiet-contact-cv')), findsOneWidget);
    await tester.tap(find.byTooltip('Tutup pratinjau'));
    await tester.pumpAndSettle();
  });

  testWidgets('phone action follows the configured contact action', (
    tester,
  ) async {
    final controller = PortfolioController();
    final searchController = TextEditingController();
    final projectIndexKey = GlobalKey();
    final activeProjectSlug = ValueNotifier<String?>(null);
    final experienceSectionKey = GlobalKey();
    final educationSectionKey = GlobalKey();
    final skillsSectionKey = GlobalKey();
    addTearDown(controller.dispose);
    addTearDown(searchController.dispose);
    addTearDown(activeProjectSlug.dispose);

    await tester.pumpWidget(
      MaterialApp(
        theme: QuietEditorialTheme.build(Brightness.light),
        home: AnimatedBuilder(
          animation: controller,
          builder: (context, _) => QuietEditorialHome(
            controller: controller,
            searchController: searchController,
            projectIndexKey: projectIndexKey,
            activeProjectSlug: activeProjectSlug,
            experienceSectionKey: experienceSectionKey,
            educationSectionKey: educationSectionKey,
            skillsSectionKey: skillsSectionKey,
            onNavigateToSection: (_) {},
            onOpenProjects: () {},
            headline: 'Headline',
            summary: 'Summary',
            onOpenCv: () {},
            onContact: () {},
            onCopyEmail: () {},
            onOpenLinkedIn: () {},
            onViewProfile: () {},
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    final phoneAction = controller.contactActions.firstWhere(
      (action) => action.label == 'Telepon',
    );
    final phoneText = find.text(phoneAction.value);
    await tester.ensureVisible(phoneText);
    await tester.pumpAndSettle();
    expect(
      find.descendant(
        of: find.byKey(const ValueKey('quiet-contact-phone-actions')),
        matching: phoneText,
      ),
      findsOneWidget,
    );
    final defaultPhoneLink = find.ancestor(
      of: phoneText,
      matching: find.byWidgetPredicate(
        (widget) => widget is Semantics && widget.properties.link == true,
      ),
    );
    expect(defaultPhoneLink, findsOneWidget);
    expect(tester.widget<Semantics>(defaultPhoneLink).properties.link, isTrue);

    const updatedPhone = '+62 812-3456-7890';
    final updatedActions = controller.contactActions
        .map(
          (action) => action.label == phoneAction.label
              ? action.copyWith(
                  value: updatedPhone,
                  uri: Uri.parse('https://wa.me/6281234567890'),
                )
              : action,
        )
        .toList();
    await controller.saveContactActions(updatedActions);
    await tester.pumpAndSettle();

    expect(
      find.descendant(
        of: find.byKey(const ValueKey('quiet-contact-phone-actions')),
        matching: find.text(updatedPhone),
      ),
      findsOneWidget,
    );
  });

  testWidgets('home reflows at narrow width and 200 percent text scale', (
    tester,
  ) async {
    const viewport = Size(320, 568);
    tester.view.physicalSize = viewport;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      MediaQuery(
        data: const MediaQueryData(
          size: viewport,
          textScaler: TextScaler.linear(2),
        ),
        child: const MyApp(),
      ),
    );
    await tester.pumpAndSettle();

    final page = tester.getRect(
      find.byKey(const ValueKey('quiet-editorial-content')),
    );
    expect(page.left, greaterThanOrEqualTo(0));
    expect(page.right, lessThanOrEqualTo(viewport.width));
    expect(tester.takeException(), isNull);
  });

  testWidgets('header doodle walks left and right and stops on reduced motion', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: QuietEditorialTheme.build(Brightness.light),
        home: const Scaffold(
          body: SizedBox(
            width: 550,
            child: HairlineDoodleWalker(isEnglish: true, continuousWalk: true),
          ),
        ),
      ),
    );
    await tester.pump();
    final startX = tester.getTopLeft(
      find.byKey(const ValueKey('quiet-doodle-figure')),
    ).dx;

    // Advance halfway across the 14s pass (~7s) -> figure walks left.
    await tester.pump(const Duration(seconds: 7));
    final midX = tester.getTopLeft(
      find.byKey(const ValueKey('quiet-doodle-figure')),
    ).dx;
    expect(midX, lessThan(startX - 100));

    // Finish the leftward leg (~7s more) and step into the reverse pass (~6s).
    await tester.pump(const Duration(seconds: 7));
    final leftTurnX = tester.getTopLeft(
      find.byKey(const ValueKey('quiet-doodle-figure')),
    ).dx;
    expect(leftTurnX, lessThan(midX - 100));

    await tester.pump(const Duration(seconds: 6));
    final returnX = tester.getTopLeft(
      find.byKey(const ValueKey('quiet-doodle-figure')),
    ).dx;
    expect(returnX, greaterThan(leftTurnX + 100));

    // Clicking the figure pauses at the current spot and resumes without jumping.
    await tester.tap(find.byKey(const ValueKey('quiet-doodle-figure')));
    await tester.pump();
    final pausedX = tester.getTopLeft(
      find.byKey(const ValueKey('quiet-doodle-figure')),
    ).dx;
    await tester.pump(const Duration(seconds: 3));
    expect(
      tester.getTopLeft(find.byKey(const ValueKey('quiet-doodle-figure'))).dx,
      pausedX,
    );
    await tester.tap(find.byKey(const ValueKey('quiet-doodle-figure')));
    await tester.pump();
    await tester.pump(const Duration(seconds: 3));
    final resumedX = tester.getTopLeft(
      find.byKey(const ValueKey('quiet-doodle-figure')),
    ).dx;
    expect(resumedX, greaterThan(pausedX + 50));

    // Reduced motion parks the figure at the right edge without moving.
    await tester.pumpWidget(
      MediaQuery(
        data: const MediaQueryData(disableAnimations: true),
        child: MaterialApp(
          theme: QuietEditorialTheme.build(Brightness.light),
          home: const Scaffold(
            body: SizedBox(
              width: 550,
              child: HairlineDoodleWalker(
                isEnglish: true,
                continuousWalk: true,
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pump();
    final reducedStart = tester.getTopLeft(
      find.byKey(const ValueKey('quiet-doodle-figure')),
    ).dx;
    await tester.pump(const Duration(seconds: 4));
    final reducedLater = tester.getTopLeft(
      find.byKey(const ValueKey('quiet-doodle-figure')),
    ).dx;
    expect(reducedLater, reducedStart);
  });
}
