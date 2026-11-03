import 'dart:math' show pow;

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wryck_porto/data/portfolio_content.dart' show profileSummary;
import 'package:wryck_porto/main.dart';
import 'package:wryck_porto/theme/editorial_theme.dart';
import 'package:wryck_porto/widgets/editorial/portrait_renderer.dart';

Color _composite(Color foreground, Color background) => Color.from(
  alpha: 1,
  red: foreground.r * foreground.a + background.r * (1 - foreground.a),
  green: foreground.g * foreground.a + background.g * (1 - foreground.a),
  blue: foreground.b * foreground.a + background.b * (1 - foreground.a),
);

double _contrastRatio(Color foreground, Color background) {
  double channel(double value) => value <= .04045
      ? value / 12.92
      : pow((value + .055) / 1.055, 2.4).toDouble();

  double luminance(Color color) =>
      .2126 * channel(color.r) +
      .7152 * channel(color.g) +
      .0722 * channel(color.b);
  final values = [luminance(foreground), luminance(background)]..sort();
  return (values[1] + .05) / (values[0] + .05);
}

void main() {
  testWidgets('featured plate text meets contrast on its rendered surfaces', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1440, 1000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.platformDispatcher.clearPlatformBrightnessTestValue);

    for (final brightness in Brightness.values) {
      tester.platformDispatcher.platformBrightnessTestValue = brightness;
      await tester.pumpWidget(const MyApp());
      await tester.pumpAndSettle();
      final skipSplash = find.byKey(const ValueKey('editorial-skip-splash'));
      if (skipSplash.evaluate().isNotEmpty) {
        await tester.tap(skipSplash);
        await tester.pumpAndSettle();
      }
      await tester.ensureVisible(
        find.widgetWithText(TextButton, 'Kembali ke atas'),
      );
      await tester.pumpAndSettle();
      final theme = Theme.of(
        tester.element(find.byKey(const ValueKey('editorial-home'))),
      );
      final colors = theme.extension<EditorialStyle>()!;
      expect(theme.brightness, brightness);
      final featuredCases = [
        (
          'editorial-featured-project-smart-employee-jsc-redesign',
          'Review/Redesign Smart Employee JSC',
          'UI/UX / INTERNSHIP',
          colors.darkOlive,
          brightness == Brightness.dark ? colors.ink : colors.paper,
          colors.lime,
        ),
        (
          'editorial-featured-project-data-warehouse-olap',
          'Project Data Warehouse and OLAP',
          'DATA',
          colors.ink,
          colors.paper,
          brightness == Brightness.dark ? colors.onLime : colors.lime,
        ),
      ];
      for (final (
            key,
            title,
            category,
            expectedBackground,
            expectedForeground,
            expectedCategoryForeground,
          )
          in featuredCases) {
        final project = find.byKey(ValueKey(key));
        final artwork = find.descendant(
          of: project,
          matching: find.byKey(const ValueKey('project-artwork-frame')),
        );
        final plate = find
            .ancestor(of: artwork, matching: find.byType(ColoredBox))
            .first;
        final background = tester.widget<ColoredBox>(plate).color;
        expect(background, expectedBackground);

        final titleText = tester.widget<Text>(
          find.descendant(of: plate, matching: find.text(title)).first,
        );
        expect(
          titleText.style!.color,
          expectedForeground,
          reason:
              '$title uses the intended foreground in ${brightness.name} theme',
        );
        expect(
          _contrastRatio(titleText.style!.color!, background),
          greaterThanOrEqualTo(4.5),
          reason:
              '$title contrast on featured plate in ${brightness.name} theme',
        );

        final categoryText = tester.widget<Text>(
          find.descendant(of: plate, matching: find.text(category)).first,
        );
        expect(
          categoryText.style!.color,
          expectedCategoryForeground,
          reason:
              '$category uses the intended foreground in ${brightness.name} theme',
        );
        expect(
          _contrastRatio(categoryText.style!.color!, background),
          greaterThanOrEqualTo(4.5),
          reason:
              '$category contrast on featured plate in ${brightness.name} theme',
        );
        final action = tester.widget<Text>(
          find
              .descendant(of: plate, matching: find.text('LIHAT PROYEK ↗'))
              .first,
        );
        expect(
          _contrastRatio(
            _composite(action.style!.color!, background),
            background,
          ),
          greaterThanOrEqualTo(4.5),
          reason: 'featured action contrast in ${brightness.name} theme',
        );
      }
    }
  });

  testWidgets('currently exploring chip text and icon meet contrast', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1440, 1000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.platformDispatcher.clearPlatformBrightnessTestValue);

    for (final brightness in Brightness.values) {
      tester.platformDispatcher.platformBrightnessTestValue = brightness;
      await tester.pumpWidget(const MyApp());
      await tester.pumpAndSettle();
      final skipSplash = find.byKey(const ValueKey('editorial-skip-splash'));
      if (skipSplash.evaluate().isNotEmpty) {
        await tester.tap(skipSplash);
        await tester.pumpAndSettle();
      }
      await tester.ensureVisible(find.text('Mobile Development'));
      await tester.pumpAndSettle();

      for (final label in [
        'Mobile Development',
        'Data Engineering',
        'UI/UX Design',
      ]) {
        final textFinder = find.text(label);
        final chip = find
            .ancestor(of: textFinder, matching: find.byType(Container))
            .first;
        final background =
            (tester.widget<Container>(chip).decoration! as BoxDecoration)
                .color!;
        final text = tester.widget<Text>(textFinder);
        final iconFinder = find
            .descendant(of: chip, matching: find.byType(Icon))
            .first;
        final icon = tester.widget<Icon>(iconFinder);
        final iconColor =
            icon.color ?? IconTheme.of(tester.element(iconFinder)).color!;
        final chipTheme = Theme.of(tester.element(textFinder));
        final editorial = chipTheme.extension<EditorialStyle>()!;
        expect(background, chipTheme.colorScheme.primaryContainer);
        expect(background, editorial.lime);
        expect(text.style!.color, editorial.onLime);
        expect(iconColor, editorial.onLime);

        expect(
          _contrastRatio(text.style!.color!, background),
          greaterThanOrEqualTo(4.5),
          reason: '$label text contrast in ${brightness.name} theme',
        );
        expect(
          _contrastRatio(iconColor, background),
          greaterThanOrEqualTo(3),
          reason: '$label icon contrast in ${brightness.name} theme',
        );
      }
    }
  });

  testWidgets('portfolio mark uses a contrasting theme foreground', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1440, 1000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.platformDispatcher.clearPlatformBrightnessTestValue);

    for (final brightness in Brightness.values) {
      tester.platformDispatcher.platformBrightnessTestValue = brightness;
      await tester.pumpWidget(const MyApp());
      await tester.pumpAndSettle();
      final skipSplash = find.byKey(const ValueKey('editorial-skip-splash'));
      if (skipSplash.evaluate().isNotEmpty) {
        await tester.tap(skipSplash);
        await tester.pumpAndSettle();
      }

      final markFinder = find.byKey(const ValueKey('portfolio-mark-hero'));
      final imageFinder = find.descendant(
        of: markFinder,
        matching: find.byType(Image),
      );
      final image = tester.widget<Image>(imageFinder);
      final theme = Theme.of(tester.element(imageFinder));
      final editorial = theme.extension<EditorialStyle>()!;
      final background = theme.colorScheme.surface;

      expect(image.color, editorial.ink);
      expect(background, editorial.paper);
      expect(image.colorBlendMode, BlendMode.srcIn);
      expect(
        _contrastRatio(editorial.ink, background),
        greaterThanOrEqualTo(3),
        reason: 'portfolio mark contrast in ${brightness.name} theme',
      );
      await tester.pumpWidget(const SizedBox.shrink());
    }
  });

  testWidgets('tablet portfolio mark stays small and clear of header menu', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(800, 1000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(const MyApp());
    await tester.pumpAndSettle();

    final menu = tester.getRect(find.byKey(const ValueKey('editorial-menu')));
    final mark = tester.getRect(
      find.byKey(const ValueKey('portfolio-mark-hero')),
    );
    expect(menu.overlaps(mark), isFalse);
    expect(mark.width, lessThanOrEqualTo(48));
    expect(mark.top, lessThanOrEqualTo(menu.top));
  });

  testWidgets('editorial menu labels meet AA contrast', (tester) async {
    tester.view.physicalSize = const Size(800, 1000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(const MyApp());
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('editorial-menu')));
    await tester.pumpAndSettle();

    const background = Color(0xff282c20);
    final navItem = find.byKey(const ValueKey('editorial-navigation-home'));
    final index = tester.widget<Text>(
      find.descendant(of: navItem, matching: find.text('01')),
    );
    expect(
      _contrastRatio(index.style!.color!, background),
      greaterThanOrEqualTo(4.5),
      reason: 'navigation index text contrast',
    );
    final secondaryLabels = tester.widgetList<Text>(
      find.byWidgetPredicate(
        (widget) =>
            widget is Text &&
            {
              'NAVIGATION',
              'NAVIGASI',
              'FILTER & SETTINGS',
              'FILTER & PENGATURAN',
            }.contains(widget.data),
      ),
    );
    for (final label in secondaryLabels) {
      expect(
        _contrastRatio(label.style!.color!, background),
        greaterThanOrEqualTo(4.5),
        reason: 'menu section label contrast: ${label.data}',
      );
    }

    final arrow = tester.widget<Icon>(
      find.descendant(of: navItem, matching: find.byType(Icon)),
    );
    expect(
      _contrastRatio(_composite(arrow.color!, background), background),
      greaterThanOrEqualTo(3),
      reason: 'navigation arrow non-text contrast',
    );

    final selectedText = tester.widget<Text>(find.text('Bahasa Indonesia'));
    final selectedTheme = Theme.of(
      tester.element(find.text('Bahasa Indonesia')),
    );
    expect(
      _contrastRatio(
        selectedText.style?.color ?? selectedTheme.colorScheme.onSurface,
        background,
      ),
      greaterThanOrEqualTo(4.5),
      reason: 'menu selection text contrast',
    );
    final search = tester.widget<TextField>(
      find.byKey(const ValueKey('editorial-project-search')),
    );
    expect(
      _contrastRatio(search.decoration!.hintStyle!.color!, background),
      greaterThanOrEqualTo(4.5),
      reason: 'project search hint text contrast',
    );
  });

  testWidgets('dark editorial section subtitle uses bright foreground', (
    tester,
  ) async {
    tester.platformDispatcher.platformBrightnessTestValue = Brightness.dark;
    addTearDown(tester.platformDispatcher.clearPlatformBrightnessTestValue);
    const viewport = Size(1440, 900);
    tester.view.physicalSize = viewport;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(
      MediaQuery(
        data: const MediaQueryData(
          size: viewport,
          platformBrightness: Brightness.dark,
        ),
        child: const MyApp(),
      ),
    );
    await tester.pumpAndSettle();
    final subtitleFinder = find.text(
      'Daftar proyek lengkap, dapat dicari dan disaring.',
    );
    final subtitle = tester.widget<Text>(subtitleFinder);
    expect(
      Theme.of(tester.element(subtitleFinder)).brightness,
      Brightness.dark,
    );
    expect(
      _contrastRatio(subtitle.style!.color!, const Color(0xff282c20)),
      greaterThanOrEqualTo(4.5),
    );
  });

  testWidgets('decorative portfolio mark is excluded from keyboard focus', (
    tester,
  ) async {
    await tester.pumpWidget(const MyApp());
    await tester.pumpAndSettle();

    final focusNodes = tester.widgetList<Focus>(
      find.ancestor(
        of: find.byKey(const ValueKey('portfolio-mark-hero')),
        matching: find.byType(Focus),
      ),
    );
    expect(focusNodes, isNotEmpty);
    expect(
      focusNodes.last.skipTraversal,
      isTrue,
      reason: 'decorative mark should be skipped during keyboard traversal',
    );
  });

  testWidgets('editorial sections avoid decorative numbering', (tester) async {
    await tester.pumpWidget(const MyApp());
    await tester.pump(const Duration(milliseconds: 100));
    for (final number in ['01', '02', '03', '04']) {
      expect(find.text('/  $number'), findsNothing);
    }
  });

  testWidgets('gallery uses the selected personal photographs', (tester) async {
    await tester.pumpWidget(const MyApp());
    await tester.pumpAndSettle();
    final assets = tester
        .widgetList<Image>(find.byType(Image))
        .map((image) => image.image)
        .whereType<AssetImage>()
        .map((image) => image.assetName)
        .toSet();
    expect(
      assets,
      containsAll([
        'assets/redesign/editorial_teal/photos/IMG-20250921-WA0010.jpg',
        'assets/redesign/editorial_teal/photos/IMG-20260627-WA0146.jpg',
        'assets/redesign/editorial_teal/photos/IMG-20260622-WA0000.jpg',
      ]),
    );
  });
  testWidgets('editorial home keeps public sections in one scroll view', (
    tester,
  ) async {
    await tester.pumpWidget(const MyApp());
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('editorial-home')), findsOneWidget);
    expect(find.byKey(const ValueKey('portrait-stage')), findsOneWidget);
    expect(find.byKey(const ValueKey('portfolio-mark-hero')), findsOneWidget);
    expect(find.text('M. Varian'), findsOneWidget);
    expect(find.text('Warrick'), findsOneWidget);
    expect(find.byKey(const ValueKey('editorial-header')), findsOneWidget);
    expect(find.byKey(const ValueKey('hero-setting-toga')), findsNothing);
    expect(find.byKey(const ValueKey('hero-setting-motion')), findsNothing);
    expect(find.byKey(const ValueKey('hero-setting-liquid')), findsNothing);
    expect(find.byKey(const ValueKey('hero-latest-project')), findsOneWidget);
    expect(
      find.byKey(const ValueKey('hero-latest-project-frame')),
      findsOneWidget,
    );
    expect(
      (tester
                  .widget<Image>(
                    find.byKey(const ValueKey('jakarta-smart-city-logo')),
                  )
                  .image
              as AssetImage)
          .assetName,
      'assets/images/jakarta-smart-city.png',
    );
    expect(find.byKey(const ValueKey('hero-language-toggle')), findsOneWidget);
    expect(find.byKey(const ValueKey('hero-cv')), findsOneWidget);
    expect(
      find.byKey(
        const ValueKey(
          'editorial-featured-project-smart-employee-jsc-redesign',
        ),
      ),
      findsOneWidget,
    );
    for (final id in [
      'home',
      'projects',
      'about',
      'skills',
      'career',
      'contact',
    ]) {
      expect(find.byKey(ValueKey('editorial-section-$id')), findsOneWidget);
    }
    expect(find.byKey(const ValueKey('editorial-tab-projects')), findsNothing);
    expect(find.byKey(const ValueKey('editorial-tab-skills')), findsNothing);
  });

  testWidgets('portrait settings remain exposed by the navigation menu', (
    tester,
  ) async {
    const viewport = Size(390, 844);
    tester.view.physicalSize = viewport;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      MediaQuery(
        data: const MediaQueryData(size: viewport),
        child: const MyApp(),
      ),
    );
    await tester.pumpAndSettle();
    for (final key in [
      const ValueKey('hero-setting-toga'),
      const ValueKey('hero-setting-motion'),
      const ValueKey('hero-setting-liquid'),
    ]) {
      expect(find.byKey(key), findsNothing);
    }

    await tester.tap(find.byKey(const ValueKey('editorial-menu')));
    await tester.pumpAndSettle();
    expect(
      find.byKey(const ValueKey('editorial-navigation-projects')),
      findsOneWidget,
    );
    expect(
      find.byKey(const ValueKey('editorial-project-search')),
      findsOneWidget,
    );
    expect(
      find.byKey(const ValueKey('editorial-project-filter')),
      findsOneWidget,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('hero has no always-visible portrait controls', (tester) async {
    const viewports = [
      Size(320, 568),
      Size(390, 844),
      Size(640, 360),
      Size(1440, 900),
    ];
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    for (final viewport in viewports) {
      tester.view.physicalSize = viewport;
      tester.view.devicePixelRatio = 1;
      await tester.pumpWidget(
        MediaQuery(
          data: MediaQueryData(size: viewport),
          child: const MyApp(),
        ),
      );
      await tester.pumpAndSettle();
      for (final key in [
        const ValueKey('hero-setting-toga'),
        const ValueKey('hero-setting-motion'),
        const ValueKey('hero-setting-liquid'),
      ]) {
        expect(find.byKey(key), findsNothing);
      }
      if (viewport == const Size(640, 360)) {
        expect(
          tester
              .getSize(find.byKey(const ValueKey('portrait-static-image')))
              .width,
          greaterThan(150),
        );
      }
      expect(tester.takeException(), isNull);
    }
  });

  testWidgets('portrait controls stay out of the hero at all sizes', (
    tester,
  ) async {
    const viewports = [
      Size(320, 568),
      Size(390, 844),
      Size(640, 360),
      Size(760, 667),
      Size(1440, 900),
    ];
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    for (final viewport in viewports) {
      tester.view.physicalSize = viewport;
      tester.view.devicePixelRatio = 1;
      await tester.pumpWidget(
        MediaQuery(
          data: MediaQueryData(size: viewport),
          child: const MyApp(),
        ),
      );
      await tester.pumpAndSettle();
      for (final key in [
        const ValueKey('hero-setting-toga'),
        const ValueKey('hero-setting-motion'),
        const ValueKey('hero-setting-liquid'),
      ]) {
        expect(find.byKey(key), findsNothing);
      }
      expect(tester.takeException(), isNull);
    }
  });

  testWidgets(
    'hero occupies the viewport and keeps the overlay above portrait',
    (tester) async {
      tester.view.physicalSize = const Size(1440, 900);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(const MyApp());
      await tester.pumpAndSettle();

      final stage = tester.getRect(
        find.byKey(const ValueKey('portrait-stage')),
      );
      final mark = tester.getRect(
        find.byKey(const ValueKey('portfolio-mark-hero')),
      );
      final header = tester.getRect(
        find.byKey(const ValueKey('editorial-header')),
      );
      final portrait = tester.getRect(
        find.byKey(const ValueKey('portrait-static-image')),
      );
      expect(stage.height, greaterThan(800));
      expect(stage.height, lessThanOrEqualTo(900));
      expect(portrait.bottom, closeTo(stage.bottom, 1));
      expect(portrait.center.dx, closeTo(stage.center.dx, 2));
      expect(mark.center.dx, closeTo(720, 2));
      expect(header.top, 0);
      expect(mark.top, greaterThanOrEqualTo(header.top));
      expect(mark.height, lessThanOrEqualTo(64));
      final heroStack = tester.widget<Stack>(
        find
            .descendant(
              of: find.byKey(const ValueKey('portrait-stage')),
              matching: find.byType(Stack),
            )
            .first,
      );
      expect(heroStack.children.last, isA<Positioned>());
    },
  );

  testWidgets('logo splash shows the supplied mark and can be skipped', (
    tester,
  ) async {
    await tester.pumpWidget(const MyApp());
    await tester.pump();

    expect(find.byKey(const ValueKey('editorial-logo-splash')), findsOneWidget);
    expect(find.byKey(const ValueKey('portfolio-mark-splash')), findsOneWidget);
    expect(
      (tester
                  .widget<Image>(
                    find.byKey(const ValueKey('portfolio-mark-splash')),
                  )
                  .image
              as AssetImage)
          .assetName,
      'assets/animations/warrick_logo_splash.gif',
    );
    await tester.tap(find.byKey(const ValueKey('editorial-skip-splash')));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('editorial-logo-splash')), findsNothing);
    expect(find.byKey(const ValueKey('editorial-home')), findsOneWidget);
  });

  testWidgets('splash lifts upward before revealing the portrait', (
    tester,
  ) async {
    await tester.pumpWidget(const MyApp());
    await tester.pump();
    final splash = find.byKey(const ValueKey('editorial-logo-splash'));
    final start = tester.getTopLeft(splash).dy;
    await tester.pump(const Duration(milliseconds: 1300));
    expect(tester.getTopLeft(splash).dy, lessThan(start));
  });

  testWidgets('menu opens with a staggered top-down navigation reveal', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1440, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(const MyApp());
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const ValueKey('editorial-menu')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 90));

    final heading = find.byKey(const ValueKey('editorial-navigation-heading'));
    final firstItem = find.byKey(
      const ValueKey('editorial-navigation-item-home'),
    );
    final lastItem = find.byKey(
      const ValueKey('editorial-navigation-item-contact'),
    );
    expect(
      tester.getTopLeft(heading).dy,
      lessThan(tester.getTopLeft(firstItem).dy),
    );
    expect(
      tester.getTopLeft(firstItem).dy,
      lessThan(tester.getTopLeft(lastItem).dy),
    );

    double entryOpacity(String id) => tester
        .widget<AnimatedOpacity>(
          find
              .descendant(
                of: find.byKey(ValueKey('editorial-navigation-item-$id')),
                matching: find.byType(AnimatedOpacity),
              )
              .first,
        )
        .opacity;

    expect(entryOpacity('home'), 1);
    expect(entryOpacity('contact'), 0);
    await tester.pumpAndSettle();
    expect(entryOpacity('contact'), 1);
    expect(
      tester
          .getTopLeft(find.byKey(const ValueKey('editorial-navigation-home')))
          .dy,
      lessThan(250),
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('menu photo gallery follows nav and highlights hovered item', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1440, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(const MyApp());
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('editorial-menu')));
    await tester.pumpAndSettle();

    final labels = ['home', 'projects', 'about', 'skills', 'career', 'contact'];
    for (final id in labels) {
      expect(find.byKey(ValueKey('editorial-navigation-$id')), findsOneWidget);
      expect(find.byKey(ValueKey('editorial-menu-photo-$id')), findsOneWidget);
    }

    TweenAnimationBuilder<double> photoTween(String id) =>
        tester.widget<TweenAnimationBuilder<double>>(
          find.byKey(ValueKey('editorial-menu-photo-$id')),
        );
    expect(photoTween('home').tween.end, 0);
    expect(photoTween('projects').tween.end, 0);

    final projectNav = find.byKey(
      const ValueKey('editorial-navigation-projects'),
    );
    final projectRect = tester.getRect(projectNav);
    final gesture = await tester.startGesture(
      projectRect.center,
      kind: PointerDeviceKind.mouse,
    );
    await tester.pump();

    expect(photoTween('projects').tween.end, 1);
    expect(photoTween('home').tween.end, 0);
    await gesture.removePointer();
  });

  testWidgets('compact menu omits the redundant portrait settings dock', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(const MyApp());
    await tester.pumpAndSettle();

    expect(find.byKey(const ValueKey('hero-setting-toga')), findsNothing);
    expect(find.byKey(const ValueKey('hero-setting-motion')), findsNothing);
    expect(find.byKey(const ValueKey('hero-setting-liquid')), findsNothing);
  });

  testWidgets('latest project heading sits inside frame notch', (tester) async {
    tester.view.physicalSize = const Size(1440, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(const MyApp());
    await tester.pumpAndSettle();

    final frame = tester.getRect(
      find.byKey(const ValueKey('hero-latest-project-frame')),
    );
    final heading = tester.getRect(find.text('PROYEK TERBARU'));
    expect(heading.left, greaterThanOrEqualTo(frame.left));
    expect(heading.top, lessThanOrEqualTo(frame.top + 2));
    expect(heading.right, lessThanOrEqualTo(frame.left + 280));
    expect(find.text('PROYEK TERBARU', skipOffstage: false), findsOneWidget);
  });

  testWidgets('formal portrait appears in footer beside closing links', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1440, 1000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(const MyApp());
    await tester.pumpAndSettle();
    final portrait = find.byKey(const ValueKey('editorial-footer-portrait'));
    expect(portrait, findsOneWidget);
    expect(tester.getSize(portrait).width, greaterThan(300));
    final portraitImage = tester.widget<Image>(
      find.descendant(of: portrait, matching: find.byType(Image)),
    );
    expect(
      (portraitImage.image as AssetImage).assetName,
      'assets/redesign/editorial_teal/portraits/portrait-desktop.png',
    );
    final footer = find.byKey(const ValueKey('editorial-footer'));
    expect(
      tester.getRect(portrait).bottom,
      lessThanOrEqualTo(tester.getRect(footer).bottom),
    );
  });

  testWidgets('hero portfolio mark is smaller and above identity', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(const MyApp());
    await tester.pumpAndSettle();

    final mark = tester.getRect(
      find.byKey(const ValueKey('portfolio-mark-hero')),
    );
    final headerControl = tester.getRect(
      find.byKey(const ValueKey('hero-language-toggle')),
    );
    final identity = tester.getRect(find.text('M. Varian'));
    expect(mark.top, lessThan(identity.top));
    expect(mark.top, closeTo(headerControl.top, 2));
    expect(mark.height, lessThanOrEqualTo(48));
  });

  testWidgets('menu retains its working navigation and filter controls', (
    tester,
  ) async {
    await tester.pumpWidget(const MyApp());
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('editorial-menu')));
    await tester.pumpAndSettle();

    expect(
      find.byKey(const ValueKey('editorial-navigation-projects')),
      findsOneWidget,
    );
    expect(
      find.byKey(const ValueKey('editorial-project-search')),
      findsOneWidget,
    );
    expect(
      find.byKey(const ValueKey('editorial-project-filter')),
      findsOneWidget,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('menu destinations scroll to sections and close the menu', (
    tester,
  ) async {
    await tester.pumpWidget(const MyApp());
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const ValueKey('editorial-menu')));
    await tester.pumpAndSettle();
    expect(
      Theme.of(
        tester.element(
          find.byKey(const ValueKey('editorial-navigation-projects')),
        ),
      ).brightness,
      Brightness.dark,
    );
    expect(
      find.byKey(const ValueKey('editorial-navigation-projects')),
      findsOneWidget,
    );
    final career = find.byKey(const ValueKey('editorial-navigation-career'));
    await tester.tap(career);
    await tester.pumpAndSettle();
    expect(
      find.byKey(const ValueKey('editorial-navigation-preview-career')),
      findsOneWidget,
    );
    await tester.ensureVisible(career);
    await tester.tap(career);
    await tester.pumpAndSettle();

    final scrollable = tester.state<ScrollableState>(
      find.descendant(
        of: find.byKey(const ValueKey('portfolio-scroll-view')),
        matching: find.byType(Scrollable),
      ),
    );
    expect(scrollable.position.pixels, greaterThan(0));
    expect(
      find.byKey(const ValueKey('editorial-navigation-career')),
      findsNothing,
    );
    expect(
      find.byKey(const ValueKey('editorial-section-career')),
      findsOneWidget,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('editorial menu closes with Escape and restores focus', (
    tester,
  ) async {
    await tester.pumpWidget(const MyApp());
    await tester.pumpAndSettle();
    final trigger = find.byKey(const ValueKey('editorial-menu'));
    await tester.tap(trigger);
    await tester.pumpAndSettle();
    expect(find.text('System'), findsOneWidget);
    final darkOption = find.text('Dark');
    await tester.ensureVisible(darkOption);
    await tester.tap(darkOption);
    await tester.pumpAndSettle();
    expect(
      Theme.of(tester.element(find.text('Dark'))).brightness,
      Brightness.dark,
    );
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pumpAndSettle();
    expect(find.text('System'), findsNothing);
    expect(tester.binding.focusManager.primaryFocus, isNotNull);
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pumpAndSettle();
    expect(find.text('System'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('editorial menu closes with Escape from a focused nav item', (
    tester,
  ) async {
    await tester.pumpWidget(const MyApp());
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('editorial-menu')));
    await tester.pumpAndSettle();
    expect(find.text('NAVIGASI'), findsOneWidget);

    tester.binding.focusManager.primaryFocus?.unfocus();
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pump();
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pumpAndSettle();

    expect(find.text('NAVIGASI'), findsNothing);
    expect(tester.binding.focusManager.primaryFocus, isNotNull);
    expect(tester.takeException(), isNull);
  });

  testWidgets('editorial menu closes with Escape before any menu selection', (
    tester,
  ) async {
    await tester.pumpWidget(const MyApp());
    await tester.pumpAndSettle();
    final trigger = find.byKey(const ValueKey('editorial-menu'));
    await tester.tap(trigger);
    await tester.pumpAndSettle();
    expect(find.text('NAVIGASI'), findsOneWidget);

    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pumpAndSettle();

    expect(find.text('NAVIGASI'), findsNothing);
    expect(tester.binding.focusManager.primaryFocus, isNotNull);
    expect(tester.takeException(), isNull);
  });

  testWidgets('editorial menu close control meets 44px minimum target', (
    tester,
  ) async {
    await tester.pumpWidget(const MyApp());
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('editorial-menu')));
    await tester.pumpAndSettle();
    final closeButton = find.byTooltip('Tutup menu');
    expect(tester.getSize(closeButton).width, greaterThanOrEqualTo(44));
    expect(tester.getSize(closeButton).height, greaterThanOrEqualTo(44));
    expect(tester.takeException(), isNull);
  });

  testWidgets('project search and filter controls have separate boundaries', (
    tester,
  ) async {
    await tester.pumpWidget(const MyApp());
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('editorial-menu')));
    await tester.pumpAndSettle();

    final searchField = find.byKey(const ValueKey('editorial-project-search'));
    final filterField = find.byKey(const ValueKey('editorial-project-filter'));
    await tester.ensureVisible(filterField);
    final search = tester.getRect(searchField);
    final filter = tester.getRect(filterField);
    expect(filter.top - search.bottom, greaterThanOrEqualTo(8));
    expect(tester.takeException(), isNull);
  });

  testWidgets('project search survives navigation between sections', (
    tester,
  ) async {
    await tester.pumpWidget(const MyApp());
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('editorial-menu')));
    await tester.pumpAndSettle();

    final searchField = find.byKey(const ValueKey('editorial-project-search'));
    await tester.ensureVisible(searchField);
    await tester.enterText(searchField, 'no matching project');
    await tester.pumpAndSettle();
    final about = find.byKey(const ValueKey('editorial-navigation-about'));
    await tester.ensureVisible(about);
    await tester.tap(about);
    await tester.pumpAndSettle();
    await tester.tap(about);
    await tester.pumpAndSettle();
    final scrollView = tester.widget<SingleChildScrollView>(
      find.byKey(const ValueKey('portfolio-scroll-view')),
    );
    scrollView.controller!.jumpTo(0);
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('editorial-menu')));
    await tester.pumpAndSettle();

    await tester.ensureVisible(searchField);
    final search = tester.widget<TextField>(searchField);
    expect(search.controller!.text, 'no matching project');
    final projects = find.byKey(
      const ValueKey('editorial-navigation-projects'),
    );
    await tester.ensureVisible(projects);
    await tester.tap(projects);
    await tester.pumpAndSettle();
    await tester.tap(projects);
    await tester.pumpAndSettle();
    expect(find.textContaining('cocok dengan pencarian'), findsWidgets);
    final reset = find.byKey(const ValueKey('editorial-filter-reset'));
    expect(reset, findsOneWidget);
    await tester.ensureVisible(reset);
    await tester.tap(reset);
    await tester.pumpAndSettle();
    expect(find.text('Review/Redesign Smart Employee JSC'), findsNWidgets(4));
    expect(reset, findsNothing);
  });

  testWidgets('profile quote lives in About instead of over the portrait', (
    tester,
  ) async {
    await tester.pumpWidget(const MyApp());
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('profile-quote-bubble')), findsOneWidget);
    expect(
      find.text('Langkah kecil hari ini membangun karya besar esok.'),
      findsOneWidget,
    );
    expect(find.text('Lulusan Sistem Informasi'), findsNWidgets(2));
    expect(find.text(profileSummary), findsNWidgets(2));
    expect(find.textContaining('Turning complex needs'), findsNothing);
    final quoteRect = tester.getRect(
      find.byKey(const ValueKey('profile-quote-bubble')),
    );
    final portraitRect = tester.getRect(
      find.byKey(const ValueKey('portrait-stage')),
    );
    expect(quoteRect.top, greaterThan(portraitRect.bottom));
    final surface = tester.widget<Container>(
      find.byKey(const ValueKey('profile-quote-surface')),
    );
    final decoration = surface.decoration! as BoxDecoration;
    expect(decoration.borderRadius, isNull);
    expect(decoration.boxShadow, isNull);
  });

  testWidgets('home introduction uses the active profile content', (
    tester,
  ) async {
    await tester.pumpWidget(const MyApp());
    await tester.pumpAndSettle();

    expect(find.text('Lulusan Sistem Informasi'), findsNWidgets(2));
    expect(find.text(profileSummary), findsNWidgets(2));
    expect(
      find.text('Merancang pengalaman digital yang berguna.'),
      findsNothing,
    );
  });

  testWidgets('empty featured work offers a reset action', (tester) async {
    await tester.pumpWidget(const MyApp());
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('editorial-menu')));
    await tester.pumpAndSettle();
    final searchField = find.byKey(const ValueKey('editorial-project-search'));
    await tester.ensureVisible(searchField);
    await tester.enterText(searchField, 'no matching project');
    await tester.pumpAndSettle();
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pumpAndSettle();

    expect(find.textContaining('cocok dengan pencarian'), findsWidgets);
    final reset = find.byKey(const ValueKey('editorial-filter-reset'));
    await tester.ensureVisible(reset);
    await tester.tap(reset);
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('editorial-filter-reset')), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'contact actions contrast with the inverted band in both themes',
    (tester) async {
      addTearDown(tester.platformDispatcher.clearPlatformBrightnessTestValue);

      for (final brightness in [Brightness.light, Brightness.dark]) {
        tester.platformDispatcher.platformBrightnessTestValue = brightness;
        await tester.pumpWidget(const MyApp());
        await tester.pumpAndSettle();

        final cvLabel = find.text('Buka CV').last;
        final expected = Theme.of(tester.element(cvLabel)).colorScheme.surface;
        final cv = tester.widget<OutlinedButton>(
          find.ancestor(of: cvLabel, matching: find.byType(OutlinedButton)),
        );
        final copyEmail = tester.widget<TextButton>(
          find.ancestor(
            of: find.text('Salin email'),
            matching: find.byType(TextButton),
          ),
        );
        final linkedIn = tester.widget<TextButton>(
          find.ancestor(
            of: find.text('LinkedIn'),
            matching: find.byType(TextButton),
          ),
        );

        expect(cv.style?.foregroundColor?.resolve(const {}), expected);
        expect(copyEmail.style?.foregroundColor?.resolve(const {}), expected);
        expect(linkedIn.style?.foregroundColor?.resolve(const {}), expected);

        await tester.pumpWidget(const SizedBox.shrink());
      }
    },
  );

  testWidgets(
    'home scroll reveals marquee behind a shrinking pinned portrait',
    (tester) async {
      tester.view.physicalSize = const Size(1440, 900);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(const MyApp());
      await tester.pumpAndSettle();
      final splash = find.byKey(const ValueKey('editorial-skip-splash'));
      if (splash.evaluate().isNotEmpty) {
        await tester.tap(splash);
        await tester.pumpAndSettle();
      }

      final viewport = tester.getRect(
        find.byKey(const ValueKey('portfolio-scroll-view')),
      );
      final stage = find.byKey(const ValueKey('portrait-stage'));
      final portrait = find.byKey(const ValueKey('portrait-static-image'));
      final marquee = find.byKey(const ValueKey('hero-scroll-marquee'));
      final initialStage = tester.getRect(stage);
      final initialPortrait = tester.getRect(portrait);
      expect(initialStage.top, closeTo(viewport.top, 1));
      expect(initialStage.height, closeTo(viewport.height, 1));
      expect(tester.widget<Opacity>(marquee).opacity, 0);

      await tester.drag(
        find.byKey(const ValueKey('portfolio-scroll-view')),
        Offset(0, -initialStage.height * .65),
      );
      await tester.pumpAndSettle();

      final scrolledStage = tester.getRect(stage);
      final scrolledPortrait = tester.getRect(portrait);
      expect(scrolledStage.top, closeTo(initialStage.top, 1));
      expect(scrolledStage.height, closeTo(initialStage.height, 1));
      expect(scrolledPortrait.height, lessThan(initialPortrait.height * .9));
      expect(tester.widget<Opacity>(marquee).opacity, greaterThan(.5));
      final renderState = tester
          .widget<PortraitRenderer>(find.byType(PortraitRenderer))
          .state;
      expect(renderState.portraitWidth, closeTo(scrolledPortrait.width, 1));
      expect(renderState.portraitLeft, closeTo(scrolledPortrait.left, 1));
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('single-page layout fits phone, tablet, and desktop widths', (
    tester,
  ) async {
    addTearDown(() async => tester.binding.setSurfaceSize(null));

    for (final width in [320.0, 390.0, 760.0, 1024.0, 1440.0]) {
      await tester.binding.setSurfaceSize(Size(width, 800));
      await tester.pumpWidget(const MyApp());
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('editorial-home')), findsOneWidget);
      expect(tester.takeException(), isNull, reason: 'viewport width $width');
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pumpAndSettle();
    }
  });

  testWidgets('navigation menu reflows and scrolls at phone width', (
    tester,
  ) async {
    addTearDown(() async => tester.binding.setSurfaceSize(null));
    await tester.binding.setSurfaceSize(const Size(320, 568));
    await tester.pumpWidget(const MyApp());
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('editorial-menu')));
    await tester.pumpAndSettle();

    for (final id in [
      'home',
      'projects',
      'about',
      'skills',
      'career',
      'contact',
    ]) {
      expect(find.byKey(ValueKey('editorial-navigation-$id')), findsOneWidget);
    }
    final filter = find.byKey(const ValueKey('editorial-project-filter'));
    await tester.ensureVisible(filter);
    expect(tester.getRect(filter).right, lessThanOrEqualTo(320));
    expect(tester.takeException(), isNull);
  });
}
