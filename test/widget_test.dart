import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wryck_porto/main.dart';
import 'package:wryck_porto/widgets/neumorphic_controls.dart';
import 'package:wryck_porto/models/portfolio_models.dart';
import 'package:wryck_porto/theme/moru_tokens.dart';

void main() {
  testWidgets('homepage shell fills viewport without a surrounding frame', (
    tester,
  ) async {
    await tester.pumpWidget(const MyApp());
    await tester.pumpAndSettle();

    final viewport = tester.view.physicalSize / tester.view.devicePixelRatio;
    final scrollable = tester.getRect(
      find.byKey(const ValueKey('portfolio-scroll-view')),
    );
    expect(scrollable.left, 0);
    expect(scrollable.top, 0);
    expect(scrollable.width, viewport.width);
    expect(scrollable.height, viewport.height);
    expect(find.byType(Scrollbar), findsNothing);
    expect(find.text('PROFIL PERSONAL  /  2026'), findsOneWidget);
  });

  testWidgets('profile shows the email address as the copy action', (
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

    expect(find.text('m.varianwarrick04@gmail.com'), findsOneWidget);
    expect(find.byKey(const ValueKey('copy-profile-email')), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('copy-profile-email')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));

    expect(copiedText, 'm.varianwarrick04@gmail.com');
    expect(find.text('Email disalin ke clipboard.'), findsOneWidget);
  });

  testWidgets('profile quote bubble rotates quotes automatically', (
    tester,
  ) async {
    await tester.pumpWidget(const MyApp());
    await tester.pumpAndSettle();

    expect(find.byKey(const ValueKey('profile-quote-bubble')), findsOneWidget);
    expect(
      find.text('Langkah kecil hari ini membangun karya besar esok.'),
      findsOneWidget,
    );

    await tester.pump(const Duration(seconds: 8));
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.text('Terus belajar, terus bertumbuh.'), findsOneWidget);
  });

  testWidgets('system theme follows platform brightness and allows overrides', (
    tester,
  ) async {
    tester.platformDispatcher.platformBrightnessTestValue = Brightness.dark;
    await tester.pumpWidget(const MyApp());
    await tester.pumpAndSettle();

    expect(
      Theme.of(
        tester.element(find.text('PROFIL PERSONAL  /  2026')),
      ).brightness,
      Brightness.dark,
    );

    await tester.tap(find.byTooltip('Buka panel samping'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Light'));
    await tester.tap(find.text('Light'));
    await tester.pumpAndSettle();
    expect(
      Theme.of(
        tester.element(find.text('PROFIL PERSONAL  /  2026')),
      ).brightness,
      Brightness.light,
    );

    await tester.ensureVisible(find.text('System'));
    await tester.tap(find.text('System'));
    await tester.pumpAndSettle();
    expect(
      Theme.of(
        tester.element(find.text('PROFIL PERSONAL  /  2026')),
      ).brightness,
      Brightness.dark,
    );

    tester.platformDispatcher.platformBrightnessTestValue = Brightness.light;
    await tester.pumpAndSettle();
    expect(
      Theme.of(
        tester.element(find.text('PROFIL PERSONAL  /  2026')),
      ).brightness,
      Brightness.light,
    );
    tester.platformDispatcher.clearPlatformBrightnessTestValue();
  });

  testWidgets('portfolio theme exposes neumorphic surfaces for both modes', (
    tester,
  ) async {
    await tester.pumpWidget(const MyApp());

    final lightContext = tester.element(find.text('PROFIL PERSONAL  /  2026'));
    final lightTheme = Theme.of(lightContext);
    expect(lightTheme.scaffoldBackgroundColor, const Color(0xffedecef));
    expect(lightTheme.cardTheme.shape, isA<RoundedRectangleBorder>());
    expect(lightTheme.colorScheme.primary, const Color(0xffa82f60));

    await tester.tap(find.byTooltip('Buka panel samping'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Dark'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Dark'));
    await tester.pumpAndSettle();

    final darkContext = tester.element(find.text('PROFIL PERSONAL  /  2026'));
    final darkTheme = Theme.of(darkContext);
    expect(darkTheme.brightness, Brightness.dark);
    expect(darkTheme.scaffoldBackgroundColor, const Color(0xff202024));
    expect(darkTheme.colorScheme.primary, const Color(0xfff1b2ca));
  });

  testWidgets('availability uses Moru success roles', (tester) async {
    await tester.pumpWidget(const MyApp());
    await tester.pumpAndSettle();

    final labelFinder = find.text('TERBUKA KERJA');
    final context = tester.element(labelFinder);
    final success = MoruTokens.colorsFor(Theme.of(context).brightness).success;
    final label = tester.widget<Text>(labelFinder);
    final chipFinder = find
        .ancestor(of: labelFinder, matching: find.byType(Container))
        .first;
    final chip = tester.widget<Container>(chipFinder);
    final decoration = chip.decoration! as BoxDecoration;

    expect(label.style?.color, success.text);
    expect(decoration.color, success.surface);
    expect((decoration.border! as Border).top.color, success.border);
  });

  testWidgets('homepage profile is visible before the skills tab content', (
    tester,
  ) async {
    await tester.pumpWidget(const MyApp());
    await tester.pumpAndSettle();

    expect(find.text('PROFIL PERSONAL  /  2026'), findsOneWidget);
    expect(find.text('Muhammad Varian Warrick'), findsWidgets);
    expect(find.text('Lulusan Sistem Informasi'), findsOneWidget);
    expect(find.text('TERBUKA KERJA'), findsOneWidget);
    expect(find.text('Keahlian'), findsOneWidget);
    expect(find.text('Proyek'), findsWidgets);
    expect(find.text('Tentang'), findsOneWidget);
    expect(find.text('Karier'), findsOneWidget);
    expect(find.byKey(const ValueKey('profile-portrait')), findsOneWidget);
    expect(find.text('Currently Exploring'), findsOneWidget);
    expect(find.text('TOOLS / KUALIFIKASI TAMBAHAN'), findsNothing);
    expect(find.text('Tools'), findsOneWidget);
    expect(find.text('#VSCode'), findsOneWidget);
    expect(find.text('Profil'), findsNothing);
  });
  testWidgets('profile tabs replace page content', (tester) async {
    tester.view.physicalSize = const Size(1440, 1200);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const MyApp());
    await tester.pumpAndSettle();

    final scrollView = find.byKey(const ValueKey('portfolio-scroll-view'));
    final controller = tester
        .widget<SingleChildScrollView>(scrollView)
        .controller!;
    expect(find.text('Currently Exploring'), findsOneWidget);
    expect(find.text('SKILLS, INTEREST, AND OTHER EXPERIENCE'), findsOneWidget);
    expect(find.text('TOOLKIT / KUALIFIKASI TAMBAHAN'), findsOneWidget);
    expect(find.text('PROJECT EXPERIENCE'), findsNothing);

    await tester.tap(find.text('Proyek').last);
    await tester.pumpAndSettle();
    expect(find.text('PROJECT EXPERIENCE'), findsOneWidget);
    expect(find.text('PENDIDIKAN'), findsNothing);
    expect(find.text('Currently Exploring'), findsNothing);
    expect(find.text('TOOLKIT / KUALIFIKASI TAMBAHAN'), findsNothing);

    await tester.tap(find.text('Tentang'));
    await tester.pumpAndSettle();
    expect(find.text('TENTANG / PENDEKATAN'), findsOneWidget);
    expect(find.text('PENDIDIKAN'), findsOneWidget);
    expect(find.text('SKILLS, INTEREST, AND OTHER EXPERIENCE'), findsNothing);
    expect(find.text('TOOLKIT / KUALIFIKASI TAMBAHAN'), findsNothing);

    await tester.tap(find.text('Karier'));
    await tester.pumpAndSettle();
    expect(find.text('INTERNSHIP EXPERIENCE'), findsOneWidget);
    expect(find.text('VOLUNTEERING EXPERIENCE'), findsOneWidget);
    expect(find.text('TENTANG / PENDEKATAN'), findsNothing);

    await tester.tap(find.text('Keahlian'));
    await tester.pumpAndSettle();
    expect(find.text('Currently Exploring'), findsOneWidget);
    expect(find.text('TOOLKIT / KUALIFIKASI TAMBAHAN'), findsOneWidget);
    expect(find.text('PENDIDIKAN'), findsNothing);
    expect(find.text('INTERNSHIP EXPERIENCE'), findsNothing);
    expect(controller.offset, 0);
  });

  testWidgets('changing profile tab resets the shared scroll view', (
    tester,
  ) async {
    await tester.pumpWidget(const MyApp());
    await tester.pumpAndSettle();

    final scrollView = find.byKey(const ValueKey('portfolio-scroll-view'));
    final controller = tester
        .widget<SingleChildScrollView>(scrollView)
        .controller!;
    controller.jumpTo(300);
    await tester.pumpAndSettle();
    expect(controller.offset, greaterThan(0));

    await tester.tap(find.byTooltip('Buka panel samping'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Featured').last);
    await tester.tap(find.text('Featured').last);
    await tester.pumpAndSettle();

    expect(controller.offset, 0);
    expect(find.text('PROJECT EXPERIENCE'), findsOneWidget);
    expect(find.text('PENDIDIKAN'), findsNothing);
    expect(find.text('Currently Exploring'), findsNothing);
    expect(find.text('Keahlian'), findsWidgets);

    await tester.ensureVisible(find.text('Keahlian').last);
    await tester.tap(find.text('Keahlian').last);
    await tester.pumpAndSettle();
    expect(controller.offset, 0);
    expect(find.text('Currently Exploring'), findsOneWidget);
    expect(find.text('TOOLKIT / KUALIFIKASI TAMBAHAN'), findsOneWidget);
    expect(find.text('PROJECT EXPERIENCE'), findsNothing);
  });

  testWidgets('homepage renders the social profile and tab-specific content', (
    tester,
  ) async {
    await tester.pumpWidget(const MyApp());
    await tester.pumpAndSettle();

    expect(find.text('PROFIL PERSONAL  /  2026'), findsOneWidget);
    expect(find.text('Muhammad Varian Warrick'), findsWidgets);
    expect(find.text('TERBUKA KERJA'), findsOneWidget);
    expect(find.text('Keahlian'), findsOneWidget);
    expect(find.byKey(const ValueKey('profile-portrait')), findsOneWidget);
    expect(find.text('Currently Exploring'), findsOneWidget);
    expect(find.text('TOOLKIT / KUALIFIKASI TAMBAHAN'), findsOneWidget);
    expect(find.text('PROJECT EXPERIENCE'), findsNothing);

    await tester.ensureVisible(find.text('Proyek').last);
    await tester.tap(find.text('Proyek').last);
    await tester.pumpAndSettle();
    expect(find.text('PROJECT EXPERIENCE'), findsOneWidget);
    expect(find.text('PENDIDIKAN'), findsNothing);
    expect(find.text('Currently Exploring'), findsNothing);

    await tester.ensureVisible(find.text('Tentang'));
    await tester.tap(find.text('Tentang'));
    await tester.pumpAndSettle();
    expect(find.text('TENTANG / PENDEKATAN'), findsOneWidget);
    expect(find.text('PENDIDIKAN'), findsOneWidget);
    expect(find.text('PROJECT EXPERIENCE'), findsNothing);
    expect(find.text('TOOLKIT / KUALIFIKASI TAMBAHAN'), findsNothing);

    await tester.ensureVisible(find.text('Karier'));
    await tester.tap(find.text('Karier'));
    await tester.pumpAndSettle();
    expect(find.text('INTERNSHIP EXPERIENCE'), findsOneWidget);
    expect(find.text('VOLUNTEERING EXPERIENCE'), findsOneWidget);
    expect(find.text('PENDIDIKAN'), findsNothing);
  });

  testWidgets('project items open a full detail page and can go back', (
    tester,
  ) async {
    await tester.pumpWidget(const MyApp());

    await tester.pumpAndSettle(const Duration(milliseconds: 500));
    await tester.ensureVisible(find.text('Proyek').last);
    await tester.tap(find.text('Proyek').last);
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Necliv Application').first);
    await tester.tap(find.text('Necliv Application').first);
    await tester.pumpAndSettle();

    expect(find.text('Detail Proyek'), findsOneWidget);
    expect(find.text('Necliv Application'), findsWidgets);
    expect(find.textContaining('FlutterFlow'), findsWidgets);

    await tester.tap(find.byIcon(Icons.arrow_back));
    await tester.pumpAndSettle();

    expect(find.text('Necliv Application'), findsWidgets);
    expect(find.text('PROJECT EXPERIENCE'), findsOneWidget);
  });

  testWidgets('unknown detail route shows a not found state', (tester) async {
    await tester.pumpWidget(const MyApp(initialRoute: '/detail/tidak-ada'));

    expect(find.text('Konten tidak ditemukan'), findsOneWidget);
    expect(find.textContaining('tidak-ada'), findsOneWidget);
  });

  testWidgets('opening panel blends into the page without a frame or shadow', (
    tester,
  ) async {
    await tester.pumpWidget(const MyApp());
    await tester.tap(find.byTooltip('Buka panel samping'));
    await tester.pumpAndSettle();

    final panel = tester.widget<Container>(
      find
          .ancestor(
            of: find.text('Daftar isi & tools'),
            matching: find.byType(Container),
          )
          .first,
    );
    final decoration = panel.decoration! as BoxDecoration;
    expect(
      decoration.color,
      Theme.of(
        tester.element(find.byKey(const ValueKey('portfolio-scroll-view'))),
      ).scaffoldBackgroundColor,
    );
    expect(decoration.boxShadow, isNull);
    expect(decoration.borderRadius, isNull);
  });

  testWidgets('homepage exposes portfolio polish controls', (tester) async {
    await tester.pumpWidget(const MyApp());

    expect(find.text('Currently Exploring'), findsOneWidget);
    expect(find.byTooltip('Buka panel samping'), findsOneWidget);
    await tester.ensureVisible(find.text('Proyek').last);
    await tester.tap(find.text('Proyek').last);
    await tester.pumpAndSettle();
    expect(find.text('Featured Projects'), findsOneWidget);
    await tester.tap(find.byTooltip('Buka panel samping'));
    await tester.pumpAndSettle();
    expect(find.text('Search'), findsOneWidget);
    expect(
      tester.getCenter(find.text('Navigasi')).dx,
      greaterThan(
        tester.view.physicalSize.width / tester.view.devicePixelRatio / 2,
      ),
    );
    expect(find.text('UI/UX'), findsWidgets);
    expect(find.text('Data'), findsWidgets);
    expect(find.text('ID'), findsWidgets);
    expect(find.text('EN'), findsWidgets);
    expect(find.text('Light'), findsOneWidget);
    expect(find.text('Dark'), findsOneWidget);
    expect(find.text('Edit Panel'), findsOneWidget);
    expect(find.text('Copy Email'), findsOneWidget);
    expect(find.text('LinkedIn'), findsWidgets);
    expect(find.text('Contact'), findsWidgets);
    expect(find.text('CV / PDF'), findsOneWidget);
  });

  testWidgets('search and category filter narrow visible projects', (
    tester,
  ) async {
    await tester.pumpWidget(const MyApp());

    await tester.ensureVisible(find.text('Proyek').last);
    await tester.tap(find.text('Proyek').last);
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Buka panel samping'));
    await tester.pumpAndSettle();
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'warehouse');
    await tester.pumpAndSettle();

    expect(find.text('Project Data Warehouse and OLAP'), findsWidgets);
    expect(find.text('Necliv Application'), findsNothing);

    await tester.enterText(find.byType(TextField), '');
    final dataFilter = find.widgetWithText(NeumorphicChoice, 'Data');
    await tester.ensureVisible(dataFilter);
    await tester.pumpAndSettle();
    await tester.tap(dataFilter);
    await tester.pumpAndSettle();

    expect(find.text('Project Data Warehouse and OLAP'), findsWidgets);
    expect(find.text('ChemTwist Application UI'), findsNothing);
  });

  testWidgets('English toggle swaps visible portfolio copy', (tester) async {
    tester.view.physicalSize = const Size(1440, 1200);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(const MyApp());

    final englishToggle = find
        .descendant(
          of: find.byType(SegmentedButton<PortfolioLanguage>).first,
          matching: find.text('EN'),
        )
        .first;
    await tester.tap(englishToggle);
    await tester.pumpAndSettle();
    await tester.tap(find.text('About'));
    await tester.pumpAndSettle();

    expect(
      find.textContaining('Bachelor of Information Systems graduate'),
      findsOneWidget,
    );
    expect(find.text('EDUCATION'), findsOneWidget);
  });

  testWidgets('language toggle updates profile cover and metric labels', (
    tester,
  ) async {
    await tester.pumpWidget(const MyApp());
    await tester.tap(find.text('EN'));
    await tester.pumpAndSettle();

    expect(find.text('PERSONAL PROFILE  /  2026'), findsOneWidget);
    expect(find.text('OPEN TO WORK'), findsOneWidget);
    expect(find.text('Projects'), findsOneWidget);
  });

  testWidgets('project route supports readable project deep links', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MyApp(initialRoute: '/projects/necliv-application'),
    );

    expect(find.text('Detail Proyek'), findsOneWidget);
    expect(find.text('Necliv Application'), findsWidgets);
  });

  testWidgets('admin route shows email login and editable CV fields', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1199, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const MyApp(initialRoute: '/admin'));

    expect(find.text('Edit Panel'), findsOneWidget);
    expect(find.text('Email'), findsOneWidget);
    expect(find.text('Password'), findsOneWidget);
    expect(find.text('Masuk dengan Email'), findsOneWidget);

    await tester.enterText(
      find.widgetWithText(TextField, 'Email'),
      'admin@example.com',
    );
    await tester.enterText(
      find.widgetWithText(TextField, 'Password'),
      'password',
    );
    await tester.tap(find.text('Masuk dengan Email'));
    await tester.pumpAndSettle();

    expect(find.text('Live Preview'), findsNothing);
    tester.view.physicalSize = const Size(1200, 900);
    await tester.pump();
    expect(find.text('Live Preview'), findsOneWidget);
    expect(tester.takeException(), isNull);

    expect(find.text('Halaman Porto'), findsOneWidget);
    expect(find.text('Detail Entry'), findsOneWidget);
    expect(find.text('Kontak'), findsOneWidget);
    expect(find.text('Daftar Isi & Judul Section'), findsOneWidget);
    expect(find.text('Hero / Profil Homepage'), findsOneWidget);
    expect(find.text('Judul section / daftar isi (ID)'), findsOneWidget);
    expect(
      find.text('Currently Exploring (satu item per baris)'),
      findsOneWidget,
    );
    expect(
      find.text('Featured Project Slugs (satu slug per baris)'),
      findsOneWidget,
    );
    expect(find.text('Simpan Judul Draft'), findsOneWidget);
    expect(find.text('Simpan Halaman Draft'), findsWidgets);

    await tester.tap(find.text('Kontak'));
    await tester.pumpAndSettle();

    expect(find.text('Kontak & Action Links'), findsOneWidget);
    expect(find.text('Simpan Kontak Draft'), findsWidgets);

    await tester.tap(find.text('Detail Entry'));
    await tester.pumpAndSettle();

    expect(find.text('Simpan Draft'), findsOneWidget);
    expect(find.text('OVERVIEW / DETAIL PARAGRAPHS'), findsOneWidget);
  });
}
