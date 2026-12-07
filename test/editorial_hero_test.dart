import 'dart:math' as math;
import 'dart:math' show pow;

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wryck_porto/main.dart';
import 'package:wryck_porto/models/portfolio_models.dart';
import 'package:wryck_porto/theme/editorial_theme.dart';
import 'package:wryck_porto/widgets/editorial/editorial_hero.dart';
import 'package:wryck_porto/widgets/editorial/portrait_renderer.dart';
import 'package:wryck_porto/widgets/profile_quote_bubble.dart';

void main() {
  Future<void> mount(
    WidgetTester tester, {
    bool reduced = false,
    Size viewport = const Size(390, 844),
    ValueNotifier<PortraitSettings>? settings,
  }) async {
    final settingsValue = settings ?? ValueNotifier(const PortraitSettings());
    await tester.pumpWidget(
      MaterialApp(
        theme: EditorialTheme.build(Brightness.light),
        home: MediaQuery(
          data: MediaQueryData(size: viewport, disableAnimations: reduced),
          child: Scaffold(
            body: SingleChildScrollView(
              child: ValueListenableBuilder<PortraitSettings>(
                valueListenable: settingsValue,
                builder: (context, value, _) => EditorialHero(
                  language: PortfolioLanguage.id,
                  brightness: Brightness.light,
                  active: true,
                  settings: value,
                  onSettingsChanged: (next) => settingsValue.value = next,
                ),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 300));
  }

  testWidgets('shared toga setting pins and restores portrait asset', (
    tester,
  ) async {
    final settings = ValueNotifier(const PortraitSettings());
    addTearDown(settings.dispose);
    await mount(tester, settings: settings);
    final portrait = find.byKey(const ValueKey('portrait-static-image'));
    settings.value = settings.value.copyWith(togaPinned: true);
    await tester.pump();
    expect(
      (tester.widget<Image>(portrait).image as AssetImage).assetName,
      'assets/redesign/editorial_teal/depth-study/toga-v4/portrait-toga.png',
    );
    settings.value = settings.value.copyWith(togaPinned: false);
    await tester.pump();
    expect(
      (tester.widget<Image>(portrait).image as AssetImage).assetName,
      'assets/redesign/editorial_teal/portraits/portrait-color.png',
    );
  });

  testWidgets(
    'narrow phone quiet home keeps identity and project index in viewport',
    (tester) async {
      const viewport = Size(320, 568);
      tester.view.physicalSize = viewport;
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

      final identity = find.byKey(
        const ValueKey('quiet-editorial-identity-name'),
      );
      final projectIndex = find.byKey(
        const ValueKey('quiet-project-index-heading'),
      );
      expect(identity, findsOneWidget);
      expect(projectIndex, findsOneWidget);

      final identityRect = tester.getRect(identity);
      expect(identityRect.left, greaterThanOrEqualTo(0));
      expect(identityRect.right, lessThanOrEqualTo(viewport.width));
      await tester.ensureVisible(projectIndex);
      await tester.pumpAndSettle();
      final projectIndexRect = tester.getRect(projectIndex);
      expect(projectIndexRect.left, greaterThanOrEqualTo(0));
      expect(projectIndexRect.right, lessThanOrEqualTo(viewport.width));
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('hovering anywhere on rendered portrait reveals toga', (
    tester,
  ) async {
    const viewports = [Size(1024, 600)];
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    for (final viewport in viewports) {
      tester.view.physicalSize = viewport;
      await mount(tester, viewport: viewport);
      final stage = tester.getRect(
        find.byKey(const ValueKey('portrait-stage')),
      );
      expect(find.byKey(const ValueKey('portrait-outfit')), findsNothing);
      final portraitWidth = math.min(stage.height * .75, stage.width - 48);
      final portraitHeight = portraitWidth * 4 / 3;
      final centered = viewport.width < 560 || viewport.width >= 1080;
      final photo = Rect.fromLTWH(
        centered
            ? stage.left + (stage.width - portraitWidth) / 2
            : stage.right - portraitWidth,
        stage.bottom - portraitHeight,
        portraitWidth,
        portraitHeight,
      );
      final fallbackRect = tester.getRect(
        find.byKey(const ValueKey('portrait-static-image')),
      );
      expect(fallbackRect.left, closeTo(photo.left, 1));
      expect(fallbackRect.width, closeTo(portraitWidth, 1));
      final image = find.byKey(const ValueKey('portrait-static-image'));
      final togaAsset =
          'assets/redesign/editorial_teal/depth-study/toga-v4/portrait-toga.png';
      final suitAsset =
          'assets/redesign/editorial_teal/portraits/portrait-color.png';

      final mouse = TestPointer(1, PointerDeviceKind.mouse);
      await tester.sendEventToBinding(
        mouse.hover(Offset(photo.left - 1, photo.center.dy)),
      );
      await tester.pump();
      expect(
        (tester.widget<Image>(image).image as AssetImage).assetName,
        suitAsset,
        reason: 'outside photo at $viewport must not reveal toga',
      );

      for (final point in [
        photo.center,
        Offset(photo.center.dx, photo.top + photo.height * .88),
        Offset(photo.left + 1, photo.top + photo.height * .55),
      ]) {
        await tester.sendEventToBinding(mouse.hover(point));
        await tester.pump();
        expect(
          (tester.widget<Image>(image).image as AssetImage).assetName,
          togaAsset,
          reason: 'photo point $point at $viewport should reveal toga',
        );
      }
      await tester.sendEventToBinding(
        mouse.hover(Offset(photo.left - 1, photo.center.dy)),
      );
      await tester.pump();
      expect(
        (tester.widget<Image>(image).image as AssetImage).assetName,
        suitAsset,
        reason: 'pointer exit at $viewport should restore suit',
      );

      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump();
    }
  });

  testWidgets('liquid trail receives stage-normalized mouse pointer', (
    tester,
  ) async {
    const viewport = Size(1024, 600);
    tester.view.physicalSize = viewport;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final settings = ValueNotifier(const PortraitSettings());
    addTearDown(settings.dispose);
    await mount(tester, viewport: viewport, settings: settings);

    final stage = tester.getRect(find.byKey(const ValueKey('portrait-stage')));
    final portraitWidth = math.min(stage.height * .75, stage.width - 48);
    final photoLeft = stage.right - portraitWidth;
    final pointer = Offset(
      photoLeft + portraitWidth / 2,
      stage.top + stage.height * .25,
    );
    final mouse = TestPointer(11, PointerDeviceKind.mouse);
    await tester.sendEventToBinding(mouse.hover(pointer));
    await tester.pump();

    final state = tester
        .widget<PortraitRenderer>(find.byType(PortraitRenderer))
        .state;
    expect(state.pose.dx, closeTo(0, .01));
    expect(
      state.liquidPointer.dx,
      closeTo((pointer.dx - stage.left) / stage.width, .01),
    );
    expect(
      state.liquidPointer.dy,
      closeTo(1 - (pointer.dy - stage.top) / stage.height, .01),
    );
    expect(state.liquidPointer.dx, greaterThan(.7));
    expect(state.liquidPointer.dy, closeTo(.75, .01));
  });

  testWidgets('touch updates portrait while retaining vertical scroll', (
    tester,
  ) async {
    final settings = ValueNotifier(const PortraitSettings());
    addTearDown(settings.dispose);
    await mount(tester, settings: settings);
    final stage = find.byKey(const ValueKey('portrait-stage'));
    final gesture = await tester.startGesture(tester.getCenter(stage));
    await gesture.moveBy(const Offset(50, -100));
    await tester.pump();
    expect(
      tester.widget<PortraitRenderer>(find.byType(PortraitRenderer)).state.pose,
      isNot(Offset.zero),
    );
    await gesture.up();
    await tester.pumpAndSettle();
    expect(tester.getTopLeft(stage).dy, lessThan(0));
  });

  testWidgets('reduced motion keeps manual toga setting available', (
    tester,
  ) async {
    final settings = ValueNotifier(
      const PortraitSettings(motionEnabled: false, liquidEnabled: false),
    );
    addTearDown(settings.dispose);
    await mount(tester, reduced: true, settings: settings);
    settings.value = settings.value.copyWith(togaPinned: true);
    await tester.pump();
    expect(settings.value.togaPinned, isTrue);
    final portrait = tester.widget<Image>(
      find.byKey(const ValueKey('portrait-static-image')),
    );
    expect(
      (portrait.image as AssetImage).assetName,
      'assets/redesign/editorial_teal/depth-study/toga-v4/portrait-toga.png',
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('portrait remains visible without a control dock', (
    tester,
  ) async {
    await mount(tester);
    expect(find.byKey(const ValueKey('portrait-stage')), findsOneWidget);
    expect(find.byKey(const ValueKey('portrait-outfit')), findsNothing);
    expect(find.byKey(const ValueKey('portrait-motion')), findsNothing);
    expect(find.byKey(const ValueKey('portrait-liquid')), findsNothing);
  });

  testWidgets('poster portrait semantic label has no duplicate visible name', (
    tester,
  ) async {
    await mount(tester);
    expect(
      find.bySemanticsLabel(RegExp('Muhammad Varian Warrick')),
      findsOneWidget,
    );
    expect(find.text('Muhammad Varian Warrick'), findsNothing);
    expect(find.byKey(const ValueKey('portrait-stage')), findsOneWidget);
  });

  testWidgets('portrait semantics follows shared toga setting', (tester) async {
    final settings = ValueNotifier(const PortraitSettings());
    addTearDown(settings.dispose);
    await mount(tester, reduced: true, settings: settings);
    expect(
      find.bySemanticsLabel(RegExp('Portrait mengenakan jas')),
      findsOneWidget,
    );
    settings.value = settings.value.copyWith(togaPinned: true);
    await tester.pump();
    expect(find.bySemanticsLabel(RegExp('hasil edit AI')), findsOneWidget);
  });

  double contrastRatio(Color foreground, Color background) {
    double channel(int value) {
      final normalized = value / 255;
      return normalized <= .04045
          ? normalized / 12.92
          : pow((normalized + .055) / 1.055, 2.4).toDouble();
    }

    double luminance(Color color) =>
        .2126 * channel((color.r * 255).round()) +
        .7152 * channel((color.g * 255).round()) +
        .0722 * channel((color.b * 255).round());
    final values = [luminance(foreground), luminance(background)]..sort();
    return (values[1] + .05) / (values[0] + .05);
  }

  testWidgets('both editorial themes keep token contrast pairings readable', (
    tester,
  ) async {
    for (final brightness in Brightness.values) {
      final style = EditorialTheme.build(
        brightness,
      ).extension<EditorialStyle>()!;
      expect(
        contrastRatio(style.ink, style.paper),
        greaterThanOrEqualTo(4.5),
        reason: 'primary copy on paper in ${brightness.name} theme',
      );
      expect(
        contrastRatio(style.onLime, style.lime),
        greaterThanOrEqualTo(4.5),
      );
      expect(
        contrastRatio(style.secondaryAccent, style.darkOlive),
        greaterThanOrEqualTo(4.5),
      );
      final statsLabel = brightness == Brightness.dark
          ? style.onLime
          : style.lime;
      expect(
        contrastRatio(statsLabel, style.ink),
        greaterThanOrEqualTo(4.5),
        reason: 'stats label on band in ${brightness.name} theme',
      );
    }
  });

  testWidgets('hero centers portrait and keeps actions in viewport', (
    tester,
  ) async {
    const viewport = Size(390, 844);
    tester.view.physicalSize = viewport;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await mount(tester, viewport: viewport);
    final stage = tester.getRect(find.byKey(const ValueKey('portrait-stage')));
    final image = tester.getRect(
      find.byKey(const ValueKey('portrait-static-image')),
    );
    expect(image.right, closeTo(stage.right, 1));
    expect(image.bottom, closeTo(stage.bottom, 1));
    expect(
      tester.getRect(find.byKey(const ValueKey('portrait-stage'))).width,
      390,
    );
    expect(find.byKey(const ValueKey('portrait-outfit')), findsNothing);
    expect(find.byKey(const ValueKey('portrait-motion')), findsNothing);
    expect(find.byKey(const ValueKey('portrait-liquid')), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('static portrait fallback fits narrow viewport without dock', (
    tester,
  ) async {
    const viewport = Size(320, 568);
    tester.view.physicalSize = viewport;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await mount(tester, viewport: viewport);
    expect(find.byKey(const ValueKey('portrait-static-image')), findsOneWidget);
    final stage = tester.getRect(find.byKey(const ValueKey('portrait-stage')));
    final portrait = tester.getRect(
      find.byKey(const ValueKey('portrait-static-image')),
    );
    expect((portrait.bottom - stage.bottom).abs(), lessThan(1));
    expect(stage.width, viewport.width);
    expect(find.byKey(const ValueKey('portrait-motion')), findsNothing);
    expect(find.byKey(const ValueKey('portrait-outfit')), findsNothing);
    expect(find.byKey(const ValueKey('portrait-liquid')), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('profile quote rotation stops when reduced motion is enabled', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: EditorialTheme.build(Brightness.light),
        home: MediaQuery(
          data: const MediaQueryData(disableAnimations: true),
          child: const Scaffold(
            body: ProfileQuoteBubble(language: PortfolioLanguage.id),
          ),
        ),
      ),
    );
    await tester.pump(const Duration(seconds: 9));

    expect(
      find.text('Langkah kecil hari ini membangun karya besar esok.'),
      findsOneWidget,
    );
    expect(find.text('Terus belajar, terus bertumbuh.'), findsNothing);
  });
}
