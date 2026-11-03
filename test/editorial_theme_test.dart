import 'dart:math' show pow;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wryck_porto/theme/editorial_theme.dart';
import 'package:wryck_porto/theme/moru_theme.dart';
import 'package:wryck_porto/widgets/document_shell.dart';
import 'package:wryck_porto/widgets/editorial/editorial_chapters.dart';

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
  testWidgets('accessible navigation keeps marquee still while scrolling', (
    tester,
  ) async {
    final controller = ScrollController();
    addTearDown(controller.dispose);
    await tester.pumpWidget(
      MaterialApp(
        theme: EditorialTheme.build(Brightness.light),
        home: MediaQuery(
          data: const MediaQueryData(
            size: Size(800, 600),
            accessibleNavigation: true,
          ),
          child: Scaffold(
            body: SingleChildScrollView(
              controller: controller,
              child: Column(
                children: [
                  EditorialMarquee(
                    items: const ['ONE', 'TWO'],
                    controller: controller,
                  ),
                  const SizedBox(height: 1200),
                ],
              ),
            ),
          ),
        ),
      ),
    );
    final item = find.text('ONE').first;
    final before = tester.getTopLeft(item).dx;
    controller.jumpTo(100);
    await tester.pump();
    expect(tester.getTopLeft(item).dx, before);
  });

  testWidgets('editorial gateway supports keyboard activation', (tester) async {
    var opened = false;
    await tester.pumpWidget(
      MaterialApp(
        theme: EditorialTheme.build(Brightness.light),
        home: Scaffold(
          body: SingleChildScrollView(
            child: EditorialGateways(
              en: true,
              onOpenWork: () => opened = true,
              onOpenPersonal: () {},
            ),
          ),
        ),
      ),
    );
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pump();
    expect(opened, isTrue);
  });

  testWidgets('public scope follows brightness without changing parent theme', (
    tester,
  ) async {
    for (final brightness in Brightness.values) {
      await tester.pumpWidget(
        MaterialApp(
          theme: MoruTheme.build(brightness),
          home: Column(
            children: [
              Builder(
                builder: (context) => Text(
                  Theme.of(context).extension<EditorialStyle>() == null
                      ? 'admin unchanged'
                      : 'wrong scope',
                ),
              ),
              Expanded(
                child: EditorialThemeScope(
                  child: Builder(
                    builder: (context) {
                      final theme = Theme.of(context);
                      return ColoredBox(
                        key: const ValueKey('public-surface'),
                        color: theme.scaffoldBackgroundColor,
                        child: TextButton(
                          onPressed: () {},
                          child: Text(
                            'Public action',
                            style: TextStyle(color: theme.colorScheme.primary),
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ),
            ],
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('admin unchanged'), findsOneWidget);
      final surface = tester.widget<ColoredBox>(
        find.byKey(const ValueKey('public-surface')),
      );
      final dark = brightness == Brightness.dark;
      expect(surface.color, Color(dark ? 0xff111112 : 0xfff4f4ed));
      final theme = Theme.of(tester.element(find.byType(TextButton)));
      final text = tester.widget<Text>(find.text('Public action'));
      expect(text.style!.color, Color(dark ? 0xffb2c73a : 0xff386b00));
      expect(theme.colorScheme.secondary, const Color(0xffd2ff00));
      expect(theme.colorScheme.onSecondary, const Color(0xff111112));
      final outline = theme.colorScheme.outline;
      expect(outline, Color(dark ? 0xff7c8175 : 0xff73766b));
      expect(
        _contrastRatio(outline, surface.color),
        greaterThanOrEqualTo(3),
        reason: 'outline contrast in ${brightness.name} theme',
      );
      expect(
        _contrastRatio(
          theme.colorScheme.onSecondary,
          theme.colorScheme.secondary,
        ),
        greaterThanOrEqualTo(4.5),
        reason: 'secondary button text contrast in ${brightness.name} theme',
      );
      final highlightText = Text(
        'user-centered',
        style: TextStyle(color: theme.extension<EditorialStyle>()!.onLime),
      );
      expect(
        _contrastRatio(
          highlightText.style!.color!,
          theme.extension<EditorialStyle>()!.lime,
        ),
        greaterThanOrEqualTo(4.5),
        reason: 'highlight text on lime fill in ${brightness.name} theme',
      );
      expect(theme.textTheme.displayMedium?.fontFamily, 'Mona Sans');
      expect(theme.textTheme.headlineMedium?.fontFamily, 'Mona Sans');
      expect(theme.textTheme.bodyLarge?.fontFamily, 'Mona Sans');
      final rect = tester.getRect(find.byType(TextButton));
      expect(rect.height, greaterThanOrEqualTo(44));
    }
  });

  testWidgets('editorial text roles meet contrast on opaque chapter surfaces', (
    tester,
  ) async {
    for (final brightness in Brightness.values) {
      await tester.pumpWidget(
        MaterialApp(
          theme: EditorialTheme.build(brightness),
          home: Scaffold(
            body: SingleChildScrollView(
              child: EditorialStats(
                en: false,
                stats: const [
                  EditorialStat('9', 'PROYEK', 'PROJECTS'),
                  EditorialStat('1', 'INTERNSHIP', 'INTERNSHIP'),
                  EditorialStat('5', 'SERTIFIKASI', 'CERTIFICATES'),
                ],
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      final theme = EditorialTheme.build(brightness);
      final colors = theme.extension<EditorialStyle>()!;
      final labels = tester.widgetList<Text>(
        find.byWidgetPredicate(
          (widget) => widget is Text && widget.data == 'PROYEK',
        ),
      );
      expect(labels, isNotEmpty);
      for (final label in labels) {
        expect(
          _contrastRatio(label.style!.color!, colors.ink),
          greaterThanOrEqualTo(4.5),
          reason: 'EditorialStats label on band in ${brightness.name} theme',
        );
      }
      final footnote = tester.widget<Text>(
        find.text('Berdasarkan arsip portofolio saat ini.'),
      );
      final footnoteColor = brightness == Brightness.dark
          ? footnote.style!.color!
          : _composite(footnote.style!.color!, colors.ink);
      expect(
        _contrastRatio(footnoteColor, colors.ink),
        greaterThanOrEqualTo(4.5),
        reason: 'EditorialStats footnote in ${brightness.name} theme',
      );
    }
  });

  testWidgets('EditorialGallery photo semantics describe each portrait', (
    tester,
  ) async {
    final scrollController = ScrollController();
    addTearDown(scrollController.dispose);
    await tester.pumpWidget(
      MaterialApp(
        theme: EditorialTheme.build(Brightness.dark),
        home: Scaffold(
          body: SingleChildScrollView(
            child: EditorialGallery(
              en: false,
              scrollController: scrollController,
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    final semantics = tester.ensureSemantics();
    try {
      for (final image in tester.widgetList<Image>(find.byType(Image))) {
        expect(
          image.semanticLabel,
          isNotEmpty,
          reason: 'gallery portrait should have a useful accessible label',
        );
      }
      expect(tester.widgetList<Image>(find.byType(Image)), hasLength(3));
    } finally {
      semantics.dispose();
    }
  });

  testWidgets('EditorialGallery text matches paper/ink mode pairing', (
    tester,
  ) async {
    final scrollController = ScrollController();
    addTearDown(scrollController.dispose);
    for (final brightness in Brightness.values) {
      await tester.pumpWidget(
        MaterialApp(
          theme: EditorialTheme.build(brightness),
          home: Scaffold(
            body: SingleChildScrollView(
              child: EditorialGallery(
                en: false,
                scrollController: scrollController,
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      final colors = EditorialTheme.build(
        brightness,
      ).extension<EditorialStyle>()!;
      final label = tester.widgetList<Text>(find.text('MOMEN PILIHAN')).first;
      expect(
        _contrastRatio(label.style!.color!, colors.paper),
        greaterThanOrEqualTo(4.5),
        reason: 'gallery metadata/paper pairing in ${brightness.name} theme',
      );
    }
  });

  testWidgets(
    'EditorialManifesto text contrasts against olive in both themes',
    (tester) async {
      tester.view.physicalSize = const Size(1200, 900);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      const summary = 'Readable project summary for contrast verification.';
      final scrollController = ScrollController();
      addTearDown(scrollController.dispose);

      for (final brightness in Brightness.values) {
        await tester.pumpWidget(
          MaterialApp(
            theme: EditorialTheme.build(brightness),
            home: Scaffold(
              body: SingleChildScrollView(
                child: EditorialManifesto(
                  en: false,
                  scrollController: scrollController,
                  headline: 'Information Systems graduate',
                  summary: summary,
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        final colors = EditorialTheme.build(
          brightness,
        ).extension<EditorialStyle>()!;
        final statement = tester
            .widgetList<RichText>(find.byType(RichText))
            .firstWhere(
              (richText) => richText.text.toPlainText().contains(
                'Saya merancang dan membangun',
              ),
            );
        final statementBackground = brightness == Brightness.dark
            ? colors.darkOlive
            : colors.paper;
        expect(
          _contrastRatio(
            brightness == Brightness.dark
                ? statement.text.style!.color!
                : _composite(statement.text.style!.color!, statementBackground),
            statementBackground,
          ),
          greaterThanOrEqualTo(4.5),
          reason: 'manifesto statement on olive in ${brightness.name} theme',
        );
        for (final copy in [summary, 'JAKARTA / 2026', 'KAMPUS / 2026']) {
          final text = tester.widget<Text>(find.text(copy));
          final renderedColor = brightness == Brightness.dark
              ? text.style!.color!
              : _composite(text.style!.color!, colors.darkOlive);
          expect(
            _contrastRatio(renderedColor, colors.darkOlive),
            greaterThanOrEqualTo(4.5),
            reason: '$copy on dark olive in ${brightness.name} theme',
          );
        }
      }
    },
  );

  testWidgets('EditorialStats footnote contrasts on both theme bands', (
    tester,
  ) async {
    for (final brightness in Brightness.values) {
      await tester.pumpWidget(
        MaterialApp(
          theme: EditorialTheme.build(brightness),
          home: Scaffold(
            body: SingleChildScrollView(
              child: EditorialStats(
                en: false,
                stats: const [
                  EditorialStat('9', 'PROYEK', 'PROJECTS'),
                  EditorialStat('1', 'INTERNSHIP', 'INTERNSHIP'),
                  EditorialStat('5', 'SERTIFIKASI', 'CERTIFICATES'),
                ],
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      final colors = EditorialTheme.build(
        brightness,
      ).extension<EditorialStyle>()!;
      final footnote = tester.widget<Text>(
        find.text('Berdasarkan arsip portofolio saat ini.'),
      );
      final footnoteColor = brightness == Brightness.dark
          ? footnote.style!.color!
          : _composite(footnote.style!.color!, colors.ink);
      expect(
        _contrastRatio(footnoteColor, colors.ink),
        greaterThanOrEqualTo(4.5),
        reason: 'EditorialStats footnote in ${brightness.name} theme',
      );
    }
  });

  testWidgets('EditorialGateways subtitles preserve image contrast', (
    tester,
  ) async {
    for (final brightness in Brightness.values) {
      await tester.pumpWidget(
        MaterialApp(
          theme: EditorialTheme.build(brightness),
          home: Scaffold(
            body: SingleChildScrollView(
              child: EditorialGateways(
                en: false,
                onOpenWork: () {},
                onOpenPersonal: () {},
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      final colors = EditorialTheme.build(
        brightness,
      ).extension<EditorialStyle>()!;
      final workSubtitle = tester.widget<Text>(
        find.text('Proyek, internship, dan proses di baliknya.'),
      );
      final workForeground = colors.ink;
      expect(
        workSubtitle.style!.color,
        workForeground,
        reason: 'work subtitle uses opaque ink over photo card',
      );
      expect(
        _contrastRatio(workSubtitle.style!.color!, colors.paper),
        greaterThanOrEqualTo(4.5),
        reason: 'work subtitle on paper in ${brightness.name} theme',
      );
      final personalSubtitle = tester.widget<Text>(
        find.text('Momen, tempat, dan sosok di balik karya.'),
      );
      final personalTitle = tester.widget<Text>(find.text('PERSONAL'));
      expect(
        personalSubtitle.style!.color!.a,
        1,
        reason: 'personal subtitle must not blend with gateway photo',
      );
      expect(
        personalTitle.style!.color!.a,
        1,
        reason: 'personal gateway title must not blend with gateway photo',
      );
      final image = tester.widget<AnimatedOpacity>(
        find
            .ancestor(
              of: find.byWidgetPredicate(
                (widget) =>
                    widget is Image &&
                    (widget.image as AssetImage).assetName.contains(
                      'IMG-20260628-WA0039',
                    ),
              ),
              matching: find.byType(AnimatedOpacity),
            )
            .first,
      );
      expect(
        image.opacity,
        lessThanOrEqualTo(.28),
        reason: 'gateway photography preserves subtitle text contrast',
      );
      const titleBackground = Color(0xff282c20);
      expect(
        _contrastRatio(personalTitle.style!.color!, titleBackground),
        greaterThanOrEqualTo(4.5),
        reason:
            'personal title on its foreground surface in ${brightness.name} theme',
      );
    }
  });

  testWidgets('editorial CTA chapter and button foregrounds meet contrast', (
    tester,
  ) async {
    for (final brightness in Brightness.values) {
      await tester.pumpWidget(
        MaterialApp(
          theme: EditorialTheme.build(brightness),
          home: Scaffold(
            body: SingleChildScrollView(
              child: EditorialCta(
                en: false,
                onViewProjects: () {},
                onOpenCv: () {},
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      const panel = Color(0xff111112);
      final chapterLabel = tester.widget<Text>(find.text('(06) PROSES'));
      expect(
        _contrastRatio(chapterLabel.style!.color!, const Color(0xff111112)),
        greaterThanOrEqualTo(4.5),
        reason: 'chapter label on dark inset panel in ${brightness.name} theme',
      );
      final richHeadlineFinder = find.byWidgetPredicate(
        (widget) =>
            widget is RichText &&
            widget.text.toPlainText().contains('DARI IDE'),
      );
      final richHeadline = tester.widget<RichText>(richHeadlineFinder);
      expect(richHeadline.text.style!.color, isNotNull);
      final sourceSpan =
          (richHeadline.text as TextSpan).children!.first as TextSpan;
      expect(
        _contrastRatio(sourceSpan.style!.color!, const Color(0xff111112)),
        greaterThanOrEqualTo(4.5),
        reason: 'CTA headline glyphs on dark panel in ${brightness.name} theme',
      );
      final cvButton = tester.widget<OutlinedButton>(
        find.byKey(const ValueKey('editorial-cta-cv')),
      );
      expect(
        _contrastRatio(
          cvButton.style!.foregroundColor!.resolve(const {})!,
          panel,
        ),
        greaterThanOrEqualTo(4.5),
        reason: 'outlined CTA on lime in ${brightness.name} theme',
      );
      final workButton = tester.widget<FilledButton>(
        find.byKey(const ValueKey('editorial-cta-work')),
      );
      final buttonForeground = workButton.style!.foregroundColor!.resolve(
        const {},
      )!;
      expect(
        _contrastRatio(buttonForeground, const Color(0xff111112)),
        greaterThanOrEqualTo(4.5),
        reason: 'CTA button text on ink in ${brightness.name} theme',
      );
    }
  });

  testWidgets('EditorialCTA foregrounds contrast on its ink panel', (
    tester,
  ) async {
    for (final brightness in Brightness.values) {
      await tester.pumpWidget(
        MaterialApp(
          theme: EditorialTheme.build(brightness),
          home: Scaffold(
            body: SingleChildScrollView(
              child: EditorialCta(
                en: false,
                onViewProjects: () {},
                onOpenCv: () {},
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      const panel = Color(0xff111112);
      final body = tester.widget<Text>(
        find.text(
          'Portofolio hanya berguna kalau menunjukkan cara berpikir di balik karyanya. Mulai dari proyek, lalu prosesnya.',
        ),
      );
      expect(
        _contrastRatio(body.style!.color!, const Color(0xff111112)),
        greaterThanOrEqualTo(4.5),
        reason: 'CTA body on ink panel in ${brightness.name} theme',
      );
      final headline = tester.widget<RichText>(
        find.byWidgetPredicate(
          (widget) =>
              widget is RichText &&
              widget.text.toPlainText().contains('DARI IDE'),
        ),
      );
      final firstSpan = (headline.text as TextSpan).children!.first as TextSpan;
      expect(
        _contrastRatio(firstSpan.style!.color!, panel),
        greaterThanOrEqualTo(4.5),
        reason: 'CTA headline on ink panel in ${brightness.name} theme',
      );
      final outlined = tester.widget<OutlinedButton>(
        find.byKey(const ValueKey('editorial-cta-cv')),
      );
      expect(
        _contrastRatio(
          outlined.style!.foregroundColor!.resolve(const {})!,
          const Color(0xff111112),
        ),
        greaterThanOrEqualTo(4.5),
        reason: 'CTA outlined button on lime in ${brightness.name} theme',
      );
    }
  });

  testWidgets('EditorialCTA portrait fills larger desktop frame', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1024, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      MaterialApp(
        theme: EditorialTheme.build(Brightness.light),
        home: Scaffold(
          body: SingleChildScrollView(
            child: EditorialCta(
              en: false,
              onViewProjects: () {},
              onOpenCv: () {},
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    final portrait = find.byKey(const ValueKey('editorial-cta-portrait'));
    expect(portrait, findsOneWidget);
    expect(tester.getSize(portrait).width, closeTo(184, 1));
    expect(tester.getSize(portrait).height, closeTo(210, 1));
    final image = tester.widget<Image>(
      find.descendant(of: portrait, matching: find.byType(Image)),
    );
    expect(image.fit, BoxFit.cover);
    expect(tester.takeException(), isNull);
  });

  testWidgets('EditorialGallery metadata contrasts against its paper surface', (
    tester,
  ) async {
    final scrollController = ScrollController();
    addTearDown(scrollController.dispose);
    await tester.pumpWidget(
      MaterialApp(
        theme: EditorialTheme.build(Brightness.dark),
        home: Scaffold(
          body: SingleChildScrollView(
            child: EditorialGallery(
              en: false,
              scrollController: scrollController,
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    final paperSurface = EditorialTheme.build(
      Brightness.dark,
    ).extension<EditorialStyle>()!.paper;
    for (final copy in [
      'MOMEN PILIHAN',
      'Contact sheet: tempat, proses, dan sosok di balik karya.',
      'JAKARTA / 2026',
      'Potret, 2025',
      'Perjalanan, 2026',
      '04  —  Poster, 2026',
    ]) {
      final text = tester.widgetList<Text>(find.text(copy)).first;
      expect(
        _contrastRatio(text.style!.color!, paperSurface),
        greaterThanOrEqualTo(4.5),
        reason: '$copy on gallery paper surface in dark theme',
      );
    }

    final frameCaption = tester
        .widgetList<Text>(find.text('Perjalanan, 2026'))
        .first;
    expect(
      _contrastRatio(frameCaption.style!.color!, paperSurface),
      greaterThanOrEqualTo(4.5),
      reason: 'gallery frame caption on paper surface in dark theme',
    );
  });

  testWidgets('editorial shell uses available width and preserves scroll key', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1600, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    for (final editorial in [false, true]) {
      await tester.pumpWidget(
        MaterialApp(
          home: DocumentShell(
            editorial: editorial,
            child: const SizedBox(key: ValueKey('section'), height: 1200),
          ),
        ),
      );
      expect(
        tester.getSize(find.byKey(const ValueKey('section'))).width,
        editorial ? 1600 : 980,
      );
      expect(
        find.byKey(const ValueKey('portfolio-scroll-view')),
        findsOneWidget,
      );
      await tester.drag(
        find.byKey(const ValueKey('portfolio-scroll-view')),
        const Offset(0, -200),
      );
      await tester.pumpAndSettle();
      expect(
        tester.getTopLeft(find.byKey(const ValueKey('section'))).dy,
        lessThan(0),
      );
    }
  });
}
