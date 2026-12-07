import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wryck_porto/models/portfolio_models.dart';
import 'package:wryck_porto/theme/editorial_theme.dart';
import 'package:wryck_porto/theme/moru_theme.dart';
import 'package:wryck_porto/theme/moru_tokens.dart';
import 'package:wryck_porto/widgets/contact_form_dialog.dart';
import 'package:wryck_porto/widgets/glass_container.dart';

void main() {
  testWidgets('contact failures use Moru danger status colors', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: MoruTheme.build(Brightness.light),
        home: Builder(
          builder: (context) => Scaffold(
            body: TextButton(
              onPressed: () => ContactFormDialog.show(
                context,
                language: PortfolioLanguage.en,
              ),
              child: const Text('Open contact form'),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('Open contact form'));
    await tester.pumpAndSettle();

    for (var index = 0; index < 4; index++) {
      await tester.enterText(
        find.byType(TextFormField).at(index),
        index == 1 ? 'person@example.com' : 'Sample',
      );
    }
    await tester.tap(find.text('Send Message'));
    await tester.pumpAndSettle();

    final danger = MoruTokens.colorsFor(Brightness.light).danger;
    final snackBar = tester.widget<SnackBar>(find.byType(SnackBar));
    expect(snackBar.backgroundColor, danger.surface);
    expect((snackBar.content as Text).style?.color, danger.text);
  });

  testWidgets('editorial contact dialog is localized and reflows on mobile', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(320, 568);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      MaterialApp(
        theme: EditorialTheme.build(Brightness.light),
        home: Builder(
          builder: (context) => Scaffold(
            body: TextButton(
              onPressed: () => ContactFormDialog.show(
                context,
                language: PortfolioLanguage.en,
              ),
              child: const Text('Open contact form'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Open contact form'));
    await tester.pumpAndSettle();

    expect(find.text('Direct contact'), findsOneWidget);
    expect(find.text('Name'), findsOneWidget);
    expect(find.text('Subject'), findsOneWidget);
    expect(find.text('Send Message'), findsOneWidget);
    expect(find.byType(GlassContainer), findsNothing);
    expect(tester.takeException(), isNull);

    await tester.tap(find.byTooltip('Close contact form'));
    await tester.pumpAndSettle();
    expect(find.text('Direct contact'), findsNothing);
  });

  testWidgets('quiet theme renders the public contact form without glass', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: MoruTheme.build(Brightness.light),
        home: Builder(
          builder: (context) => Scaffold(
            body: TextButton(
              onPressed: () => ContactFormDialog.show(context),
              child: const Text('Open contact form'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Open contact form'));
    await tester.pumpAndSettle();

    expect(find.text('Kontak langsung'), findsOneWidget);
    expect(find.byType(GlassContainer), findsNothing);
    expect(tester.takeException(), isNull);
  });
}
