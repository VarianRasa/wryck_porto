import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wryck_porto/controllers/portfolio_controller.dart';
import 'package:wryck_porto/screens/edit_panel_screen.dart';
import 'package:wryck_porto/services/firebase_portfolio_backend.dart';
import 'package:wryck_porto/theme/moru_theme.dart';
import 'package:wryck_porto/theme/quiet_editorial_theme.dart';
import 'package:wryck_porto/widgets/neumorphic_surface.dart';

void main() {
  testWidgets('admin compatibility surfaces use flat editorial geometry', (
    tester,
  ) async {
    for (final brightness in Brightness.values) {
      final theme = MoruTheme.build(brightness);
      await tester.pumpWidget(
        MaterialApp(
          theme: theme,
          darkTheme: theme,
          themeMode: brightness == Brightness.dark
              ? ThemeMode.dark
              : ThemeMode.light,
          home: const Scaffold(
            body: NeumorphicSurface(
              key: ValueKey('admin-flat-surface'),
              child: Text('Editor surface'),
            ),
          ),
        ),
      );

      final tokens = QuietEditorialTokens.of(
        tester.element(find.byKey(const ValueKey('admin-flat-surface'))),
      );
      final container = tester.widget<Container>(
        find.descendant(
          of: find.byKey(const ValueKey('admin-flat-surface')),
          matching: find.byType(Container),
        ),
      );
      final decoration = container.decoration! as BoxDecoration;
      expect(decoration.color, tokens.surface);
      expect(decoration.borderRadius, BorderRadius.circular(2));
      expect(decoration.boxShadow, anyOf(isNull, isEmpty));
    }
  });

  testWidgets('admin draft status and focused fields use editorial styling', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1200, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final controller =
        PortfolioController(backend: const DisabledPortfolioBackend())
          ..user = const PortfolioAuthUser(
            distinctId: 'local-admin',
            email: 'admin@example.test',
            isLocalDraft: true,
          );
    addTearDown(controller.dispose);
    await tester.pumpWidget(
      MaterialApp(
        theme: MoruTheme.build(Brightness.light),
        darkTheme: MoruTheme.build(Brightness.dark),
        themeMode: ThemeMode.light,
        home: EditPanelScreen(controller: controller),
      ),
    );
    await tester.pumpAndSettle();

    const statusMessage =
        'Pengaturan halaman porto tersimpan sebagai local draft sesi ini.';
    controller.statusMessage = statusMessage;
    controller.notifyListeners();
    await tester.pumpAndSettle();

    expect(find.text('Live Preview'), findsOneWidget);
    final statusText = find.text(statusMessage);
    expect(statusText, findsOneWidget);
    final statusBox = find
        .ancestor(of: statusText, matching: find.byType(Container))
        .first;
    final statusDecoration =
        tester.widget<Container>(statusBox).decoration! as BoxDecoration;
    final tokens = QuietEditorialTokens.of(tester.element(statusText));
    expect(statusDecoration.color, tokens.info.surface);
    expect(statusDecoration.borderRadius, BorderRadius.circular(2));
    expect(tester.widget<Text>(statusText).style?.color, tokens.info.text);

    final detailTab = find.text('Detail Entry').last;
    await tester.ensureVisible(detailTab);
    await tester.pumpAndSettle();
    await tester.tap(detailTab);
    await tester.pumpAndSettle();
    final titleField = find.byWidgetPredicate(
      (widget) =>
          widget is TextField && widget.decoration?.hintText == 'Judul Proyek',
    );
    await tester.ensureVisible(titleField);
    await tester.tap(titleField);
    await tester.pumpAndSettle();
    final focusedBorder =
        tester.widget<TextField>(titleField).decoration!.focusedBorder!
            as OutlineInputBorder;
    expect(focusedBorder.borderSide.color, tokens.focus);
    expect(tester.takeException(), isNull);
  });
}
