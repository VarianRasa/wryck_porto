import 'dart:async';
import 'dart:typed_data';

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

  testWidgets(
    'pristine page settings refresh when delayed remote load finishes',
    (tester) async {
      final backend = _ControlledPortfolioBackend();
      final controller = _signedInController(backend);
      await _mountEditor(tester, controller);

      expect(
        _pageTitleField(tester).controller!.text,
        'Muhammad Varian Warrick',
      );
      final remoteEntries = Completer<List<PortfolioEntry>?>();
      final remoteSettings = Completer<PortfolioPageSettings?>();
      backend.nextEntriesLoad = remoteEntries;
      backend.nextSettingsLoad = remoteSettings;
      final loading = controller.loadRemoteEntries();
      await tester.pump();
      remoteEntries.complete([
        portfolioEntryBySlug['profile']!.copyWith(
          title: 'Remote profile title',
        ),
      ]);
      remoteSettings.complete(
        controller.pageSettings.copyWith(currentlyExploring: ['Remote topic']),
      );
      await loading;
      await tester.pumpAndSettle();

      expect(_pageTitleField(tester).controller!.text, 'Remote profile title');
      expect(_currentlyExploringField(tester).controller!.text, 'Remote topic');
      controller.dispose();
    },
  );

  testWidgets(
    'remote page load preserves unsaved profile and settings fields',
    (tester) async {
      final backend = _ControlledPortfolioBackend();
      final controller = _signedInController(backend);
      await _mountEditor(tester, controller);

      await tester.enterText(_pageTitleFieldFinder(), 'Unsaved page headline');
      await tester.enterText(_currentlyExploringFieldFinder(), 'Unsaved topic');
      final remoteEntries = Completer<List<PortfolioEntry>?>();
      final remoteSettings = Completer<PortfolioPageSettings?>();
      backend.nextEntriesLoad = remoteEntries;
      backend.nextSettingsLoad = remoteSettings;
      final loading = controller.loadRemoteEntries();
      await tester.pump();
      remoteEntries.complete([
        portfolioEntryBySlug['profile']!.copyWith(
          title: 'Remote profile title',
        ),
      ]);
      remoteSettings.complete(
        controller.pageSettings.copyWith(currentlyExploring: ['Remote topic']),
      );
      await loading;
      await tester.pumpAndSettle();

      expect(_pageTitleField(tester).controller!.text, 'Unsaved page headline');
      expect(
        _currentlyExploringField(tester).controller!.text,
        'Unsaved topic',
      );
      controller.dispose();
    },
  );

  testWidgets('pristine entry fields refresh when delayed remote data loads', (
    tester,
  ) async {
    final backend = _ControlledPortfolioBackend();
    final controller = _signedInController(backend);
    await _mountEditor(tester, controller);
    await _openEntryMode(tester);

    final remote = Completer<List<PortfolioEntry>?>();
    backend.nextEntriesLoad = remote;
    final loading = controller.loadRemoteEntries();
    await tester.pump();
    remote.complete([
      portfolioEntryBySlug['profile']!.copyWith(title: 'Remote profile title'),
    ]);
    await loading;
    await tester.pumpAndSettle();

    expect(_entryTitleField(tester).controller!.text, 'Remote profile title');
    controller.dispose();
  });

  testWidgets('remote entry load preserves unsaved editor title', (
    tester,
  ) async {
    final backend = _ControlledPortfolioBackend();
    final controller = _signedInController(backend);
    await _mountEditor(tester, controller);
    await _openEntryMode(tester);
    await tester.enterText(_entryTitleFieldFinder(), 'Unsaved local title');

    final remote = Completer<List<PortfolioEntry>?>();
    backend.nextEntriesLoad = remote;
    final loading = controller.loadRemoteEntries();
    await tester.pump();
    remote.complete([
      portfolioEntryBySlug['profile']!.copyWith(title: 'Remote profile title'),
    ]);
    await loading;
    await tester.pumpAndSettle();

    expect(_entryTitleField(tester).controller!.text, 'Unsaved local title');
    controller.dispose();
  });

  testWidgets('successful entry save clears dirty state before later refresh', (
    tester,
  ) async {
    final backend = _ControlledPortfolioBackend();
    final controller = _signedInController(backend);
    await _mountEditor(tester, controller);
    await _openEntryMode(tester);
    await tester.enterText(_entryTitleFieldFinder(), 'Saved local title');
    final save = find.widgetWithText(FilledButton, 'Simpan');
    await tester.ensureVisible(save);
    await tester.tap(save);
    await tester.pumpAndSettle();
    expect(backend.savedEntries!.first.title, 'Saved local title');

    final remote = Completer<List<PortfolioEntry>?>();
    backend.nextEntriesLoad = remote;
    final loading = controller.loadRemoteEntries();
    await tester.pump();
    remote.complete([
      portfolioEntryBySlug['profile']!.copyWith(title: 'Later remote title'),
    ]);
    await loading;
    await tester.pumpAndSettle();

    expect(_entryTitleField(tester).controller!.text, 'Later remote title');
    controller.dispose();
  });
}

PortfolioController _signedInController(_ControlledPortfolioBackend backend) {
  final controller = PortfolioController(backend: backend);
  controller.user = const PortfolioAuthUser(
    distinctId: 'admin-test-uid',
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

Future<void> _openEntryMode(WidgetTester tester) async {
  await tester.tap(find.text('Detail Entry'));
  await tester.pumpAndSettle();
}

Finder _entryTitleFieldFinder() => find.byWidgetPredicate(
  (widget) =>
      widget is TextField && widget.decoration?.hintText == 'Judul Proyek',
);

Finder _pageTitleFieldFinder() => find.byWidgetPredicate(
  (widget) =>
      widget is TextField &&
      widget.decoration?.labelText == 'Nama / headline utama (ID)',
);

Finder _currentlyExploringFieldFinder() => find.byWidgetPredicate(
  (widget) =>
      widget is TextField &&
      widget.decoration?.labelText ==
          'Currently Exploring (satu item per baris)',
);

TextField _entryTitleField(WidgetTester tester) =>
    tester.widget<TextField>(_entryTitleFieldFinder());

TextField _pageTitleField(WidgetTester tester) =>
    tester.widget<TextField>(_pageTitleFieldFinder());

TextField _currentlyExploringField(WidgetTester tester) =>
    tester.widget<TextField>(_currentlyExploringFieldFinder());

class _ControlledPortfolioBackend extends DisabledPortfolioBackend {
  Completer<List<PortfolioEntry>?>? nextEntriesLoad;
  Completer<PortfolioPageSettings?>? nextSettingsLoad;
  List<PortfolioEntry>? savedEntries;

  @override
  bool get isConfigured => true;

  @override
  Future<List<PortfolioEntry>?> loadEntries() =>
      nextEntriesLoad?.future ?? Future<List<PortfolioEntry>?>.value(null);

  @override
  Future<PortfolioPageSettings?> loadPageSettings() =>
      nextSettingsLoad?.future ?? Future<PortfolioPageSettings?>.value(null);

  @override
  Future<void> saveEntries(List<PortfolioEntry> entries) async {
    savedEntries = List.of(entries);
  }

  @override
  Future<void> savePageSettings(PortfolioPageSettings settings) async {}

  @override
  Future<String> uploadEntryMedia({
    required String entrySlug,
    required String fileName,
    required Uint8List bytes,
    String? contentType,
  }) async => 'https://storage.example.test/$entrySlug/$fileName';
}
