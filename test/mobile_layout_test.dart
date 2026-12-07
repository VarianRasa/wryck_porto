import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wryck_porto/main.dart';

void main() {
  testWidgets('quiet editorial home fits supported viewport widths', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    for (final viewport in [
      const Size(280, 568),
      const Size(320, 568),
      const Size(390, 844),
      const Size(760, 667),
      const Size(1024, 600),
      const Size(1440, 900),
    ]) {
      tester.view.physicalSize = viewport;
      await tester.pumpWidget(const MyApp());
      await tester.pumpAndSettle();

      final scrollView = tester.getRect(
        find.byKey(const ValueKey('portfolio-scroll-view')),
      );
      final content = tester.getRect(
        find.byKey(const ValueKey('quiet-editorial-content')),
      );
      expect(scrollView.width, viewport.width, reason: 'viewport $viewport');
      expect(content.left, greaterThanOrEqualTo(0), reason: '$viewport left');
      expect(
        content.right,
        lessThanOrEqualTo(viewport.width),
        reason: '$viewport right',
      );
      expect(tester.takeException(), isNull, reason: 'viewport $viewport');
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pumpAndSettle();
    }
  });

  testWidgets('home actions and project rows reflow at 200 percent text', (
    tester,
  ) async {
    const viewport = Size(320, 568);
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = viewport;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      MediaQuery(
        data: const MediaQueryData(
          size: viewport,
          textScaler: TextScaler.linear(2),
        ),
        child: const MyApp(),
      ),
    );
    await tester.pumpAndSettle();

    for (final key in [
      const ValueKey('quiet-editorial-identity-name'),
      const ValueKey('quiet-contact-cv'),
      const ValueKey('quiet-project-row-necliv-application'),
    ]) {
      final rect = tester.getRect(find.byKey(key));
      expect(rect.left, greaterThanOrEqualTo(0), reason: '$key left');
      expect(
        rect.right,
        lessThanOrEqualTo(viewport.width),
        reason: '$key right',
      );
    }
    expect(tester.takeException(), isNull);
  });

  testWidgets('detail route reflows long project copy at 320px', (
    tester,
  ) async {
    const viewport = Size(320, 568);
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = viewport;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      MediaQuery(
        data: const MediaQueryData(
          size: viewport,
          textScaler: TextScaler.linear(2),
        ),
        child: const MyApp(
          initialRoute: '/projects/necliv-application?lang=en',
        ),
      ),
    );
    await tester.pumpAndSettle();

    final title = find.text('Necliv Application').first;
    final rect = tester.getRect(title);
    expect(rect.left, greaterThanOrEqualTo(0));
    expect(rect.right, lessThanOrEqualTo(viewport.width));
    expect(tester.takeException(), isNull);
  });
}
