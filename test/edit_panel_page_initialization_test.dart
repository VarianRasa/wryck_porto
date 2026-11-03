import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:posthog_flutter/posthog_flutter.dart';
import 'package:posthog_flutter/src/logs/posthog_log_severity.dart';
import 'package:posthog_flutter/src/posthog_flutter_platform_interface.dart';
import 'package:wryck_porto/controllers/portfolio_controller.dart';
import 'package:wryck_porto/data/portfolio_content.dart';
import 'package:wryck_porto/models/portfolio_models.dart';
import 'package:wryck_porto/screens/edit_panel_screen.dart';
import 'package:wryck_porto/services/firebase_portfolio_backend.dart';

class _NoopPosthog extends PosthogFlutterPlatformInterface {
  @override
  Future<void> capture({
    required String eventName,
    Map<String, Object>? properties,
    Map<String, Object>? userProperties,
    Map<String, Object>? userPropertiesSetOnce,
  }) async {}

  @override
  Future<void> identify({
    required String userId,
    Map<String, Object>? userProperties,
    Map<String, Object>? userPropertiesSetOnce,
  }) async {}

  @override
  Future<void> screen({
    required String screenName,
    Map<String, Object>? properties,
  }) async {}

  @override
  Future<void> reset() async {}

  @override
  Future<void> captureLog({
    required String body,
    PostHogLogSeverity level = PostHogLogSeverity.info,
    Map<String, Object>? attributes,
    String? traceId,
    String? spanId,
    int? traceFlags,
  }) async {}
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late PosthogFlutterPlatformInterface originalPosthog;

  setUp(() {
    originalPosthog = PosthogFlutterPlatformInterface.instance;
    PosthogFlutterPlatformInterface.instance = _NoopPosthog();
  });

  tearDown(() {
    PosthogFlutterPlatformInterface.instance = originalPosthog;
  });

  testWidgets('pristine page settings refresh after delayed backend load', (
    tester,
  ) async {
    final backend = _DelayedPageBackend();
    final controller = _signedInController(backend);
    await _mountEditor(tester, controller);

    expect(
      _profileTitleField(tester).controller!.text,
      'Muhammad Varian Warrick',
    );
    final loading = controller.loadRemoteEntries();
    await tester.pump();
    backend.entries.complete([
      portfolioEntryBySlug['profile']!.copyWith(title: 'Remote portfolio name'),
    ]);
    backend.pageSettings.complete(
      controller.pageSettings.copyWith(
        currentlyExploring: ['Remote topic'],
        featuredProjectSlugs: ['necliv-application'],
      ),
    );
    await loading;
    await tester.pumpAndSettle();

    expect(
      _profileTitleField(tester).controller!.text,
      'Remote portfolio name',
    );
    expect(_exploringField(tester).controller!.text, 'Remote topic');
    expect(_featuredField(tester).controller!.text, 'necliv-application');
    controller.dispose();
  });

  testWidgets('pristine page fields refresh without dismissing admin panel', (
    tester,
  ) async {
    final backend = _DelayedPageBackend();
    final controller = _signedInController(backend);
    await _mountEditor(tester, controller);
    backend.entries.complete(null);
    backend.pageSettings.complete(null);
    final initialLoad = controller.loadRemoteEntries();
    await tester.pump();
    await initialLoad;
    await tester.pumpAndSettle();

    backend.entries = Completer<List<PortfolioEntry>?>();
    backend.pageSettings = Completer<PortfolioPageSettings?>();
    final loading = controller.loadRemoteEntries();
    await tester.pump();
    backend.entries.complete([
      portfolioEntryBySlug['profile']!.copyWith(title: 'Late remote profile'),
    ]);
    backend.pageSettings.complete(controller.pageSettings.copyWith());
    await loading;
    await tester.pumpAndSettle();

    expect(_profileTitleField(tester).controller!.text, 'Late remote profile');
    expect(find.byType(EditPanelScreen), findsOneWidget);
    expect(_profileTitleFinder(), findsOneWidget);
    controller.dispose();
  });

