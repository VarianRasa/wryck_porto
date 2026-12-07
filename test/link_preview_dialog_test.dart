import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wryck_porto/models/portfolio_models.dart';
import 'package:wryck_porto/utils/link_preview.dart';
import 'package:wryck_porto/widgets/link_preview_dialog.dart';
import 'package:wryck_porto/widgets/platform_link_preview.dart';
import 'package:wryck_porto/theme/editorial_theme.dart';

void main() {
  testWidgets('editorial link preview uses a readable light surface', (
    tester,
  ) async {
    final theme = EditorialTheme.build(Brightness.light);
    await tester.pumpWidget(
      MaterialApp(
        theme: theme,
        home: Builder(
          builder: (context) => TextButton(
            onPressed: () => showLinkPreview(
              context,
              info: LinkPreviewInfo.fromUri(
                Uri.parse('https://www.instagram.com/varianrasa__/'),
              ),
              title: 'Instagram',
              language: PortfolioLanguage.id,
            ),
            child: const Text('Preview'),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Preview'));
    await tester.pumpAndSettle();
    final dialog = tester.widget<Dialog>(find.byType(Dialog));
    expect(dialog.backgroundColor, theme.colorScheme.surface);
  });

  testWidgets('editorial preview details remain readable on their background', (
    tester,
  ) async {
    final theme = EditorialTheme.build(Brightness.light);
    await tester.pumpWidget(
      MaterialApp(
        theme: theme,
        home: Builder(
          builder: (context) => TextButton(
            onPressed: () => showLinkPreview(
              context,
              info: LinkPreviewInfo.fromUri(Uri.parse('https://example.com/')),
              title: 'Example',
              language: PortfolioLanguage.id,
            ),
            child: const Text('Preview'),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Preview'));
    await tester.pumpAndSettle();
    final text = find.text(
      'Situs tujuan mungkin mencegah halamannya tampil di dalam situs lain.',
    );
    final container = tester
        .widgetList<Container>(
          find.ancestor(of: text, matching: find.byType(Container)),
        )
        .firstWhere((c) => c.decoration is BoxDecoration);
    expect(
      (container.decoration! as BoxDecoration).color,
      theme.colorScheme.surface,
    );
  });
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
    expect(find.text('Try embedded preview'), findsNothing);
  });

  testWidgets('fragment URLs keep details without an embed attempt', (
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
                  Uri.parse('https://example.com/portfolio#private'),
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

    expect(find.text('Try embedded preview'), findsNothing);
    expect(find.byType(PlatformLinkPreview), findsNothing);
    expect(find.textContaining('private'), findsNothing);
    expect(find.text('Open link'), findsOneWidget);
  });

  testWidgets('website preview starts as details and can return to details', (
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
                  Uri.parse('https://www.linkedin.com/in/example/'),
                ),
                title: 'LinkedIn profile',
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

    expect(find.text('Try embedded preview'), findsOneWidget);
    expect(find.text('www.linkedin.com'), findsOneWidget);
    expect(find.byType(PlatformLinkPreview), findsNothing);
    expect(find.text('Open link'), findsOneWidget);

    await tester.tap(find.text('Try embedded preview'));
    await tester.pumpAndSettle();

    expect(find.byType(PlatformLinkPreview), findsOneWidget);
    expect(find.text('Back to link details'), findsOneWidget);
    expect(find.text('Open link'), findsOneWidget);
    expect(
      find.text(
        'Some websites block embedded previews. Open link to view the full page.',
      ),
      findsOneWidget,
    );

    await tester.tap(find.text('Back to link details'));
    await tester.pumpAndSettle();

    expect(find.byType(PlatformLinkPreview), findsNothing);
    expect(find.text('www.linkedin.com'), findsOneWidget);
    expect(find.text('Open link'), findsOneWidget);
    expect(tester.getSize(find.byType(Dialog)).width, lessThanOrEqualTo(390));
    expect(tester.getSize(find.byType(Dialog)).height, lessThanOrEqualTo(844));
  });

  testWidgets(
    'maximized website preview starts directly on the embedded preview',
    (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Builder(
            builder: (context) => Scaffold(
              body: TextButton(
                onPressed: () => showLinkPreview(
                  context,
                  info: LinkPreviewInfo.fromUri(
                    Uri.parse('https://warrieck-timer.web.app/'),
                  ),
                  title: 'Live Web App',
                  language: PortfolioLanguage.en,
                  startWebsitePreview: true,
                ),
                child: const Text('Maximize'),
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('Maximize'));
      await tester.pumpAndSettle();

      expect(find.byType(PlatformLinkPreview), findsOneWidget);
      expect(find.text('Back to link details'), findsOneWidget);
    },
  );
}
