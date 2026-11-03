import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wryck_porto/main.dart';

void main() {
  testWidgets('hero actions and portrait fit narrow mobile viewports', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    for (final viewport in [const Size(320, 568), const Size(390, 844)]) {
      tester.view.physicalSize = viewport;
      await tester.pumpWidget(const MyApp());
      await tester.pumpAndSettle();
      final skipSplash = find.byKey(const ValueKey('editorial-skip-splash'));
      if (skipSplash.evaluate().isNotEmpty) {
        await tester.tap(skipSplash);
        await tester.pumpAndSettle();
      }

      for (final key in const [
        ValueKey('hero-language-toggle'),
        ValueKey('hero-cv'),
        ValueKey('editorial-menu'),
        ValueKey('hero-latest-project'),
      ]) {
        final rect = tester.getRect(find.byKey(key));
        expect(rect.left, greaterThanOrEqualTo(0), reason: '$key on $viewport');
        expect(
          rect.right,
          lessThanOrEqualTo(viewport.width),
          reason: '$key on $viewport',
        );
        expect(rect.top, greaterThanOrEqualTo(0), reason: '$key on $viewport');
        expect(
          rect.bottom,
          lessThanOrEqualTo(viewport.height),
          reason: '$key on $viewport',
        );
      }
      final portrait = tester.getRect(
        find.byKey(const ValueKey('portrait-static-image')),
      );
      expect(
        portrait.left,
        greaterThanOrEqualTo(0),
        reason: '$viewport portrait left',
      );
      expect(
        portrait.right,
        lessThanOrEqualTo(viewport.width),
        reason: '$viewport portrait right',
      );
      expect(
        portrait.top,
        greaterThanOrEqualTo(0),
        reason: '$viewport portrait top',
      );
      expect(
        portrait.bottom,
        lessThanOrEqualTo(viewport.height),
        reason: '$viewport portrait bottom',
      );
      expect(tester.takeException(), isNull, reason: 'viewport $viewport');
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pumpAndSettle();
    }
  });

  testWidgets('editorial home fits the supported viewport matrix', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    const viewports = [
      Size(320, 360),
      Size(280, 568),
      Size(320, 568),
      Size(390, 844),
      Size(760, 667),
      Size(1024, 600),
      Size(1440, 900),
    ];
    for (final viewport in viewports) {
      tester.view.physicalSize = viewport;
      await tester.pumpWidget(const MyApp());
      await tester.pumpAndSettle();

      final scrollView = tester.getRect(
        find.byKey(const ValueKey('portfolio-scroll-view')),
      );
      expect(scrollView.width, viewport.width, reason: 'viewport $viewport');
      expect(tester.takeException(), isNull, reason: 'viewport $viewport');
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pumpAndSettle();
    }
  });

  testWidgets('portrait settings remain in navigation, not hero', (
    tester,
  ) async {
    const viewport = Size(320, 568);
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = viewport;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(const MyApp());
    await tester.pumpAndSettle();

    expect(find.byKey(const ValueKey('portrait-stage')), findsOneWidget);
    expect(find.byKey(const ValueKey('portrait-outfit')), findsNothing);

    for (final key in [
      const ValueKey('hero-setting-toga'),
      const ValueKey('hero-setting-motion'),
      const ValueKey('hero-setting-liquid'),
    ]) {
      expect(find.byKey(key), findsNothing);
    }
    await tester.tap(find.byKey(const ValueKey('editorial-menu')));
    await tester.pumpAndSettle();
    for (final key in [
      const ValueKey('editorial-setting-toga'),
      const ValueKey('editorial-setting-motion'),
      const ValueKey('editorial-setting-liquid'),
    ]) {
      final control = find.byKey(key);
      expect(control, findsOneWidget);
      expect(tester.getRect(control).height, greaterThanOrEqualTo(44));
    }
    expect(tester.takeException(), isNull);
  });

  testWidgets('editorial footer controls expose 44px semantic targets', (
    tester,
  ) async {
    const viewport = Size(320, 568);
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = viewport;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final semantics = tester.ensureSemantics();
    try {
      await tester.pumpWidget(const MyApp());
      await tester.pumpAndSettle();

      const labels = [
        'BERANDA',
        'PROYEK',
        'PROFIL',
        'KONTAK',
        'CV',
        'Kirim pesan',
        'LINKEDIN ↗',
        'Kembali ke atas',
      ];
      for (final label in labels) {
        final button = find.widgetWithText(TextButton, label);
        final rect = tester.getRect(button);
        expect(rect.width, greaterThanOrEqualTo(44), reason: label);
        expect(rect.height, greaterThanOrEqualTo(44), reason: label);
        final semanticsNode = tester.getSemantics(button);
        final semanticData = semanticsNode.getSemanticsData();
        expect(
          semanticData.rect.width,
          greaterThanOrEqualTo(44),
          reason: '$label semantic width',
        );
        expect(
          semanticData.rect.height,
          greaterThanOrEqualTo(44),
          reason: '$label semantic height',
        );
      }
      await tester.pumpWidget(const SizedBox.shrink());
    } finally {
      semantics.dispose();
    }
  });

  testWidgets('menu toga setting changes portrait asset at 320px', (
    tester,
  ) async {
    const viewport = Size(320, 568);
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = viewport;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(const MyApp());
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('editorial-menu')));
    await tester.pumpAndSettle();

    const toga = ValueKey('editorial-setting-toga');
    await tester.ensureVisible(find.byKey(toga));
    final target = tester.getRect(find.byKey(toga));
    expect(target.height, greaterThanOrEqualTo(44));
    expect(target.left, greaterThanOrEqualTo(0));
    expect(target.right, lessThanOrEqualTo(viewport.width));
    await tester.tap(find.byKey(toga));
    await tester.pumpAndSettle();

    expect(
      (tester
                  .widget<Image>(
                    find.byKey(const ValueKey('portrait-static-image')),
                  )
                  .image
              as AssetImage)
          .assetName,
      'assets/redesign/editorial_teal/depth-study/toga-v4/portrait-toga.png',
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('menu portrait settings fit 760x667 viewport', (tester) async {
    const viewport = Size(760, 667);
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = viewport;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(const MyApp());
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('editorial-menu')));
    await tester.pumpAndSettle();

    for (final key in [
      const ValueKey('hero-setting-toga'),
      const ValueKey('hero-setting-motion'),
      const ValueKey('hero-setting-liquid'),
    ]) {
      expect(find.byKey(key), findsNothing);
    }
  });

  testWidgets(
    'About quote is separated from the portrait at narrow and wide sizes',
    (tester) async {
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      for (final width in [390.0, 1200.0]) {
        tester.view.physicalSize = Size(width, 900);
        await tester.pumpWidget(const MyApp());
        await tester.pumpAndSettle();
        expect(
          find.byKey(const ValueKey('editorial-section-about')),
          findsOneWidget,
        );
        final portrait = find.byKey(const ValueKey('portrait-stage'));
        final quote = find.byKey(const ValueKey('profile-quote-bubble'));
        expect(portrait, findsOneWidget);
        expect(quote, findsOneWidget);
        expect(
          tester.getRect(quote).top,
          greaterThan(tester.getRect(portrait).bottom),
        );
        expect(tester.getRect(quote).right, lessThanOrEqualTo(width));
        expect(tester.takeException(), isNull, reason: 'width $width');
      }
    },
  );

  testWidgets('hero copy and mark stay clear of portrait face area', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final violations = <String>[];
    for (final viewport in [
      const Size(320, 568),
      const Size(500, 866),
      const Size(560, 800),
      const Size(600, 800),
      const Size(760, 667),
      const Size(840, 720),
      const Size(1024, 600),
    ]) {
      tester.view.physicalSize = viewport;
      await tester.pumpWidget(
        MediaQuery(
          data: MediaQueryData(size: viewport, disableAnimations: true),
          child: const MyApp(),
        ),
      );
      await tester.pumpAndSettle();
      final skipSplash = find.byKey(const ValueKey('editorial-skip-splash'));
      if (skipSplash.evaluate().isNotEmpty) {
        await tester.tap(skipSplash);
        await tester.pumpAndSettle();
      }

      final portrait = tester.getRect(
        find.byKey(const ValueKey('portrait-static-image')),
      );
      final faceArea = Rect.fromLTWH(
        portrait.left + portrait.width * .2,
        portrait.top + portrait.height * .15,
        portrait.width * .6,
        portrait.height * .5,
      );
      final heroText = {
        for (final label in [
          'PORTOFOLIO / 2026',
          'M. Varian',
          'Warrick',
          'TERBUKA KERJA',
          'JAKARTA, ID',
        ])
          label: tester.getRect(find.text(label)),
      };
      final overlaps = heroText.entries
          .where((entry) => entry.value.overlaps(faceArea))
          .map((entry) => '${entry.key}: ${entry.value}')
          .toList();
      final markFinder = find.byKey(const ValueKey('portfolio-mark-hero'));
      final mark = markFinder.evaluate().isEmpty
          ? null
          : tester.getRect(markFinder);
      if (mark != null && viewport.width >= 560 && mark.overlaps(faceArea)) {
        overlaps.add('portfolio mark: $mark');
      }
      violations.addAll(
        overlaps.map(
          (overlap) =>
              '$overlap intersects portrait face $faceArea at $viewport',
        ),
      );
      expect(tester.takeException(), isNull, reason: 'viewport $viewport');
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pumpAndSettle();
    }
    expect(violations, isEmpty, reason: violations.join('\n'));
  });

  testWidgets('editorial home reflows at 200 percent text scale', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    const controlKeys = [
      ValueKey('hero-language-toggle'),
      ValueKey('hero-cv'),
      ValueKey('editorial-menu'),
    ];
    for (final viewport in [
      const Size(280, 568),
      const Size(320, 568),
      const Size(390, 844),
    ]) {
      final width = viewport.width;
      tester.view.physicalSize = viewport;
      await tester.pumpWidget(
        MediaQuery(
          data: MediaQueryData(
            size: viewport,
            textScaler: const TextScaler.linear(2),
          ),
          child: const MyApp(),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byKey(const ValueKey('editorial-home')), findsOneWidget);
      final header = tester.getRect(
        find.byKey(const ValueKey('editorial-header')),
      );
      final controls = controlKeys
          .map((key) => tester.getRect(find.byKey(key)))
          .toList();
      for (final control in controls) {
        expect(control.left, greaterThanOrEqualTo(header.left));
        expect(control.top, greaterThanOrEqualTo(header.top));
        expect(control.right, lessThanOrEqualTo(header.right));
        expect(control.bottom, lessThanOrEqualTo(header.bottom));
      }
      for (var i = 0; i < controls.length; i++) {
        for (var j = i + 1; j < controls.length; j++) {
          expect(controls[i].overlaps(controls[j]), isFalse);
        }
      }
      expect(tester.takeException(), isNull, reason: 'width $width');
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pumpAndSettle();
    }
  });
}
