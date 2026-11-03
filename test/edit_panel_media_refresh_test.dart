import 'dart:async';
import 'dart:typed_data';

import 'package:file_picker/src/platform/file_picker_platform_interface.dart';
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

class _NoopPicker extends FilePickerPlatform {}

void main() {
  late PosthogFlutterPlatformInterface originalPosthog;
  late FilePickerPlatform originalPicker;
  late _NoopPosthog posthog;

  setUp(() {
    originalPosthog = PosthogFlutterPlatformInterface.instance;
    originalPicker = FilePickerPlatform.instance;
    posthog = _NoopPosthog();
    PosthogFlutterPlatformInterface.instance = posthog;
    FilePickerPlatform.instance = _NoopPicker();
  });

  tearDown(() {
    PosthogFlutterPlatformInterface.instance = originalPosthog;
    FilePickerPlatform.instance = originalPicker;
  });

  testWidgets('media-only draft survives remote entry refresh', (tester) async {
    tester.view.physicalSize = const Size(1200, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final remoteEntries = Completer<List<PortfolioEntry>?>();
    final backend = _DelayedPortfolioBackend(remoteEntries);
    final controller = PortfolioController(backend: backend)
      ..user = const PortfolioAuthUser(
        distinctId: 'admin-test-uid',
        email: 'admin@example.test',
        isLocalDraft: false,
      );
    await tester.pumpWidget(
      MaterialApp(home: EditPanelScreen(controller: controller)),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Detail Entry'));
    await tester.pumpAndSettle();

    final addMedia = find.text('Tambah Link / URL');
    await tester.ensureVisible(addMedia);
    await tester.tap(addMedia);
    await tester.pumpAndSettle();
    final title = find.byWidgetPredicate(
      (widget) =>
          widget is TextField && widget.decoration?.labelText == 'Judul',
    );
    final url = find.byWidgetPredicate(
      (widget) => widget is TextField && widget.decoration?.labelText == 'URL',
    );
    expect(title, findsOneWidget);
    expect(url, findsOneWidget);
    await tester.enterText(title, 'Local file');
    await tester.enterText(url, 'https://example.test/local-file');
    await tester.tap(find.widgetWithText(FilledButton, 'Simpan').last);
    await tester.pumpAndSettle();
    expect(find.text('Local file'), findsWidgets);

    final loading = controller.loadRemoteEntries();
    await tester.pump();
    remoteEntries.complete([
      portfolioEntryBySlug['profile']!.copyWith(title: 'Remote profile title'),
    ]);
    await loading;
    await tester.pumpAndSettle();

    expect(find.text('Local file'), findsWidgets);
    expect(find.text('https://example.test/local-file'), findsOneWidget);
    controller.dispose();
  });
}

class _DelayedPortfolioBackend extends DisabledPortfolioBackend {
  _DelayedPortfolioBackend(this.entries);

  final Completer<List<PortfolioEntry>?> entries;

  @override
  bool get isConfigured => true;

  @override
  Future<List<PortfolioEntry>?> loadEntries() => entries.future;

  @override
  Future<void> saveEntries(List<PortfolioEntry> entries) async {}

  @override
  Future<String> uploadEntryMedia({
    required String entrySlug,
    required String fileName,
    required Uint8List bytes,
    String? contentType,
  }) async => 'https://storage.example.test/$entrySlug/$fileName';
}
