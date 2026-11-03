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

class _FakePosthogPlatform extends PosthogFlutterPlatformInterface {
  bool failEntryCapture = false;
  bool failMediaCapture = false;
  int captureFailures = 0;
  final capturedEvents = <String>[];

  @override
  Future<void> capture({
    required String eventName,
    Map<String, Object>? properties,
    Map<String, Object>? userProperties,
    Map<String, Object>? userPropertiesSetOnce,
  }) async {
    capturedEvents.add(eventName);
    final shouldFail =
        failEntryCapture && eventName == 'portfolio_entry_saved' ||
        failMediaCapture && eventName == 'portfolio_media_uploaded';
    if (shouldFail) {
      captureFailures++;
      throw StateError('Analytics unavailable.');
    }
  }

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
  late FilePickerPlatform originalPicker;
  late PosthogFlutterPlatformInterface originalPosthog;
  late _FakeFilePicker picker;
  late _FakePosthogPlatform posthog;

  setUp(() {
    originalPicker = FilePickerPlatform.instance;
    originalPosthog = PosthogFlutterPlatformInterface.instance;
    picker = _FakeFilePicker();
    posthog = _FakePosthogPlatform();
    FilePickerPlatform.instance = picker;
    PosthogFlutterPlatformInterface.instance = posthog;
  });

  tearDown(() {
    FilePickerPlatform.instance = originalPicker;
    PosthogFlutterPlatformInterface.instance = originalPosthog;
  });

  testWidgets('upload save failure does not report entry saved', (
    tester,
  ) async {
    final backend = _FakePortfolioBackend(failEntrySave: true);
    await _signInAndOpenEntryEditor(tester, backend);

    final uploadButton = find.text('Upload File');
    await tester.ensureVisible(uploadButton);
    await tester.tap(uploadButton);
    await tester.pumpAndSettle();

    expect(backend.uploadedMedia, 1);
    expect(backend.entrySaveAttempts, 1);
    expect(
      backend.lastSavedEntries!
          .singleWhere((entry) => entry.slug == 'profile')
          .mediaItems
          .single
          .url,
      'https://storage.example.test/profile/portrait.png',
    );
    expect(
      find.textContaining('berhasil diupload, tetapi entry belum tersimpan'),
      findsOneWidget,
      reason: tester
          .widgetList<Text>(find.byType(Text))
          .map((text) => text.data)
          .join(' | '),
    );
    expect(
      find.text('File "portrait.png" berhasil diupload & entry tersimpan.'),
      findsNothing,
    );

    backend.failEntrySave = false;
    await tester.tap(find.widgetWithText(FilledButton, 'Simpan'));
    await tester.pumpAndSettle();

    expect(backend.entrySaveAttempts, 2);
    expect(
      backend.lastSavedEntries!
          .singleWhere((entry) => entry.slug == 'profile')
          .mediaItems
          .single
          .url,
      'https://storage.example.test/profile/portrait.png',
    );
  });

  testWidgets('analytics failure does not report persisted entry as failed', (
    tester,
  ) async {
    final backend = _FakePortfolioBackend();
    await _signInAndOpenEntryEditor(tester, backend);
    posthog.failEntryCapture = true;

    final uploadButton = find.text('Upload File');
    await tester.ensureVisible(uploadButton);
    await tester.tap(uploadButton);
    await tester.pumpAndSettle();

    expect(backend.uploadedMedia, 1);
    expect(backend.entrySaveAttempts, 1);
    expect(posthog.captureFailures, 1);
    expect(posthog.capturedEvents, contains('portfolio_entry_saved'));
    expect(
      find.text('File "portrait.png" berhasil diupload & entry tersimpan.'),
      findsOneWidget,
    );
    expect(
      find.textContaining('berhasil diupload, tetapi entry belum tersimpan'),
      findsNothing,
    );
  });

