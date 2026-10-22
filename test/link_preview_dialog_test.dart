import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wryck_porto/models/portfolio_models.dart';
import 'package:wryck_porto/utils/link_preview.dart';
import 'package:wryck_porto/widgets/link_preview_dialog.dart';
import 'package:wryck_porto/widgets/platform_link_preview.dart';

void main() {
  testWidgets('shows a localized external fallback in a mobile-sized dialog', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) => Scaffold(
            body: TextButton(
              onPressed: () => showLinkPreview(
                context,
                info: LinkPreviewInfo.fromUri(
                  Uri.parse('http://example.com/portfolio'),
                ),
                title: 'Portfolio link',
                language: PortfolioLanguage.id,
              ),
              child: const Text('Preview'),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('Preview'));
    await tester.pumpAndSettle();

    expect(find.text('Portfolio link'), findsOneWidget);
    expect(find.text('Buka link'), findsOneWidget);
    expect(
      find.text(
        'Link ini tidak dapat dipratinjau dengan aman di sini. Buka link di tab baru.',
      ),
      findsNWidgets(2),
    );
    expect(tester.getSize(find.byType(Dialog)).width, lessThanOrEqualTo(390));
    expect(tester.getSize(find.byType(Dialog)).height, lessThanOrEqualTo(844));
  });

  testWidgets('shows a website fallback and offers the source link', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) => Scaffold(
            body: TextButton(
              onPressed: () => showLinkPreview(
                context,
                info: LinkPreviewInfo.fromUri(
                  Uri.parse('https://example.com/portfolio?token=private'),
                ),
                title: 'Portfolio link',
                language: PortfolioLanguage.en,
              ),
              child: const Text('Preview'),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('Preview'));
    await tester.pumpAndSettle();

    expect(find.text('Open link'), findsOneWidget);
    expect(find.text('example.com'), findsOneWidget);
    expect(
      find.textContaining('https://example.com/portfolio'),
      findsOneWidget,
    );
    expect(find.textContaining('token=private'), findsNothing);
    expect(
      find.text(
        'Some websites block embedded previews. Open link to view the full page.',
      ),
      findsOneWidget,
    );
    expect(find.byType(PlatformLinkPreview), findsNothing);
  });
}
