import 'dart:ui' show SemanticsAction;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wryck_porto/main.dart';
import 'package:wryck_porto/theme/quiet_editorial_theme.dart';

double _contrast(Color foreground, Color background) {
  final values = [foreground.computeLuminance(), background.computeLuminance()]
    ..sort();
  return (values.last + .05) / (values.first + .05);
}

void main() {
  testWidgets('quiet editorial text roles meet AA contrast in both themes', (
    tester,
  ) async {
    addTearDown(tester.platformDispatcher.clearPlatformBrightnessTestValue);

    for (final brightness in Brightness.values) {
      tester.platformDispatcher.platformBrightnessTestValue = brightness;
      await tester.pumpWidget(const MyApp());
      await tester.pumpAndSettle();
      final home = find.byKey(const ValueKey('quiet-editorial-home'));
      final theme = Theme.of(tester.element(home));
      final tokens = theme.extension<QuietEditorialTokens>()!;

      expect(theme.brightness, brightness);
      expect(
        _contrast(tokens.textPrimary, tokens.canvas),
        greaterThanOrEqualTo(4.5),
      );
      expect(
        _contrast(tokens.textSecondary, tokens.canvas),
        greaterThanOrEqualTo(4.5),
      );
      expect(
        _contrast(tokens.textMuted, tokens.canvas),
        greaterThanOrEqualTo(4.5),
      );
      await tester.pumpWidget(const SizedBox.shrink());
    }
  });

  testWidgets('project rows expose keyboard and semantic actions', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    try {
      await tester.pumpWidget(const MyApp());
      await tester.pumpAndSettle();

      final project = find.byKey(
        const ValueKey('quiet-project-row-necliv-application'),
      );
      expect(tester.widget<InkWell>(project).onTap, isNotNull);
      expect(
        tester
            .getSemantics(project)
            .getSemanticsData()
            .hasAction(SemanticsAction.tap),
        isTrue,
      );

      for (final key in [
        const ValueKey('quiet-language-id'),
        const ValueKey('quiet-language-en'),
        const ValueKey('quiet-theme-menu'),
        const ValueKey('quiet-contact-copy-email'),
        const ValueKey('quiet-contact-cv'),
        const ValueKey('quiet-contact-form'),
      ]) {
        final control = find.byKey(key);
        expect(tester.getSize(control).height, greaterThanOrEqualTo(44));
      }
    } finally {
      semantics.dispose();
    }
  });

  testWidgets('identity and project titles remain inside narrow viewports', (
    tester,
  ) async {
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    for (final width in [320.0, 390.0, 760.0, 1440.0]) {
      tester.view.physicalSize = Size(width, 800);
      tester.view.devicePixelRatio = 1;
      await tester.pumpWidget(const MyApp());
      await tester.pumpAndSettle();

      final page = tester.getRect(
        find.byKey(const ValueKey('quiet-editorial-content')),
      );
      expect(page.left, greaterThanOrEqualTo(0));
      expect(page.right, lessThanOrEqualTo(width));
      expect(tester.takeException(), isNull, reason: 'viewport width $width');
      await tester.pumpWidget(const SizedBox.shrink());
    }
  });
}
