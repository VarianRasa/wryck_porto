import 'dart:async';
import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:file_picker/src/platform/file_picker_platform_interface.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:posthog_flutter/posthog_flutter.dart';
import 'package:posthog_flutter/src/logs/posthog_log_severity.dart';
import 'package:posthog_flutter/src/posthog_flutter_platform_interface.dart';
import 'package:wryck_porto/main.dart';
import 'package:wryck_porto/models/portfolio_models.dart';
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

class _FixedPicker extends FilePickerPlatform {
  @override
  Future<FilePickerResult?> pickFiles({
    String? dialogTitle,
    String? initialDirectory,
    FileType type = FileType.any,
    List<String>? allowedExtensions,
    Function(FilePickerStatus)? onFileLoading,
    int compressionQuality = 0,
    bool allowMultiple = false,
    bool withData = false,
    bool withReadStream = false,
    bool lockParentWindow = false,
    bool readSequential = false,
    bool cancelUploadOnWindowBlur = true,
  }) async => FilePickerResult([
    PlatformFile(name: 'portrait.png', size: 1, bytes: Uint8List.fromList([1])),
  ]);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late FilePickerPlatform originalPicker;
  late PosthogFlutterPlatformInterface originalPosthog;

  setUp(() {
    originalPicker = FilePickerPlatform.instance;
    originalPosthog = PosthogFlutterPlatformInterface.instance;
    FilePickerPlatform.instance = _FixedPicker();
    PosthogFlutterPlatformInterface.instance = _NoopPosthog();
  });

  tearDown(() {
    FilePickerPlatform.instance = originalPicker;
    PosthogFlutterPlatformInterface.instance = originalPosthog;
  });

  testWidgets('entry mutations remain disabled while manual save waits', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1200, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final saveCompleter = Completer<void>();
    final backend = _PendingSaveBackend(saveCompleter);
    await tester.pumpWidget(MyApp(initialRoute: '/admin', backend: backend));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.widgetWithText(TextField, 'Email'),
      'admin@example.test',
    );
    await tester.enterText(
      find.widgetWithText(TextField, 'Password'),
      'test-password',
    );
    await tester.tap(find.text('Masuk dengan Email'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Detail Entry'));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byWidgetPredicate(
        (widget) =>
            widget is TextField &&
            widget.decoration?.hintText == 'Judul Proyek',
      ),
      'Pending save title',
    );
    final save = find.widgetWithText(FilledButton, 'Simpan');
    await tester.ensureVisible(save);
    await tester.tap(save);
    await tester.pump();
    await tester.pump();
    expect(backend.saveCalls, 1);

    final selector = tester.widget<DropdownButton<String>>(
      find.byType(DropdownButton<String>),
    );
    expect(selector.onChanged, isNull, reason: 'selected ${selector.value}');
    expect(
      tester
          .widget<IconButton>(
            find.ancestor(
              of: find.byIcon(Icons.add),
              matching: find.byType(IconButton),
            ),
          )
          .onPressed,
      isNull,
    );

    saveCompleter.complete();
    await tester.pumpAndSettle();
    expect(
      tester
          .widget<DropdownButton<String>>(find.byType(DropdownButton<String>))
          .onChanged,
      isNotNull,
    );
  });

  testWidgets('entry mutations remain disabled while upload auto-save waits', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1200, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final saveCompleter = Completer<void>();
    final backend = _PendingSaveBackend(saveCompleter);
    await tester.pumpWidget(MyApp(initialRoute: '/admin', backend: backend));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.widgetWithText(TextField, 'Email'),
      'admin@example.test',
    );
    await tester.enterText(
      find.widgetWithText(TextField, 'Password'),
      'test-password',
    );
    await tester.tap(find.text('Masuk dengan Email'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Detail Entry'));
    await tester.pumpAndSettle();

    final uploadButton = find.text('Upload File');
    await tester.ensureVisible(uploadButton);
    await tester.tap(uploadButton);
    await tester.pump();
    await tester.pump();
    expect(backend.saveCalls, 1);

    final selector = tester.widget<DropdownButton<String>>(
      find.byType(DropdownButton<String>),
    );
    expect(selector.onChanged, isNull, reason: 'selected ${selector.value}');
    expect(
      tester
          .widget<IconButton>(
            find.ancestor(
              of: find.byIcon(Icons.add),
              matching: find.byType(IconButton),
            ),
          )
          .onPressed,
      isNull,
    );

    saveCompleter.complete();
    await tester.pumpAndSettle();
    expect(
      find.textContaining('berhasil diupload & entry tersimpan'),
      findsOneWidget,
    );
    expect(
      tester
          .widget<DropdownButton<String>>(find.byType(DropdownButton<String>))
          .onChanged,
      isNotNull,
    );
  });
}

class _PendingSaveBackend extends DisabledPortfolioBackend {
  _PendingSaveBackend(this.saveCompleter);

  final Completer<void> saveCompleter;
  int saveCalls = 0;

  @override
  bool get isConfigured => true;

  @override
  Future<PortfolioAuthUser> signInWithEmail({
    required String email,
    required String password,
  }) async => PortfolioAuthUser(
    distinctId: 'qa-admin-id',
    email: email,
    isLocalDraft: false,
  );

  @override
  Future<List<PortfolioEntry>?> loadEntries() async => null;

  @override
  Future<void> saveEntries(List<PortfolioEntry> entries) async {
    saveCalls++;
    await saveCompleter.future;
  }

  @override
  Future<String> uploadEntryMedia({
    required String entrySlug,
    required String fileName,
    required Uint8List bytes,
    String? contentType,
  }) async => 'https://storage.example.test/$entrySlug/$fileName';
}
