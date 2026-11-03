import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wryck_porto/data/portfolio_content.dart' show profileSummary;
import 'package:wryck_porto/main.dart';
import 'package:wryck_porto/theme/editorial_theme.dart';

void main() {
  testWidgets('homepage scroll content fills viewport without an outer frame', (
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
    expect(scrollable.bottom, viewport.height);
    expect(find.byType(Scrollbar), findsNothing);
    expect(find.byKey(const ValueKey('editorial-home')), findsOneWidget);
  });

  testWidgets('profile email remains available as a copy action', (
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
    final copyAction = find.descendant(
      of: find.byKey(const ValueKey('editorial-section-contact')),
      matching: find.text('Salin email'),
    );
    await tester.ensureVisible(copyAction);
    await tester.tap(copyAction);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));

    expect(copiedText, 'm.varianwarrick04@gmail.com');
    expect(find.text('Email disalin ke clipboard.'), findsOneWidget);
  });

  testWidgets('profile quote rotates in the About section', (tester) async {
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
    addTearDown(tester.platformDispatcher.clearPlatformBrightnessTestValue);
    await tester.pumpWidget(const MyApp());
    await tester.pumpAndSettle();

    final home = find.byKey(const ValueKey('editorial-home'));
    expect(Theme.of(tester.element(home)).brightness, Brightness.dark);
    await tester.tap(find.byKey(const ValueKey('editorial-menu')));
    await tester.pumpAndSettle();
    final lightOption = find.text('Light');
    await tester.ensureVisible(lightOption);
    await tester.tap(lightOption);
    await tester.pumpAndSettle();
    expect(Theme.of(tester.element(home)).brightness, Brightness.light);

    final systemOption = find.text('System');
    await tester.ensureVisible(systemOption);
    await tester.tap(systemOption);
    await tester.pumpAndSettle();
    expect(Theme.of(tester.element(home)).brightness, Brightness.dark);
    tester.platformDispatcher.platformBrightnessTestValue = Brightness.light;
    await tester.pumpAndSettle();
    expect(Theme.of(tester.element(home)).brightness, Brightness.light);
  });

  testWidgets('editorial theme uses its approved tokens in both modes', (
    tester,
  ) async {
    await tester.pumpWidget(const MyApp());
    await tester.pumpAndSettle();
    final home = find.byKey(const ValueKey('editorial-home'));

    var theme = Theme.of(tester.element(home));
    expect(theme.extension<EditorialStyle>()!.paper, const Color(0xfff4f4ed));
    expect(theme.extension<EditorialStyle>()!.ink, const Color(0xff111112));
    expect(theme.extension<EditorialStyle>()!.accent, const Color(0xff386b00));
    expect(
      theme.extension<EditorialStyle>()!.secondaryAccent,
      const Color(0xffd2ff00),
    );
    expect(theme.textTheme.bodyLarge?.fontFamily, 'Mona Sans');
    expect(theme.textTheme.displayMedium?.fontFamily, 'Mona Sans');

    await tester.tap(find.byKey(const ValueKey('editorial-menu')));
    await tester.pumpAndSettle();
    final darkOption = find.text('Dark');
    await tester.ensureVisible(darkOption);
    await tester.tap(darkOption);
    await tester.pumpAndSettle();
    theme = Theme.of(tester.element(home));
    expect(theme.extension<EditorialStyle>()!.paper, const Color(0xff111112));
    expect(theme.extension<EditorialStyle>()!.ink, const Color(0xfff4f4ed));
    expect(theme.extension<EditorialStyle>()!.accent, const Color(0xffb2c73a));
    expect(
      theme.extension<EditorialStyle>()!.secondaryAccent,
      const Color(0xffd2ff00),
    );
  });

  testWidgets('availability label keeps a visible editorial accent', (
    tester,
  ) async {
    await tester.pumpWidget(const MyApp());
    await tester.pumpAndSettle();
    final labelFinder = find.text('TERBUKA KERJA');
    await tester.ensureVisible(labelFinder);
    final theme = Theme.of(tester.element(labelFinder));
    final label = tester.widget<Text>(labelFinder);

    expect(label.style?.color, theme.colorScheme.secondary);
  });

  testWidgets('single page uses active profile data across sections', (
    tester,
  ) async {
    await tester.pumpWidget(const MyApp());
    await tester.pumpAndSettle();

    expect(
      find.bySemanticsLabel(RegExp('Muhammad Varian Warrick')),
      findsOneWidget,
    );
    expect(find.text('VARIAN'), findsNothing);
    expect(
      find.descendant(
        of: find.byKey(const ValueKey('editorial-section-home')),
        matching: find.text('Warrick'),
      ),
      findsOneWidget,
    );
    expect(find.text('Lulusan Sistem Informasi'), findsNWidgets(2));
    expect(find.text(profileSummary), findsNWidgets(2));
    expect(find.text('TERBUKA KERJA'), findsOneWidget);
    expect(find.byKey(const ValueKey('portrait-stage')), findsOneWidget);
    expect(find.text('Currently Exploring'), findsOneWidget);
    expect(find.text('TOOLKIT / KUALIFIKASI TAMBAHAN'), findsOneWidget);
    expect(
      find.byKey(const ValueKey('editorial-section-projects')),
      findsOneWidget,
    );
    expect(
      find.byKey(const ValueKey('editorial-section-about')),
      findsOneWidget,
    );
    expect(
      find.byKey(const ValueKey('editorial-section-career')),
      findsOneWidget,
    );
  });

  testWidgets('editorial sections remain mounted in the shared scroll page', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1440, 1200);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(const MyApp());
    await tester.pumpAndSettle();

    expect(find.text('KARYA PILIHAN'), findsOneWidget);
    expect(find.text('Currently Exploring'), findsOneWidget);
    expect(find.text('TENTANG'), findsOneWidget);
    expect(find.text('PENDIDIKAN'), findsOneWidget);
    expect(find.byKey(const ValueKey('profile-quote-bubble')), findsOneWidget);
    expect(find.text('INTERNSHIP EXPERIENCE'), findsOneWidget);
    expect(find.text('VOLUNTEERING EXPERIENCE'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('editorial-menu')));
    await tester.pumpAndSettle();
    expect(
      find.byKey(const ValueKey('editorial-navigation-projects')),
      findsOneWidget,
    );
    expect(
      find.byKey(const ValueKey('editorial-navigation-about')),
      findsOneWidget,
    );
    expect(
      find.byKey(const ValueKey('editorial-navigation-career')),
      findsOneWidget,
    );
  });

  testWidgets('menu navigation scrolls the shared editorial page', (
    tester,
  ) async {
    await tester.pumpWidget(const MyApp());
    await tester.pumpAndSettle();

    final scrollView = tester.widget<SingleChildScrollView>(
      find.byKey(const ValueKey('portfolio-scroll-view')),
    );
    final controller = scrollView.controller!;
    controller.jumpTo(300);
    await tester.pumpAndSettle();
    expect(controller.offset, greaterThan(0));
    controller.jumpTo(0);
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const ValueKey('editorial-menu')));
    await tester.pumpAndSettle();
    final projects = find.byKey(
      const ValueKey('editorial-navigation-projects'),
    );
    await tester.ensureVisible(projects);
    await tester.tap(projects);
    await tester.pumpAndSettle();
    await tester.tap(projects);
    await tester.pumpAndSettle();
    expect(controller.offset, greaterThan(0));
    expect(find.text('KARYA PILIHAN'), findsOneWidget);
  });

  testWidgets('featured work links into the full project collection', (
    tester,
  ) async {
    await tester.pumpWidget(const MyApp());
    await tester.pumpAndSettle();

    expect(find.byKey(const ValueKey('editorial-hero')), findsOneWidget);
    expect(find.byKey(const ValueKey('profile-quote-bubble')), findsOneWidget);
    final allProjects = find.text('Lihat semua proyek');
    await tester.ensureVisible(allProjects);
    await tester.tap(allProjects);
    await tester.pumpAndSettle();
    expect(
      find.byKey(const ValueKey('editorial-section-projects')),
      findsOneWidget,
    );
    expect(find.text('KARYA PILIHAN'), findsOneWidget);
  });

  testWidgets('project items open a full detail page and can go back', (
    tester,
  ) async {
    await tester.pumpWidget(const MyApp());
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('editorial-menu')));
    await tester.pumpAndSettle();
    final projects = find.byKey(
      const ValueKey('editorial-navigation-projects'),
    );
    await tester.ensureVisible(projects);
    await tester.tap(projects);
    await tester.pumpAndSettle();
    await tester.tap(projects);
    await tester.pumpAndSettle();
    final project = find.text('Necliv Application').first;
    await tester.ensureVisible(project);
    await tester.tap(project);
    await tester.pumpAndSettle();

    expect(find.text('Detail Proyek'), findsOneWidget);
    expect(find.text('Necliv Application'), findsWidgets);
    expect(find.textContaining('FlutterFlow'), findsWidgets);

    await tester.tap(find.byIcon(Icons.arrow_back));
    await tester.pumpAndSettle();
    expect(find.text('Necliv Application'), findsWidgets);
    expect(find.text('KARYA PILIHAN'), findsOneWidget);
  });

  testWidgets('unknown detail route shows a not found state', (tester) async {
    await tester.pumpWidget(const MyApp(initialRoute: '/detail/tidak-ada'));

    expect(find.text('Konten tidak ditemukan'), findsOneWidget);
    expect(find.textContaining('tidak-ada'), findsOneWidget);
  });

  testWidgets('editorial menu exposes navigation without legacy panel chrome', (
    tester,
  ) async {
    await tester.pumpWidget(const MyApp());
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('editorial-menu')));
    await tester.pumpAndSettle();

    expect(find.text('NAVIGASI'), findsOneWidget);
    expect(find.text('Beranda'), findsWidgets);
    expect(find.text('Keahlian'), findsWidgets);
    expect(
      find.byKey(const ValueKey('editorial-project-search')),
      findsOneWidget,
    );
    expect(
      find.byKey(const ValueKey('editorial-project-filter')),
      findsOneWidget,
    );
    expect(find.text('System'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('editorial menu retains access to the Moru admin panel', (
    tester,
  ) async {
    await tester.pumpWidget(const MyApp());
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('editorial-menu')));
    await tester.pumpAndSettle();

    final adminAction = find.text('Panel Admin');
    expect(adminAction, findsOneWidget);
    await tester.tap(adminAction);
    await tester.pumpAndSettle();

    expect(find.text('Edit Panel'), findsOneWidget);
    expect(find.byTooltip('Tutup menu'), findsNothing);
    expect(
      Theme.of(
        tester.element(find.text('Edit Panel')),
      ).extension<EditorialStyle>(),
      isNull,
    );
  });

  testWidgets(
    'home controls expose language, theme, project search and actions',
    (tester) async {
      await tester.pumpWidget(const MyApp());
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('editorial-menu')));
      await tester.pumpAndSettle();

      expect(find.text('Bahasa Indonesia'), findsOneWidget);
      expect(find.text('English'), findsOneWidget);
      expect(find.text('Light'), findsOneWidget);
      expect(find.text('Dark'), findsOneWidget);
      expect(find.text('System'), findsOneWidget);
      expect(
        find.byKey(const ValueKey('editorial-project-search')),
        findsOneWidget,
      );
      expect(
        find.byKey(const ValueKey('editorial-project-filter')),
        findsOneWidget,
      );
      expect(find.text('Kontak'), findsWidgets);
      expect(find.byTooltip('Tutup menu'), findsOneWidget);
    },
  );

  testWidgets('search and category filter narrow visible projects', (
    tester,
  ) async {
    await tester.pumpWidget(const MyApp());
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('editorial-menu')));
    await tester.pumpAndSettle();
    final search = find.byKey(const ValueKey('editorial-project-search'));
    await tester.ensureVisible(search);
    await tester.enterText(search, 'warehouse');
    await tester.pumpAndSettle();

    expect(find.text('Project Data Warehouse and OLAP'), findsWidgets);
    expect(find.text('Necliv Application'), findsNothing);

    await tester.enterText(
      find.byKey(const ValueKey('editorial-project-search')),
      '',
    );
    final filter = find.byKey(const ValueKey('editorial-project-filter'));
    await tester.ensureVisible(filter);
    await tester.tap(filter);
    await tester.pumpAndSettle();
    final dataOption = find.text('Data').last;
    await tester.ensureVisible(dataOption);
    await tester.tap(dataOption);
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
    await tester.pumpAndSettle();

    await tester.tap(find.text('ID / EN'));
    await tester.pumpAndSettle();
    expect(
      find.textContaining('Bachelor of Information Systems graduate'),
      findsNWidgets(2),
    );
    await tester.tap(find.byKey(const ValueKey('editorial-menu')));
    await tester.pumpAndSettle();
    final about = find.byKey(const ValueKey('editorial-navigation-about'));
    await tester.ensureVisible(about);
    await tester.tap(about);
    await tester.pumpAndSettle();
    expect(find.text('EDUCATION'), findsOneWidget);
  });

  testWidgets('language toggle updates profile heading and navigation labels', (
    tester,
  ) async {
    await tester.pumpWidget(const MyApp());
    await tester.pumpAndSettle();
    await tester.tap(find.text('ID / EN'));
    await tester.pumpAndSettle();

    expect(
      find.text('Information Systems graduate | UI/UX & Data'),
      findsNWidgets(2),
    );
    expect(find.text('OPEN TO WORK'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('editorial-menu')));
    await tester.pumpAndSettle();
    expect(find.text('Work'), findsOneWidget);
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

  testWidgets('admin route retains its existing editor and Moru theme', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1199, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const MyApp(initialRoute: '/admin'));
    await tester.pumpAndSettle();

    expect(find.text('Edit Panel'), findsOneWidget);
    expect(find.text('Email'), findsOneWidget);
    expect(find.text('Password'), findsOneWidget);
    expect(find.text('Masuk dengan Email'), findsOneWidget);
    expect(
      Theme.of(
        tester.element(find.text('Edit Panel')),
      ).extension<EditorialStyle>(),
      isNull,
    );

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