  testWidgets('page settings save failure stays visible for retry', (
    tester,
  ) async {
    final backend = _DelayedPageBackend()..failPageSave = true;
    final controller = _signedInController(backend);
    await _mountEditor(tester, controller);
    await tester.enterText(_profileTitleFinder(), 'Failed-save title');
    backend.entries.complete(null);
    backend.pageSettings.complete(null);
    await tester.pump();

    final save = find.text('Simpan Halaman Porto');
    await tester.ensureVisible(save);
    await tester.tap(save);
    await tester.pumpAndSettle();

    expect(backend.pageSaveAttempts, 1);
    expect(
      find.textContaining('Simulated page-settings failure.'),
      findsWidgets,
    );
  });

  testWidgets('delayed page refresh preserves unsaved profile and settings', (
    tester,
  ) async {
    final backend = _DelayedPageBackend();
    final controller = _signedInController(backend);
    await _mountEditor(tester, controller);

    await tester.enterText(_profileTitleFinder(), 'Unsaved headline');
    await tester.enterText(_exploringFinder(), 'Unsaved topic');
    final loading = controller.loadRemoteEntries();
    await tester.pump();
    backend.entries.complete([
      portfolioEntryBySlug['profile']!.copyWith(title: 'Remote portfolio name'),
    ]);
    backend.pageSettings.complete(
      controller.pageSettings.copyWith(
        currentlyExploring: ['Remote topic'],
        featuredProjectSlugs: ['necliv-application'],
      ),
    );
    await loading;
    await tester.pumpAndSettle();

    expect(_profileTitleField(tester).controller!.text, 'Unsaved headline');
    expect(_exploringField(tester).controller!.text, 'Unsaved topic');
    controller.dispose();
  });
}

PortfolioController _signedInController(_DelayedPageBackend backend) {
  final controller = PortfolioController(backend: backend);
  controller.user = const PortfolioAuthUser(
    distinctId: 'test-admin-id',
    email: 'admin@example.test',
    isLocalDraft: false,
  );
  return controller;
}

Future<void> _mountEditor(
  WidgetTester tester,
  PortfolioController controller,
) async {
  tester.view.physicalSize = const Size(1200, 900);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  await tester.pumpWidget(
    MaterialApp(home: EditPanelScreen(controller: controller)),
  );
  await tester.pumpAndSettle();
}

Finder _profileTitleFinder() => find.byWidgetPredicate(
  (widget) =>
      widget is TextField &&
      widget.decoration?.labelText == 'Nama / headline utama (ID)',
);

Finder _exploringFinder() => find.byWidgetPredicate(
  (widget) =>
      widget is TextField &&
      widget.decoration?.labelText ==
          'Currently Exploring (satu item per baris)',
);

Finder _featuredFinder() => find.byWidgetPredicate(
  (widget) =>
      widget is TextField &&
      widget.decoration?.labelText ==
          'Featured Project Slugs (satu slug per baris)',
);

TextField _profileTitleField(WidgetTester tester) =>
    tester.widget<TextField>(_profileTitleFinder());
TextField _exploringField(WidgetTester tester) =>
    tester.widget<TextField>(_exploringFinder());
TextField _featuredField(WidgetTester tester) =>
    tester.widget<TextField>(_featuredFinder());

class _DelayedPageBackend extends DisabledPortfolioBackend {
  Completer<List<PortfolioEntry>?> entries = Completer();
  Completer<PortfolioPageSettings?> pageSettings = Completer();
  bool failPageSave = false;
  int pageSaveAttempts = 0;

  @override
  bool get isConfigured => true;

  @override
  Future<List<PortfolioEntry>?> loadEntries() => entries.future;

  @override
  Future<PortfolioPageSettings?> loadPageSettings() => pageSettings.future;

  @override
  Future<void> saveEntries(List<PortfolioEntry> entries) async {}

  @override
  Future<void> savePageSettings(PortfolioPageSettings settings) async {
    pageSaveAttempts++;
    if (failPageSave) {
      throw const PortfolioBackendException('Simulated page-settings failure.');
    }
  }
}
