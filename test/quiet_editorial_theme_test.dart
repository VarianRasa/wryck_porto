import 'dart:math' show pow;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wryck_porto/theme/quiet_editorial_theme.dart';

void main() {
  test('light and dark themes expose the quiet editorial palette', () {
    final light = QuietEditorialTheme.build(
      Brightness.light,
    ).extension<QuietEditorialTokens>()!;
    final dark = QuietEditorialTheme.build(
      Brightness.dark,
    ).extension<QuietEditorialTokens>()!;

    expect(light.canvas, const Color(0xfffdfdfc));
    expect(light.surface, const Color(0xffffffff));
    expect(light.textPrimary, const Color(0xff111111));
    expect(light.textSecondary, const Color(0xff5e5e5e));
    expect(light.textMuted, const Color(0xff737373));
    expect(light.borderSubtle, const Color(0xffebebea));
    expect(light.hover, const Color(0xfff3f3f1));
    expect(light.selection, const Color(0xffe8e8e4));
    expect(light.focus, const Color(0xff315ddb));
    expect(light.codeSurface, const Color(0xfff4f4f2));

    expect(dark.canvas, const Color(0xff151515));
    expect(dark.surface, const Color(0xff202020));
    expect(dark.textPrimary, const Color(0xfff4f4f2));
    expect(dark.textSecondary, const Color(0xffc6c6c2));
    expect(dark.textMuted, const Color(0xffb1b1ad));
    expect(dark.borderSubtle, const Color(0xff555550));
    expect(dark.hover, const Color(0xff292927));
    expect(dark.selection, const Color(0xff474742));
    expect(dark.focus, const Color(0xff9ab8ff));
    expect(dark.codeSurface, const Color(0xff242422));
  });

  test('primary, secondary, muted, and focus roles meet contrast targets', () {
    for (final brightness in Brightness.values) {
      final theme = QuietEditorialTheme.build(brightness);
      final tokens = theme.extension<QuietEditorialTokens>()!;

      expect(
        _contrastRatio(tokens.textPrimary, tokens.canvas),
        greaterThanOrEqualTo(4.5),
      );
      expect(
        _contrastRatio(tokens.textSecondary, tokens.canvas),
        greaterThanOrEqualTo(4.5),
      );
      expect(
        _contrastRatio(tokens.textMuted, tokens.canvas),
        greaterThanOrEqualTo(4.5),
      );
      expect(
        _contrastRatio(tokens.focus, tokens.canvas),
        greaterThanOrEqualTo(3),
      );
      expect(
        _contrastRatio(theme.colorScheme.onPrimary, theme.colorScheme.primary),
        greaterThanOrEqualTo(4.5),
      );
    }
  });

  test('quiet theme uses bundled Inter and the editorial type scale', () {
    final theme = QuietEditorialTheme.build(Brightness.light);

    expect(theme.textTheme.bodyMedium?.fontFamily, 'Inter');
    expect(theme.textTheme.bodyMedium?.fontSize, 14);
    expect(theme.textTheme.bodyMedium?.height, 20 / 14);
    expect(theme.textTheme.bodyLarge?.fontFamily, 'Inter');
    expect(theme.textTheme.bodyLarge?.fontSize, 14);
    expect(theme.textTheme.headlineSmall?.fontFamily, 'Inter');
    expect(theme.textTheme.headlineSmall?.fontSize, 16);
    expect(theme.textTheme.headlineLarge?.fontFamily, 'Inter');
    expect(theme.textTheme.headlineLarge?.fontSize, 24);
    expect(theme.textTheme.titleLarge?.fontFamily, 'Inter');
    expect(theme.textTheme.titleLarge?.fontSize, 14);
    expect(theme.cardTheme.elevation, 0);
    expect(theme.cardTheme.shadowColor, Colors.transparent);
  });

  testWidgets('token lookup fails clearly outside a quiet editorial theme', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(home: Scaffold(body: Text('No quiet theme'))),
    );

    final context = tester.element(find.text('No quiet theme'));
    expect(
      () => QuietEditorialTokens.of(context),
      throwsA(isA<FlutterError>()),
    );
  });

  testWidgets('page transitions snap when reduced motion is enabled', (
    tester,
  ) async {
    const child = Text('Destination');
    final route = MaterialPageRoute<void>(builder: (_) => child);
    const animation = AlwaysStoppedAnimation<double>(.5);
    Widget? transition;

    await tester.pumpWidget(
      MaterialApp(
        theme: QuietEditorialTheme.build(Brightness.light),
        home: MediaQuery(
          data: const MediaQueryData(disableAnimations: true),
          child: Builder(
            builder: (context) {
              transition = const QuietEditorialPageTransitionsBuilder()
                  .buildTransitions(
                    route,
                    context,
                    animation,
                    animation,
                    child,
                  );
              return transition!;
            },
          ),
        ),
      ),
    );

    expect(transition, same(child));
  });
}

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
