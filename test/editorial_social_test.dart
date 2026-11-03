import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wryck_porto/widgets/editorial/editorial_social.dart';
import 'package:wryck_porto/theme/editorial_theme.dart';

void main() {
  testWidgets('mobile social gallery keeps photos large and scrollable', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(320, 700);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(
      MediaQuery(
        data: MediaQueryData(size: const Size(320, 700)),
        child: MaterialApp(
          theme: EditorialTheme.build(Brightness.light),
          home: Scaffold(
            body: SingleChildScrollView(
              child: EditorialSocial(en: false, onOpen: (_) {}),
            ),
          ),
        ),
      ),
    );
    final gallery = find.byKey(const ValueKey('editorial-social-gallery'));
    expect(gallery, findsOneWidget);
    final photos = find.descendant(of: gallery, matching: find.byType(Image));
    expect(photos, findsNWidgets(5));
    expect(tester.getSize(photos.first).width, greaterThan(150));
    final before = tester.getTopLeft(photos.first).dx;
    await tester.drag(gallery, const Offset(-180, 0));
    await tester.pumpAndSettle();
    expect(tester.getTopLeft(photos.first).dx, lessThan(before));
    expect(tester.takeException(), isNull);
  });

  testWidgets('social links expose the requested destinations', (tester) async {
    final opened = <Uri>[];
    await tester.pumpWidget(
      MaterialApp(
        theme: EditorialTheme.build(Brightness.light),
        home: Scaffold(
          body: SingleChildScrollView(
            child: EditorialSocial(en: false, onOpen: opened.add),
          ),
        ),
      ),
    );
    for (final name in ['X', 'Instagram', 'Facebook']) {
      await tester.ensureVisible(find.text(name));
      await tester.tap(find.text(name));
    }
    expect(opened.map((uri) => uri.toString()), [
      'https://x.com/warrieck',
      'https://www.instagram.com/varianrasa__/',
      'https://www.facebook.com/share/1Ly4Cz6RfC/',
    ]);
    expect(find.byType(Image), findsNWidgets(5));
  });

  testWidgets('social gallery arrows skip animation when motion is reduced', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(320, 700);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      MediaQuery(
        data: const MediaQueryData(
          size: Size(320, 700),
          disableAnimations: true,
        ),
        child: MaterialApp(
          theme: EditorialTheme.build(Brightness.light),
          home: Scaffold(
            body: SingleChildScrollView(
              child: EditorialSocial(en: false, onOpen: (_) {}),
            ),
          ),
        ),
      ),
    );

    final gallery = find.byKey(const ValueKey('editorial-social-gallery'));
    final scrollable = find.descendant(
      of: gallery,
      matching: find.byType(Scrollable),
    );
    final position = tester.state<ScrollableState>(scrollable.first).position;
    expect(position.pixels, 0);

    await tester.tap(find.byTooltip('Foto berikutnya'));
    await tester.pump();

    expect(position.pixels, greaterThan(0));
    expect(tester.takeException(), isNull);
  });
}
