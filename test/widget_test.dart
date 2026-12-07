import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wryck_porto/main.dart';
import 'package:wryck_porto/theme/editorial_theme.dart';
import 'package:wryck_porto/theme/quiet_editorial_theme.dart';

void main() {
  testWidgets('public home fills the viewport with a narrow editorial column', (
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
    expect(find.byKey(const ValueKey('quiet-editorial-home')), findsOneWidget);
    expect(
      find.byKey(const ValueKey('quiet-editorial-content')),
      findsOneWidget,
    );
  });

  testWidgets('home uses the active profile and preserves every project slug', (
    tester,
  ) async {
    await tester.pumpWidget(const MyApp());
    await tester.pumpAndSettle();

    expect(find.text('Muhammad Varian Warrick'), findsOneWidget);
    expect(
      find.textContaining(
        'Lulusan Sistem Informasi Fakultas Ilmu Komputer UPN Veteran Jakarta',
      ),
      findsOneWidget,
    );
    for (final slug in [
      'chemtwist-application-ui',
      'necliv-application',
      'data-warehouse-olap',
      'smart-employee-jsc-redesign',
      'wryck-porto',
      'varian-canvas',
      'var-lifeos',
      'warrieck-timer',
      'warrieck-studio',
    ]) {
      expect(find.byKey(ValueKey('quiet-project-row-$slug')), findsOneWidget);
    }
    expect(
      find.byKey(const ValueKey('quiet-background-index-heading')),
      findsOneWidget,
    );
    expect(
      find.byKey(
        const ValueKey('quiet-background-row-upnvj-information-system'),
      ),
      findsOneWidget,
    );
    expect(
      find.byKey(const ValueKey('quiet-currently-exploring')),
      findsOneWidget,
    );
    expect(find.byKey(const ValueKey('portrait-stage')), findsNothing);
  });

  testWidgets('search and category filter narrow visible projects', (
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

  testWidgets('English and display theme controls update the public page', (
    tester,
  ) async {
    tester.platformDispatcher.platformBrightnessTestValue = Brightness.dark;
    addTearDown(tester.platformDispatcher.clearPlatformBrightnessTestValue);
    await tester.pumpWidget(const MyApp());
    await tester.pumpAndSettle();

    final home = find.byKey(const ValueKey('quiet-editorial-home'));
    expect(Theme.of(tester.element(home)).brightness, Brightness.dark);
    expect(
      Theme.of(tester.element(home)).extension<QuietEditorialTokens>()!.canvas,
      QuietEditorialTokens.dark.canvas,
    );

    await tester.tap(find.byKey(const ValueKey('quiet-language-en')));
    await tester.pumpAndSettle();
    expect(
      find.textContaining(
        'Information Systems graduate from the Faculty of Computer Science',
      ),
      findsOneWidget,
    );

    await tester.tap(find.byKey(const ValueKey('quiet-theme-menu')));
    await tester.pumpAndSettle();
    expect(find.byType(PopupMenuItem<ThemeMode>), findsNothing);
    expect(Theme.of(tester.element(home)).brightness, Brightness.dark);
    await tester.tap(find.byKey(const ValueKey('quiet-theme-menu')));
    await tester.pumpAndSettle();
    expect(Theme.of(tester.element(home)).brightness, Brightness.light);
    await tester.tap(find.byKey(const ValueKey('quiet-theme-menu')));
    await tester.pumpAndSettle();
    expect(Theme.of(tester.element(home)).brightness, Brightness.dark);
  });

  testWidgets('project links open the article detail and return to the index', (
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
    expect(find.byKey(const ValueKey('quiet-detail-back')), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('quiet-detail-back')));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('quiet-editorial-home')), findsOneWidget);
  });

  testWidgets('readable detail deep links retain non-project portfolio data', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MyApp(initialRoute: '/detail/upnvj-information-system'),
    );
    await tester.pumpAndSettle();

    expect(
      find.text('Universitas Pembangunan Nasional Veteran Jakarta'),
      findsOneWidget,
    );
    expect(find.textContaining('GPA: 3.89/4.00'), findsWidgets);
  });

  testWidgets('unknown detail route shows a not found state', (tester) async {
    await tester.pumpWidget(const MyApp(initialRoute: '/detail/tidak-ada'));
    await tester.pumpAndSettle();

    expect(find.text('Konten tidak ditemukan'), findsOneWidget);
    expect(find.textContaining('tidak-ada'), findsOneWidget);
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
    await tester.pumpAndSettle();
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

    final contactTab = find.text('Kontak').first;
    await tester.ensureVisible(contactTab);
    await tester.pumpAndSettle();
    await tester.tap(contactTab);
    await tester.pumpAndSettle();
    expect(find.text('Kontak & Action Links'), findsOneWidget);
    expect(find.text('Simpan Kontak Draft'), findsWidgets);

    final detailTab = find.text('Detail Entry').last;
    await tester.ensureVisible(detailTab);
    await tester.pumpAndSettle();
    await tester.tap(detailTab);
    await tester.pumpAndSettle();
    expect(find.text('Simpan draft'), findsOneWidget);
    expect(find.text('OVERVIEW / DETAIL PARAGRAPHS'), findsOneWidget);
  });
}