  testWidgets('media analytics failure preserves successful upload URL', (
    tester,
  ) async {
    final backend = _FakePortfolioBackend();
    await _signInAndOpenEntryEditor(tester, backend);
    posthog.failMediaCapture = true;

    final uploadButton = find.text('Upload File');
    await tester.ensureVisible(uploadButton);
    await tester.tap(uploadButton);
    await tester.pumpAndSettle();

    expect(backend.uploadedMedia, 1);
    expect(backend.entrySaveAttempts, 1);
    expect(posthog.captureFailures, 1);
    expect(posthog.capturedEvents, contains('portfolio_media_uploaded'));
    expect(
      backend.lastSavedEntries!
          .singleWhere((entry) => entry.slug == 'profile')
          .mediaItems
          .single
          .url,
      'https://storage.example.test/profile/portrait.png',
    );
    expect(
      find.text('File "portrait.png" berhasil diupload & entry tersimpan.'),
      findsOneWidget,
    );
  });

  testWidgets('cancelled file picker does not start upload or save', (
    tester,
  ) async {
    picker.result = null;
    final backend = _FakePortfolioBackend();
    await _signInAndOpenEntryEditor(tester, backend);

    final uploadButton = find.text('Upload File');
    await tester.ensureVisible(uploadButton);
    await tester.tap(uploadButton);
    await tester.pumpAndSettle();

    expect(backend.uploadedMedia, 0);
    expect(backend.entrySaveAttempts, 0);
    expect(
      find.text('File "portrait.png" berhasil diupload & entry tersimpan.'),
      findsNothing,
    );
  });

  testWidgets('entry selector stays disabled during media upload', (
    tester,
  ) async {
    final mediaUpload = Completer<String>();
    final backend = _FakePortfolioBackend(mediaUploadCompleter: mediaUpload);
    await _signInAndOpenEntryEditor(tester, backend);

    final uploadButton = find.text('Upload File');
    await tester.ensureVisible(uploadButton);
    await tester.tap(uploadButton);
    await tester.pump();
    await tester.pump();

    final selector = tester.widget<DropdownButton<String>>(
      find.byType(DropdownButton<String>),
    );
    expect(selector.onChanged, isNull);

    mediaUpload.complete('https://storage.example.test/profile/portrait.png');
    await tester.pumpAndSettle();

    expect(backend.entrySaveAttempts, 1);
    expect(
      backend.lastSavedEntries!
          .singleWhere((entry) => entry.slug == 'profile')
          .mediaItems
          .single
          .url,
      'https://storage.example.test/profile/portrait.png',
    );
    expect(
      backend.lastSavedEntries!
          .where((entry) => entry.slug != 'profile')
          .expand((entry) => entry.mediaItems)
          .where(
            (item) =>
                item.url == 'https://storage.example.test/profile/portrait.png',
          ),
      isEmpty,
    );
    expect(backend.lastSavedEntries!.length, greaterThan(1));
  });

  testWidgets('add and delete entry actions stay disabled during upload', (
    tester,
  ) async {
    final mediaUpload = Completer<String>();
    final backend = _FakePortfolioBackend(mediaUploadCompleter: mediaUpload);
    await _signInAndOpenEntryEditor(tester, backend);

    await tester.tap(find.byType(DropdownButton<String>));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Necliv Application').last);
    await tester.pumpAndSettle();

    final uploadButton = find.text('Upload File');
    await tester.ensureVisible(uploadButton);
    await tester.tap(uploadButton);
    await tester.pump();
    await tester.pump();

    final createButton = tester.widget<IconButton>(
      find.ancestor(
        of: find.byIcon(Icons.add),
        matching: find.byType(IconButton),
      ),
    );
    expect(createButton.onPressed, isNull);
    final deleteButton = tester.widget<IconButton>(
      find.ancestor(
        of: find.byIcon(Icons.delete_outline),
        matching: find.byType(IconButton),
      ),
    );
    expect(deleteButton.onPressed, isNull);

    mediaUpload.complete('https://storage.example.test/profile/portrait.png');
    await tester.pumpAndSettle();
    expect(backend.entrySaveAttempts, 1);
  });

  testWidgets('entry mutations stay disabled while file picker is open', (
    tester,
  ) async {
    final pickerCompleter = Completer<FilePickerResult?>();
    picker.completer = pickerCompleter;
    final backend = _FakePortfolioBackend();
    await _signInAndOpenEntryEditor(tester, backend);
    await _selectProject(tester);

    final uploadButton = find.text('Upload File');
    await tester.ensureVisible(uploadButton);
    await tester.tap(uploadButton);
    await tester.pump();
    expect(picker.pickCalls, 1);

    final selector = tester.widget<DropdownButton<String>>(
      find.byType(DropdownButton<String>),
    );
    expect(selector.onChanged, isNull);
    final createButton = tester.widget<IconButton>(
      find.ancestor(
        of: find.byIcon(Icons.add),
        matching: find.byType(IconButton),
      ),
    );
    expect(createButton.onPressed, isNull);
    final deleteButton = tester.widget<IconButton>(
      find.ancestor(
        of: find.byIcon(Icons.delete_outline),
        matching: find.byType(IconButton),
      ),
    );
    expect(deleteButton.onPressed, isNull);
    final saveButton = tester.widget<FilledButton>(
      find.widgetWithText(FilledButton, 'Simpan'),
    );
    expect(saveButton.onPressed, isNull);

    pickerCompleter.complete(_fileResult());
    await tester.pumpAndSettle();
    expect(backend.entrySaveAttempts, 1);
    expect(
      backend.lastSavedEntries!
          .singleWhere((entry) => entry.slug == 'necliv-application')
          .mediaItems
          .single
          .url,
      'https://storage.example.test/necliv-application/portrait.png',
    );
  });

  testWidgets('picker completion after editor disposal does not throw', (
    tester,
  ) async {
    final pickerCompleter = Completer<FilePickerResult?>();
    picker.completer = pickerCompleter;
    final backend = _FakePortfolioBackend();
    await _signInAndOpenEntryEditor(tester, backend);

    final uploadButton = find.text('Upload File');
    await tester.ensureVisible(uploadButton);
    await tester.tap(uploadButton);
    await tester.pump();
    expect(picker.pickCalls, 1);

    await tester.pumpWidget(const SizedBox.shrink());
    pickerCompleter.complete(_fileResult());
    await tester.pump();

    expect(tester.takeException(), isNull);
    expect(backend.uploadedMedia, 0);
    expect(backend.entrySaveAttempts, 0);
  });

  testWidgets('failed media upload does not report an entry saved', (
    tester,
  ) async {
    final backend = _FakePortfolioBackend(failMediaUpload: true);
    await _signInAndOpenEntryEditor(tester, backend);

    final uploadButton = find.text('Upload File');
    await tester.ensureVisible(uploadButton);
    await tester.tap(uploadButton);
    await tester.pumpAndSettle();

    expect(backend.uploadedMedia, 1);
    expect(backend.entrySaveAttempts, 0);
    expect(find.text('Media upload failed.'), findsWidgets);
    expect(
      find.text('File "portrait.png" berhasil diupload & entry tersimpan.'),
      findsNothing,
    );
  });

  testWidgets('file picker exception reports failure without upload', (
    tester,
  ) async {
    picker.error = StateError('Picker unavailable.');
    final backend = _FakePortfolioBackend();
    await _signInAndOpenEntryEditor(tester, backend);

    final uploadButton = find.text('Upload File');
    await tester.ensureVisible(uploadButton);
    await tester.tap(uploadButton);
    await tester.pumpAndSettle();

    expect(picker.pickCalls, 1);
    expect(backend.uploadedMedia, 0);
    expect(backend.entrySaveAttempts, 0);
    expect(find.textContaining('Gagal membuka file picker'), findsOneWidget);
  });

  testWidgets('unreadable file bytes report failure without upload', (
    tester,
  ) async {
    picker.result = _fileResult(unreadable: true, size: 4);
    final backend = _FakePortfolioBackend();
    await _signInAndOpenEntryEditor(tester, backend);

    final uploadButton = find.text('Upload File');
    await tester.ensureVisible(uploadButton);
    await tester.tap(uploadButton);
    await tester.pumpAndSettle();

    expect(backend.uploadedMedia, 0);
    expect(backend.entrySaveAttempts, 0);
    expect(find.textContaining('Isi file tidak bisa dibaca'), findsOneWidget);
  });

  testWidgets('empty file bytes report failure without upload', (tester) async {
    picker.result = _fileResult(bytes: Uint8List(0), size: 0);
    final backend = _FakePortfolioBackend();
    await _signInAndOpenEntryEditor(tester, backend);

    final uploadButton = find.text('Upload File');
    await tester.ensureVisible(uploadButton);
    await tester.tap(uploadButton);
    await tester.pumpAndSettle();

    expect(backend.uploadedMedia, 0);
    expect(backend.entrySaveAttempts, 0);
    expect(find.textContaining('Isi file tidak bisa dibaca'), findsOneWidget);
  });

  testWidgets('file larger than 25 MiB is rejected before upload', (
    tester,
  ) async {
    picker.result = _fileResult(
      bytes: Uint8List(25 * 1024 * 1024 + 1),
      size: 25 * 1024 * 1024 + 1,
    );
    final backend = _FakePortfolioBackend();
    await _signInAndOpenEntryEditor(tester, backend);

    final uploadButton = find.text('Upload File');
    await tester.ensureVisible(uploadButton);
    await tester.tap(uploadButton);
    await tester.pumpAndSettle();

    expect(backend.uploadedMedia, 0);
    expect(backend.entrySaveAttempts, 0);
    expect(find.textContaining('melebihi batas 25 MB'), findsOneWidget);
  });

  testWidgets('file at the 25 MiB limit reaches storage', (tester) async {
    picker.result = _fileResult(
      bytes: Uint8List(25 * 1024 * 1024),
      size: 25 * 1024 * 1024,
    );
    final backend = _FakePortfolioBackend();
    await _signInAndOpenEntryEditor(tester, backend);

    final uploadButton = find.text('Upload File');
    await tester.ensureVisible(uploadButton);
    await tester.tap(uploadButton);
    await tester.pumpAndSettle();

    expect(backend.uploadedMedia, 1);
    expect(backend.uploadedByteLengths.single, 25 * 1024 * 1024);
    expect(backend.entrySaveAttempts, 1);
    expect(
      find.text('File "portrait.png" berhasil diupload & entry tersimpan.'),
      findsOneWidget,
    );
  });

  testWidgets('Firebase-disabled editor does not open file picker', (
    tester,
  ) async {
    final backend = _FakePortfolioBackend(isConfigured: false);
    await _signInAndOpenEntryEditor(tester, backend);

    final uploadButton = tester.widget<FilledButton>(
      find.widgetWithText(FilledButton, 'Upload File'),
    );
    expect(uploadButton.onPressed, isNull);
    expect(picker.pickCalls, 0);
    expect(backend.uploadedMedia, 0);
  });

  testWidgets('supported file extensions pass their content types', (
    tester,
  ) async {
    final backend = _FakePortfolioBackend();
    await _signInAndOpenEntryEditor(tester, backend);
    const expectedTypes = {
      'photo.bmp': 'image/bmp',
      'vector.svg': 'image/svg+xml',
      'photo.heic': 'image/heic',
      'clip.mkv': 'video/x-matroska',
      'clip.avi': 'video/x-msvideo',
      'data.csv': 'text/csv',
      'archive.rar': 'application/vnd.rar',
    };

    for (final entry in expectedTypes.entries) {
      picker.result = _fileResult(name: entry.key);
      final uploadButton = find.text('Upload File');
      await tester.ensureVisible(uploadButton);
      await tester.tap(uploadButton);
      await tester.pumpAndSettle();
    }

    expect(backend.uploadedContentTypes, expectedTypes.values.toList());
    expect(backend.entrySaveAttempts, expectedTypes.length);
  });

  testWidgets('upload auto-save preserves other unsaved entry fields', (
    tester,
  ) async {
    final backend = _FakePortfolioBackend();
    await _signInAndOpenEntryEditor(tester, backend);
    final titleField = find.byWidgetPredicate(
      (widget) =>
          widget is TextField && widget.decoration?.hintText == 'Judul Proyek',
    );
    await tester.enterText(titleField, 'Draft title before upload');

    final uploadButton = find.text('Upload File');
    await tester.ensureVisible(uploadButton);
    await tester.tap(uploadButton);
    await tester.pumpAndSettle();

    expect(
      backend.lastSavedEntries!
          .singleWhere((entry) => entry.slug == 'profile')
          .title,
      'Draft title before upload',
    );
  });

  testWidgets('upload reports saved only after entry persistence succeeds', (
    tester,
  ) async {
    final backend = _FakePortfolioBackend();
    await _signInAndOpenEntryEditor(tester, backend);

    final uploadButton = find.text('Upload File');
    await tester.ensureVisible(uploadButton);
    await tester.tap(uploadButton);
    await tester.pumpAndSettle();

    expect(backend.uploadedMedia, 1);
    expect(backend.entrySaveAttempts, 1);
    expect(
      find.text('File "portrait.png" berhasil diupload & entry tersimpan.'),
      findsOneWidget,
    );
  });
}

Future<void> _selectProject(WidgetTester tester) async {
  await tester.tap(find.byType(DropdownButton<String>));
  await tester.pumpAndSettle();
  await tester.tap(find.text('Necliv Application').last);
  await tester.pumpAndSettle();
}

Future<void> _signInAndOpenEntryEditor(
  WidgetTester tester,
  _FakePortfolioBackend backend,
) async {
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
  expect(find.text('Upload File'), findsOneWidget);
}

FilePickerResult _fileResult({
  String name = 'portrait.png',
  Uint8List? bytes,
  int? size,
  bool unreadable = false,
}) => FilePickerResult([
  PlatformFile(
    name: name,
    size: size ?? bytes?.length ?? 4,
    bytes: unreadable ? null : bytes ?? Uint8List.fromList([1, 2, 3, 4]),
  ),
]);

class _FakeFilePicker extends FilePickerPlatform {
  FilePickerResult? result = _fileResult();
  Object? error;
  Completer<FilePickerResult?>? completer;
  int pickCalls = 0;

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
  }) async {
    pickCalls++;
    if (error case final error?) throw error;
    return completer?.future ?? result;
  }
}

class _FakePortfolioBackend extends DisabledPortfolioBackend {
  _FakePortfolioBackend({
    this.failEntrySave = false,
    this.failMediaUpload = false,
    this.isConfigured = true,
    this.mediaUploadCompleter,
  });

  @override
  final bool isConfigured;
  bool failEntrySave;
  final bool failMediaUpload;
  final Completer<String>? mediaUploadCompleter;
  Completer<List<PortfolioEntry>?>? nextRemoteEntries;
  int uploadedMedia = 0;
  int entrySaveAttempts = 0;
  final uploadedByteLengths = <int>[];
  final uploadedContentTypes = <String?>[];
  List<PortfolioEntry>? lastSavedEntries;

  @override
  Future<PortfolioAuthUser> signInWithEmail({
    required String email,
    required String password,
  }) async => PortfolioAuthUser(
    distinctId: 'test-admin-uid',
    email: email,
    isLocalDraft: false,
  );

  @override
  Future<List<PortfolioEntry>?> loadEntries() async => null;

  @override
  Future<void> saveEntries(List<PortfolioEntry> entries) async {
    entrySaveAttempts++;
    lastSavedEntries = List.of(entries);
    if (failEntrySave) {
      throw const PortfolioBackendException('Entry save failed.');
    }
  }

  @override
  Future<String> uploadEntryMedia({
    required String entrySlug,
    required String fileName,
    required Uint8List bytes,
    String? contentType,
  }) async {
    uploadedMedia++;
    uploadedByteLengths.add(bytes.length);
    uploadedContentTypes.add(contentType);
    if (failMediaUpload) {
      throw const PortfolioBackendException('Media upload failed.');
    }
    final completer = mediaUploadCompleter;
    if (completer != null) return completer.future;
    return 'https://storage.example.test/$entrySlug/$fileName';
  }
}
