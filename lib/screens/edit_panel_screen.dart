import 'dart:typed_data';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';

import '../controllers/portfolio_controller.dart';
import '../models/portfolio_models.dart';
import '../theme/moru_tokens.dart';
import '../theme/quiet_editorial_icons.dart';
import '../theme/quiet_editorial_theme.dart';
import '../widgets/entry_detail_view.dart';
import '../widgets/glass_container.dart';
import '../widgets/neumorphic_surface.dart';
import '../widgets/section_heading.dart';
import '../widgets/neumorphic_controls.dart';

enum _EditPanelMode { page, entries, contact, messages }

class EditPanelScreen extends StatefulWidget {
  const EditPanelScreen({super.key, required this.controller});

  final PortfolioController controller;

  @override
  State<EditPanelScreen> createState() => _EditPanelScreenState();
}

class _EditPanelScreenState extends State<EditPanelScreen> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  final _titleController = TextEditingController();
  final _titleEnController = TextEditingController();
  final _subtitleController = TextEditingController();
  final _subtitleEnController = TextEditingController();
  final _periodController = TextEditingController();
  final _locationController = TextEditingController();
  final _summaryController = TextEditingController();
  final _summaryEnController = TextEditingController();
  final _previewAssetPathController = TextEditingController();

  final _bulletsController = TextEditingController();
  final _bulletsEnController = TextEditingController();
  final _detailsController = TextEditingController();
  final _detailsEnController = TextEditingController();

  final _tagsController = TextEditingController();
  final _categoriesController = TextEditingController();
  final _outcomesController = TextEditingController();
  final _learningsController = TextEditingController();

  final _contactLocationController = TextEditingController();
  final _contactPhoneController = TextEditingController();
  final _contactEmailController = TextEditingController();
  final _contactLinkedInController = TextEditingController();
  final _contactCvUriController = TextEditingController();
  final _sectionTitleController = TextEditingController();
  final _sectionTitleEnController = TextEditingController();
  final _profileTitleController = TextEditingController();
  final _profileTitleEnController = TextEditingController();
  final _profileSubtitleController = TextEditingController();
  final _profileSubtitleEnController = TextEditingController();
  final _profileSummaryController = TextEditingController();
  final _profileSummaryEnController = TextEditingController();
  final _currentlyExploringController = TextEditingController();
  final _featuredProjectsController = TextEditingController();

  String? _selectedSlug;
  String? _selectedSectionId;
  List<PortfolioMediaItem> _mediaItems = const [];
  PortfolioLanguage _editLanguage = PortfolioLanguage.id;
  _EditPanelMode _mode = _EditPanelMode.page;
  bool _isUploadingMedia = false;
  bool _isSavingEntry = false;
  bool _isLoadingSelectedEntry = false;
  bool _hasEditedSelectedEntry = false;
  bool _isLoadingPageSettings = false;
  bool _hasEditedPageSettings = false;
  bool _isSavingPageSettings = false;
  int _selectedEntryEditRevision = 0;
  PortfolioEntry? _selectedEntrySnapshot;
  PortfolioEntry? _profileSnapshot;
  PortfolioPageSettings? _pageSettingsSnapshot;

  PortfolioController get _controller => widget.controller;

  @override
  void initState() {
    super.initState();
    _controller.addListener(_handleControllerChanged);
    _selectedSlug = _controller.entries.first.slug;
    _selectedSectionId = _controller.sections.first.id;
    _loadSelectedEntry();
    _loadContactActions();
    _loadSelectedSection();
    _loadPageSettings();

    // Listeners for Live Preview updates
    for (final controller in [
      _titleController,
      _titleEnController,
      _subtitleController,
      _subtitleEnController,
      _periodController,
      _locationController,
      _summaryController,
      _summaryEnController,
      _previewAssetPathController,
      _bulletsController,
      _bulletsEnController,
      _detailsController,
      _detailsEnController,
      _tagsController,
      _categoriesController,
      _outcomesController,
      _learningsController,
    ]) {
      controller.addListener(() {
        if (_isLoadingSelectedEntry) return;
        _hasEditedSelectedEntry = true;
        _selectedEntryEditRevision++;
        setState(() {});
      });
    }
    _contactLocationController.addListener(() => setState(() {}));
    _contactPhoneController.addListener(() => setState(() {}));
    _contactEmailController.addListener(() => setState(() {}));
    _contactLinkedInController.addListener(() => setState(() {}));
    _contactCvUriController.addListener(() => setState(() {}));
    for (final controller in [
      _profileTitleController,
      _profileTitleEnController,
      _profileSubtitleController,
      _profileSubtitleEnController,
      _profileSummaryController,
      _profileSummaryEnController,
      _currentlyExploringController,
      _featuredProjectsController,
    ]) {
      controller.addListener(() {
        if (_isLoadingPageSettings) return;
        _hasEditedPageSettings = true;
        setState(() {});
      });
    }
  }

  @override
  void dispose() {
    _controller.removeListener(_handleControllerChanged);
    _emailController.dispose();
    _passwordController.dispose();
    _titleController.dispose();
    _titleEnController.dispose();
    _subtitleController.dispose();
    _subtitleEnController.dispose();
    _periodController.dispose();
    _locationController.dispose();
    _summaryController.dispose();
    _summaryEnController.dispose();
    _previewAssetPathController.dispose();
    _bulletsController.dispose();
    _bulletsEnController.dispose();
    _detailsController.dispose();
    _detailsEnController.dispose();
    _tagsController.dispose();
    _categoriesController.dispose();
    _outcomesController.dispose();
    _learningsController.dispose();
    _contactLocationController.dispose();
    _contactPhoneController.dispose();
    _contactEmailController.dispose();
    _contactLinkedInController.dispose();
    _contactCvUriController.dispose();
    _sectionTitleController.dispose();
    _sectionTitleEnController.dispose();
    _profileTitleController.dispose();
    _profileTitleEnController.dispose();
    _profileSubtitleController.dispose();
    _profileSubtitleEnController.dispose();
    _profileSummaryController.dispose();
    _profileSummaryEnController.dispose();
    _currentlyExploringController.dispose();
    _featuredProjectsController.dispose();
    super.dispose();
  }

  void _handleControllerChanged() {
    if (!mounted) return;

    final selectedEntry = _selectedSlug == null
        ? null
        : _controller.entryBySlug[_selectedSlug];
    if (selectedEntry == null) {
      _selectedSlug = _controller.entries.firstOrNull?.slug;
      _loadSelectedEntry();
    } else if (!_hasEditedSelectedEntry &&
        selectedEntry != _selectedEntrySnapshot) {
      _loadSelectedEntry();
    }

    if (_selectedSectionId != null &&
        _controller.sectionById[_selectedSectionId] == null) {
      _selectedSectionId = _controller.sections.firstOrNull?.id;
      _loadSelectedSection();
    }
    if (!_hasEditedPageSettings &&
        (_pageSettingsSnapshot != _controller.pageSettings ||
            _profileSnapshot != _controller.entryBySlug['profile'])) {
      _loadPageSettings();
    }
    setState(() {});
  }

  Future<void> _signIn() async {
    await _controller.signIn(
      email: _emailController.text,
      password: _passwordController.text,
    );
    if (!mounted) return;
    _loadSelectedEntry();
    _loadContactActions();
    _loadSelectedSection();
    _loadPageSettings();
    setState(() {});
  }

  void _loadSelectedEntry() {
    final entry = _controller.entryBySlug[_selectedSlug];
    if (entry == null) return;

    _isLoadingSelectedEntry = true;
    try {
      _titleController.text = entry.title;
      _titleEnController.text = entry.titleEn ?? '';
      _subtitleController.text = entry.subtitle ?? '';
      _subtitleEnController.text = entry.subtitleEn ?? '';
      _periodController.text = entry.period ?? '';
      _locationController.text = entry.location ?? '';
      _summaryController.text = entry.summary;
      _summaryEnController.text = entry.summaryEn ?? '';
      _previewAssetPathController.text = entry.previewAssetPath ?? '';
      _bulletsController.text = entry.bullets.join('\n');
      _bulletsEnController.text = entry.bulletsEn.join('\n');
      _detailsController.text = entry.detailParagraphs.join('\n\n');
      _detailsEnController.text = entry.detailParagraphsEn.join('\n\n');
      _tagsController.text = entry.tags.join('\n');
      _categoriesController.text = entry.categories.join('\n');
      _outcomesController.text = entry.outcomes.join('\n');
      _learningsController.text = entry.learnings.join('\n');
      _mediaItems = List<PortfolioMediaItem>.of(entry.mediaItems);
      _selectedEntrySnapshot = entry;
      _hasEditedSelectedEntry = false;
    } finally {
      _isLoadingSelectedEntry = false;
    }
  }

  void _loadContactActions() {
    for (final action in _controller.contactActions) {
      switch (action.label) {
        case 'Lokasi':
          _contactLocationController.text = action.value;
          break;
        case 'Telepon':
          _contactPhoneController.text = action.value;
          break;
        case 'Email':
          _contactEmailController.text = action.value;
          break;
        case 'LinkedIn':
          _contactLinkedInController.text = action.value;
          break;
        case 'CV':
          _contactCvUriController.text = action.uri?.toString() ?? '';
          break;
      }
    }
  }

  PortfolioSection? _selectedSection() {
    if (_selectedSectionId == null) return null;
    return _controller.sectionById[_selectedSectionId];
  }

  void _loadSelectedSection() {
    final section = _selectedSection();
    if (section == null) return;

    _sectionTitleController.text = section.title;
    _sectionTitleEnController.text = section.titleEn ?? '';
  }

  void _loadPageSettings() {
    final profile = _controller.entryBySlug['profile'];
    _isLoadingPageSettings = true;
    try {
      if (profile != null) {
        _profileTitleController.text = profile.title;
        _profileTitleEnController.text = profile.titleEn ?? '';
        _profileSubtitleController.text = profile.subtitle ?? '';
        _profileSubtitleEnController.text = profile.subtitleEn ?? '';
        _profileSummaryController.text = profile.summary;
        _profileSummaryEnController.text = profile.summaryEn ?? '';
      }

      _currentlyExploringController.text = _controller
          .pageSettings
          .currentlyExploring
          .join('\n');
      _featuredProjectsController.text = _controller
          .pageSettings
          .featuredProjectSlugs
          .join('\n');
      _hasEditedPageSettings = false;
      _profileSnapshot = profile;
      _pageSettingsSnapshot = _controller.pageSettings;
    } finally {
      _isLoadingPageSettings = false;
    }
  }

  PortfolioEntry? _getCurrentEditedEntry() {
    final entry = _controller.entryBySlug[_selectedSlug];
    if (entry == null) return null;

    return PortfolioEntry(
      slug: entry.slug,
      kind: entry.kind,
      title: _titleController.text.trim().isEmpty
          ? 'Untitled'
          : _titleController.text.trim(),
      titleEn: _nullableText(_titleEnController),
      subtitle: _nullableText(_subtitleController),
      subtitleEn: _nullableText(_subtitleEnController),
      period: _nullableText(_periodController),
      location: _nullableText(_locationController),
      summary: _summaryController.text.trim(),
      summaryEn: _nullableText(_summaryEnController),
      previewAssetPath: _nullableText(_previewAssetPathController),
      bullets: _lines(_bulletsController),
      bulletsEn: _lines(_bulletsEnController),
      detailParagraphs: _paragraphs(_detailsController),
      detailParagraphsEn: _paragraphs(_detailsEnController),
      tags: _lines(_tagsController),
      categories: _lines(_categoriesController),
      outcomes: _lines(_outcomesController),
      learnings: _lines(_learningsController),
      mediaItems: List<PortfolioMediaItem>.of(_mediaItems),
      // Preserve the curated gallery; omitting it would persist an empty
      // list to Firestore on save (the merge guard keeps local items
      // winning, but the stored doc would lose the gallery).
      previewItems: entry.previewItems,
    );
  }

  Future<bool> _saveSelectedEntry() async {
    final entry = _getCurrentEditedEntry();
    if (entry == null) return false;
    return _persistEntry(entry);
  }

  Future<bool> _persistEntry(PortfolioEntry entry) async {
    final editRevision = _selectedEntryEditRevision;
    setState(() => _isSavingEntry = true);
    try {
      final saved = await _controller.saveEntry(entry);
      if (saved &&
          _selectedSlug == entry.slug &&
          _selectedEntryEditRevision == editRevision) {
        _selectedEntrySnapshot = entry;
        _hasEditedSelectedEntry = false;
      }
      return saved;
    } finally {
      if (mounted) setState(() => _isSavingEntry = false);
    }
  }

  Future<void> _saveSelectedSection() async {
    final section = _selectedSection();
    if (section == null) return;

    final title = _sectionTitleController.text.trim();
    await _controller.saveSection(
      section.copyWith(
        title: title.isEmpty ? section.title : title,
        titleEn: _nullableText(_sectionTitleEnController),
        replaceTitleEn: true,
      ),
    );
  }

  Future<void> _savePageSettings() async {
    if (_isSavingPageSettings) return;
    setState(() => _isSavingPageSettings = true);
    final profile = _controller.entryBySlug['profile'];
    try {
      await _savePageSettingsChanges();
      if (!_hasEditedPageSettings) {
        _profileSnapshot = _controller.entryBySlug['profile'] ?? profile;
        _pageSettingsSnapshot = _controller.pageSettings;
      }
    } finally {
      if (mounted) setState(() => _isSavingPageSettings = false);
    }
  }

  Future<void> _savePageSettingsChanges() async {
    final profile = _controller.entryBySlug['profile'];
    if (profile != null) {
      await _controller.saveEntry(
        PortfolioEntry(
          slug: profile.slug,
          kind: profile.kind,
          title: _profileTitleController.text.trim().isEmpty
              ? profile.title
              : _profileTitleController.text.trim(),
          titleEn: _nullableText(_profileTitleEnController),
          subtitle: _nullableText(_profileSubtitleController),
          subtitleEn: _nullableText(_profileSubtitleEnController),
          period: profile.period,
          location: profile.location,
          summary: _profileSummaryController.text.trim().isEmpty
              ? profile.summary
              : _profileSummaryController.text.trim(),
          summaryEn: _nullableText(_profileSummaryEnController),
          bullets: profile.bullets,
          bulletsEn: profile.bulletsEn,
          detailParagraphs: profile.detailParagraphs,
          detailParagraphsEn: profile.detailParagraphsEn,
          tags: profile.tags,
          categories: profile.categories,
          outcomes: profile.outcomes,
          learnings: profile.learnings,
          mediaItems: profile.mediaItems,
          previewAssetPath: profile.previewAssetPath,
          previewItems: profile.previewItems,
        ),
      );
    }

    await _saveSelectedSection();

    await _controller.savePageSettings(
      _controller.pageSettings.copyWith(
        currentlyExploring: _lines(_currentlyExploringController),
        featuredProjectSlugs: _lines(_featuredProjectsController),
      ),
    );
  }

  Future<void> _createNewEntry() async {
    final newSlug = 'entry-${DateTime.now().millisecondsSinceEpoch}';
    final newEntry = PortfolioEntry(
      slug: newSlug,
      kind: PortfolioEntryKind.project,
      title: 'Judul Baru',
      summary: 'Ringkasan konten baru...',
      detailParagraphs: const [],
    );
    await _controller.saveEntry(newEntry);
    setState(() {
      _selectedSlug = newSlug;
      _loadSelectedEntry();
    });
  }

  Future<void> _deleteEntry() async {
    if (_selectedSlug == null || _selectedSlug == 'profile') {
      return; // protect profile
    }

    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Hapus Portofolio?'),
        content: const Text('Data ini akan dihapus secara permanen.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Batal'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: Theme.of(context).colorScheme.error,
            ),
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );

    if (confirm == true) {
      await _controller.deleteEntry(_selectedSlug!);
    }
  }

  Future<void> _saveContactActions() {
    final updatedActions = _controller.contactActions
        .map((action) {
          return switch (action.label) {
            'Lokasi' => action.copyWith(
              value: _contactLocationController.text.trim(),
            ),
            'Telepon' => action.copyWith(
              value: _contactPhoneController.text.trim(),
              uri: _phoneUri(_contactPhoneController.text),
              replaceUri: true,
            ),
            'Email' => action.copyWith(
              value: _contactEmailController.text.trim(),
              uri: _emailUri(_contactEmailController.text),
              replaceUri: true,
            ),
            'LinkedIn' => action.copyWith(
              value: _contactLinkedInController.text.trim(),
              uri: _webUri(_contactLinkedInController.text),
              replaceUri: true,
            ),
            'CV' => action.copyWith(
              uri: _cvUri(_contactCvUriController.text),
              replaceUri: true,
            ),
            _ => action,
          };
        })
        .toList(growable: false);

    return _controller.saveContactActions(updatedActions);
  }

  Uri? _phoneUri(String phone) {
    final normalized = phone.replaceAll(RegExp(r'[^0-9+]'), '');
    if (normalized.isEmpty) return null;

    final whatsappNumber = normalized
        .replaceFirst(RegExp(r'^\+'), '')
        .replaceFirst(RegExp(r'^0'), '62');
    return Uri.parse('https://wa.me/$whatsappNumber');
  }

  Uri? _emailUri(String email) {
    final normalized = email.trim();
    return normalized.isEmpty
        ? null
        : Uri.https('mail.google.com', '/mail/', {
            'view': 'cm',
            'fs': '1',
            'to': normalized,
          });
  }

  Uri? _webUri(String value) {
    final normalized = value.trim();
    if (normalized.isEmpty) return null;
    if (normalized.startsWith('http://') || normalized.startsWith('https://')) {
      return Uri.tryParse(normalized);
    }
    return Uri.tryParse('https://$normalized');
  }

  Uri? _cvUri(String value) {
    final normalized = value.trim();
    if (normalized.isEmpty) {
      return Uri.base.resolve('cv_muhammad_varian_warrick.pdf');
    }
    final parsed = Uri.tryParse(normalized);
    if (parsed == null) {
      return Uri.base.resolve('cv_muhammad_varian_warrick.pdf');
    }
    return parsed.hasScheme ? parsed : Uri.base.resolve(normalized);
  }

  String? _nullableText(TextEditingController controller) {
    final value = controller.text.trim();
    return value.isEmpty ? null : value;
  }

  List<String> _lines(TextEditingController controller) {
    return controller.text
        .split('\n')
        .map((line) => line.trim())
        .where((line) => line.isNotEmpty)
        .toList();
  }

  List<String> _paragraphs(TextEditingController controller) {
    return controller.text
        .split(RegExp(r'\n\s*\n'))
        .map((paragraph) => paragraph.trim())
        .where((paragraph) => paragraph.isNotEmpty)
        .toList();
  }

  Future<void> _addManualMedia() async {
    final item = await showDialog<PortfolioMediaItem>(
      context: context,
      builder: (context) => const _MediaItemDialog(),
    );
    if (item == null) return;

    setState(() {
      _mediaItems = [..._mediaItems, item];
      _hasEditedSelectedEntry = true;
      _selectedEntryEditRevision++;
    });
  }

  Future<void> _editMediaItem(int index) async {
    final existing = _mediaItems[index];
    final item = await showDialog<PortfolioMediaItem>(
      context: context,
      builder: (context) => _MediaItemDialog(initialItem: existing),
    );
    if (item == null) return;

    setState(() {
      _mediaItems = [
        ..._mediaItems.take(index),
        item,
        ..._mediaItems.skip(index + 1),
      ];
      _hasEditedSelectedEntry = true;
      _selectedEntryEditRevision++;
    });
  }

  void _removeMediaItem(int index) {
    setState(() {
      _mediaItems = [
        ..._mediaItems.take(index),
        ..._mediaItems.skip(index + 1),
      ];
      _hasEditedSelectedEntry = true;
      _selectedEntryEditRevision++;
    });
  }

  Future<void> _uploadMediaFile() async {
    final slug = _selectedSlug;
    if (slug == null || _isUploadingMedia) return;

    if (!_controller.isFirebaseConfigured) {
      _showSnack(
        'Upload file membutuhkan Firebase aktif. Silakan gunakan "Tambah Link / URL".',
        isError: true,
      );
      return;
    }

    setState(() => _isUploadingMedia = true);
    FilePickerResult? result;
    try {
      result = await FilePicker.pickFiles(
        type: FileType.custom,
        allowMultiple: false,
        withData: true,
        allowedExtensions: const [
          'jpg',
          'jpeg',
          'png',
          'gif',
          'webp',
          'bmp',
          'svg',
          'heic',
          'mp4',
          'mov',
          'webm',
          'mkv',
          'avi',
          'pdf',
          'doc',
          'docx',
          'ppt',
          'pptx',
          'xls',
          'xlsx',
          'csv',
          'txt',
          'zip',
          'rar',
        ],
      );
    } catch (error) {
      if (!mounted) return;
      setState(() => _isUploadingMedia = false);
      _showSnack('Gagal membuka file picker: $error', isError: true);
      return;
    }

    if (!mounted) return;
    if (result == null || result.files.isEmpty) {
      setState(() => _isUploadingMedia = false);
      return;
    }

    final file = result.files.single;
    final bytes = file.bytes;

    if (bytes == null || bytes.isEmpty) {
      setState(() => _isUploadingMedia = false);
      _showSnack(
        'Isi file tidak bisa dibaca. Pastikan browser mengizinkan akses file atau coba file lain.',
        isError: true,
      );
      return;
    }

    // Validasi ukuran file (batas 25 MB).
    const maxBytes = 25 * 1024 * 1024;
    if (bytes.length > maxBytes) {
      setState(() => _isUploadingMedia = false);
      _showSnack(
        'Ukuran file ${_formatBytes(bytes.length)} melebihi batas 25 MB. '
        'Silakan kompres atau pilih file yang lebih kecil.',
        isError: true,
      );
      return;
    }

    _showSnack('Mengunggah ${file.name}...');

    final entrySlug = slug;
    final originalEntry = _controller.entryBySlug[entrySlug];
    if (originalEntry == null) {
      if (mounted) setState(() => _isUploadingMedia = false);
      return;
    }

    try {
      final url = await _controller.uploadEntryMedia(
        entrySlug: slug,
        fileName: file.name,
        bytes: Uint8List.fromList(bytes),
        contentType: _contentTypeForFile(file.name),
      );

      if (!mounted) return;
      setState(() => _isUploadingMedia = false);
      if (url == null) {
        _showSnack(
          _controller.statusMessage ?? 'Upload gagal. Coba lagi.',
          isError: true,
        );
        return;
      }

      final title = file.name.replaceFirst(RegExp(r'\.[^.]+$'), '');
      final mediaItem = PortfolioMediaItem(
        kind: _mediaKindFromFileName(file.name),
        title: title.isEmpty ? file.name : title,
        url: url,
        fileName: file.name,
        contentType: _contentTypeForFile(file.name),
      );
      final draftEntry = _selectedSlug == entrySlug
          ? _getCurrentEditedEntry()
          : null;
      final entryToSave = draftEntry ?? originalEntry;
      final updatedEntry = entryToSave.copyWith(
        mediaItems: [...entryToSave.mediaItems, mediaItem],
      );
      if (_selectedSlug == entrySlug) {
        setState(() {
          _mediaItems = [..._mediaItems, mediaItem];
          _hasEditedSelectedEntry = true;
          _selectedEntryEditRevision++;
        });
      }

      // Auto-save uploaded media against original entry, even if selection changes.
      setState(() => _isUploadingMedia = true);
      final saved = _selectedSlug == entrySlug
          ? await _persistEntry(updatedEntry)
          : await _controller.saveEntry(updatedEntry);
      if (!mounted) return;
      if (saved) {
        _showSnack(
          'File "${file.name}" berhasil diupload & entry tersimpan.',
          isSuccess: true,
        );
      } else {
        _showSnack(
          'File "${file.name}" berhasil diupload, tetapi entry belum tersimpan. '
          'Silakan tekan tombol Simpan.',
          isError: true,
        );
      }
    } finally {
      if (mounted) setState(() => _isUploadingMedia = false);
    }
  }

  void _showSnack(
    String message, {
    bool isError = false,
    bool isSuccess = false,
  }) {
    final messenger = ScaffoldMessenger.maybeOf(context);
    if (messenger == null) return;
    final theme = Theme.of(context);
    final quiet = theme.extension<QuietEditorialTokens>();
    final quietStatus = quiet == null
        ? null
        : isError
        ? quiet.danger
        : isSuccess
        ? quiet.success
        : quiet.info;
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            message,
            style: quietStatus == null
                ? null
                : TextStyle(color: quietStatus.text),
          ),
          behavior: SnackBarBehavior.floating,
          backgroundColor: quiet == null
              ? (isError ? theme.colorScheme.error : null)
              : quietStatus!.surface,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(
              quiet == null ? MoruRadius.control : 2,
            ),
            side: BorderSide(color: quietStatus?.border ?? Colors.transparent),
          ),
        ),
      );
  }

  ButtonStyle? _quietSegmentButtonStyle(BuildContext context) {
    final tokens = Theme.of(context).extension<QuietEditorialTokens>();
    if (tokens == null) return null;
    return ButtonStyle(
      minimumSize: const WidgetStatePropertyAll(Size(44, 44)),
      padding: const WidgetStatePropertyAll(
        EdgeInsets.symmetric(horizontal: MoruSpacing.md),
      ),
      shape: const WidgetStatePropertyAll(
        RoundedRectangleBorder(
          borderRadius: BorderRadius.all(Radius.circular(2)),
        ),
      ),
      foregroundColor: WidgetStateProperty.resolveWith(
        (states) => states.contains(WidgetState.selected)
            ? tokens.textPrimary
            : tokens.textSecondary,
      ),
      backgroundColor: WidgetStateProperty.resolveWith(
        (states) => states.contains(WidgetState.selected)
            ? tokens.selection
            : Colors.transparent,
      ),
      side: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.focused)) {
          return BorderSide(color: tokens.focus, width: 2);
        }
        return BorderSide(
          color: states.contains(WidgetState.selected)
              ? tokens.borderStrong
              : tokens.borderSubtle,
        );
      }),
    );
  }

  String _formatBytes(int bytes) {
    if (bytes < 1024) return '$bytes B';
    if (bytes < 1024 * 1024) return '${(bytes / 1024).toStringAsFixed(1)} KB';
    if (bytes < 1024 * 1024 * 1024) {
      return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';
    }
    return '${(bytes / (1024 * 1024 * 1024)).toStringAsFixed(2)} GB';
  }

  PortfolioMediaKind _mediaKindFromFileName(String fileName) {
    final extension = fileName.split('.').last.toLowerCase();
    if (['jpg', 'jpeg', 'png', 'gif', 'webp'].contains(extension)) {
      return PortfolioMediaKind.image;
    }
    if (['mp4', 'mov', 'webm'].contains(extension)) {
      return PortfolioMediaKind.video;
    }
    return PortfolioMediaKind.document;
  }

  String? _contentTypeForFile(String fileName) {
    final extension = fileName.split('.').last.toLowerCase();
    return switch (extension) {
      'jpg' || 'jpeg' => 'image/jpeg',
      'png' => 'image/png',
      'gif' => 'image/gif',
      'webp' => 'image/webp',
      'bmp' => 'image/bmp',
      'svg' => 'image/svg+xml',
      'heic' => 'image/heic',
      'mp4' => 'video/mp4',
      'mov' => 'video/quicktime',
      'webm' => 'video/webm',
      'mkv' => 'video/x-matroska',
      'avi' => 'video/x-msvideo',
      'pdf' => 'application/pdf',
      'doc' => 'application/msword',
      'docx' =>
        'application/vnd.openxmlformats-officedocument.wordprocessingml.document',
      'ppt' => 'application/vnd.ms-powerpoint',
      'pptx' =>
        'application/vnd.openxmlformats-officedocument.presentationml.presentation',
      'xls' => 'application/vnd.ms-excel',
      'xlsx' =>
        'application/vnd.openxmlformats-officedocument.spreadsheetml.sheet',
      'csv' => 'text/csv',
      'txt' => 'text/plain',
      'zip' => 'application/zip',
      'rar' => 'application/vnd.rar',
      _ => null,
    };
  }

  @override
  Widget build(BuildContext context) {
    if (!_controller.isSignedIn) {
      final tokens = QuietEditorialTokens.of(context);
      final theme = Theme.of(context);
      return Scaffold(
        backgroundColor: tokens.canvas,
        body: SafeArea(
          child: LayoutBuilder(
            builder: (context, constraints) {
              final isNarrow = constraints.maxWidth < 640;
              return SingleChildScrollView(
                padding: EdgeInsets.fromLTRB(
                  isNarrow ? 24 : 0,
                  isNarrow ? 32 : 80,
                  isNarrow ? 24 : 0,
                  48,
                ),
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 550),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        TextButton.icon(
                          onPressed: () =>
                              Navigator.of(context).pushReplacementNamed('/'),
                          icon: const Icon(QuietEditorialIcons.back, size: 15),
                          label: const Text('Kembali ke indeks'),
                        ),
                        const SizedBox(height: 32),
                        Text(
                          'Edit Panel',
                          style: QuietEditorialTheme.withWeight(
                            theme.textTheme.titleMedium,
                            FontWeight.w500,
                          ),
                        ),
                        const SizedBox(height: 28),
                        _LoginForm(
                          emailController: _emailController,
                          passwordController: _passwordController,
                          isBusy: _controller.isBusy,
                          firebaseConfigured: _controller.isFirebaseConfigured,
                          language: _controller.language,
                          onSignIn: _signIn,
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      );
    }

    final isDesktop = MediaQuery.sizeOf(context).width >= MoruBreakpoint.wide;
    final editorialTokens = Theme.of(context).extension<QuietEditorialTokens>();

    return Scaffold(
      backgroundColor:
          editorialTokens?.canvas ?? Theme.of(context).scaffoldBackgroundColor,
      body: SafeArea(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Left Pane: Editor
            Container(
              width: isDesktop ? 600 : MediaQuery.sizeOf(context).width,
              decoration: BoxDecoration(
                color:
                    editorialTokens?.canvas ??
                    Theme.of(context).scaffoldBackgroundColor,
                border: Border(
                  right: BorderSide(
                    color:
                        editorialTokens?.borderSubtle ??
                        Theme.of(context).dividerColor.withValues(alpha: 0.1),
                  ),
                ),
              ),
              child: Column(
                children: [
                  _buildEditorHeader(context),
                  Expanded(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.all(MoruSpacing.xl),
                      child: _buildEditorForm(context),
                    ),
                  ),
                ],
              ),
            ),

            // Right Pane: Live Preview
            if (isDesktop)
              Expanded(
                child: Container(
                  color:
                      editorialTokens?.canvas ??
                      Theme.of(context).scaffoldBackgroundColor,
                  child: Column(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: MoruSpacing.xxl,
                          vertical: MoruSpacing.lg,
                        ),
                        decoration: BoxDecoration(
                          color:
                              editorialTokens?.canvas ??
                              Theme.of(context).scaffoldBackgroundColor,
                          border: Border(
                            bottom: BorderSide(
                              color:
                                  editorialTokens?.borderSubtle ??
                                  Theme.of(context).dividerColor,
                            ),
                          ),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.visibility_outlined,
                              size: 18,
                              color:
                                  editorialTokens?.textSecondary ??
                                  Theme.of(context).colorScheme.primary,
                            ),
                            const SizedBox(width: MoruSpacing.sm),
                            Text(
                              'Live Preview',
                              style: Theme.of(context).textTheme.labelLarge
                                  ?.copyWith(
                                    color:
                                        editorialTokens?.textSecondary ??
                                        Theme.of(context).colorScheme.primary,
                                  ),
                            ),
                          ],
                        ),
                      ),
                      Expanded(
                        child: SingleChildScrollView(
                          child: Padding(
                            padding: const EdgeInsets.all(MoruSpacing.xxxl),
                            child: Center(
                              child: ConstrainedBox(
                                constraints: const BoxConstraints(
                                  maxWidth: 800,
                                ),
                                child: _buildLivePreview(context),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _editorialTag(BuildContext context, String label) {
    final tokens = Theme.of(context).extension<QuietEditorialTokens>();
    if (tokens == null) return NeumorphicTag(label: label);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        border: Border.all(color: tokens.borderSubtle),
        borderRadius: BorderRadius.circular(2),
      ),
      child: Text(label, style: Theme.of(context).textTheme.labelSmall),
    );
  }

  Widget _buildLivePreview(BuildContext context) {
    final theme = Theme.of(context);
    final editorialTokens = theme.extension<QuietEditorialTokens>();

    if (_mode == _EditPanelMode.entries) {
      final entry = _getCurrentEditedEntry();
      return entry != null
          ? EntryDetailView(entry: entry, language: _editLanguage)
          : const SizedBox.shrink();
    }

    if (_mode == _EditPanelMode.messages) {
      return Center(
        child: Text(
          'Select a message to view details.',
          style: theme.textTheme.titleMedium?.copyWith(
            color:
                editorialTokens?.textSecondary ??
                theme.colorScheme.onSurfaceVariant,
          ),
        ),
      );
    }

    if (_mode == _EditPanelMode.contact) {
      final contactRows = [
        ('Lokasi', _contactLocationController.text),
        ('Telepon', _contactPhoneController.text),
        ('Email', _contactEmailController.text),
        ('LinkedIn', _contactLinkedInController.text),
        (
          'CV PDF',
          _contactCvUriController.text.isEmpty
              ? 'cv_muhammad_varian_warrick.pdf'
              : _contactCvUriController.text,
        ),
      ];

      return _editorialSurface(
        context,
        padding: const EdgeInsets.all(MoruSpacing.xxl),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SectionHeading(title: 'CONTACT PREVIEW'),
            const SizedBox(height: MoruSpacing.lg),
            for (final row in contactRows) ...[
              Text(
                row.$1,
                style: theme.textTheme.labelMedium?.copyWith(
                  color:
                      theme.extension<QuietEditorialTokens>()?.textSecondary ??
                      theme.colorScheme.primary,
                ),
              ),
              const SizedBox(height: MoruSpacing.xs),
              Text(row.$2.isEmpty ? '-' : row.$2),
              const SizedBox(height: MoruSpacing.lg),
            ],
          ],
        ),
      );
    }

    final featuredSlugs = _lines(_featuredProjectsController);
    final exploringItems = _lines(_currentlyExploringController);
    final title =
        _editLanguage == PortfolioLanguage.en &&
            _profileTitleEnController.text.trim().isNotEmpty
        ? _profileTitleEnController.text.trim()
        : _profileTitleController.text.trim();
    final subtitle =
        _editLanguage == PortfolioLanguage.en &&
            _profileSubtitleEnController.text.trim().isNotEmpty
        ? _profileSubtitleEnController.text.trim()
        : _profileSubtitleController.text.trim();
    final summary =
        _editLanguage == PortfolioLanguage.en &&
            _profileSummaryEnController.text.trim().isNotEmpty
        ? _profileSummaryEnController.text.trim()
        : _profileSummaryController.text.trim();

    return _editorialSurface(
      context,
      padding: const EdgeInsets.all(MoruSpacing.xxl),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SectionHeading(
            title: _editLanguage == PortfolioLanguage.en
                ? 'HOMEPAGE PREVIEW'
                : 'PRATINJAU HALAMAN UTAMA',
          ),
          const SizedBox(height: MoruSpacing.lg),
          Text(
            title.isEmpty ? 'Muhammad Varian Warrick' : title,
            style: theme.textTheme.headlineMedium,
          ),
          if (subtitle.isNotEmpty) ...[
            const SizedBox(height: MoruSpacing.sm),
            Text(
              subtitle,
              style: theme.textTheme.titleMedium?.copyWith(
                color:
                    editorialTokens?.textSecondary ?? theme.colorScheme.primary,
              ),
            ),
          ],
          const SizedBox(height: MoruSpacing.lg),
          Text(
            summary.isEmpty
                ? (_editLanguage == PortfolioLanguage.en
                      ? 'Profile summary will appear here.'
                      : 'Ringkasan profil akan tampil di sini.')
                : summary,
            style: theme.textTheme.bodyLarge,
          ),
          const SizedBox(height: MoruSpacing.xl),
          Text(
            _editLanguage == PortfolioLanguage.en
                ? 'Currently exploring'
                : 'Sedang dipelajari',
            style: theme.textTheme.titleSmall,
          ),
          const SizedBox(height: MoruSpacing.sm),
          Wrap(
            spacing: MoruSpacing.sm,
            runSpacing: MoruSpacing.sm,
            children: [
              for (final item in exploringItems) _editorialTag(context, item),
              if (exploringItems.isEmpty)
                _editorialTag(
                  context,
                  _editLanguage == PortfolioLanguage.en
                      ? 'No items yet'
                      : 'Belum ada item',
                ),
            ],
          ),
          const SizedBox(height: MoruSpacing.xl),
          Text(
            _editLanguage == PortfolioLanguage.en
                ? 'Featured project slugs'
                : 'Slug proyek unggulan',
            style: theme.textTheme.titleSmall,
          ),
          const SizedBox(height: MoruSpacing.sm),
          Text(featuredSlugs.isEmpty ? '-' : featuredSlugs.join(', ')),
        ],
      ),
    );
  }

  Widget _buildEditorHeader(BuildContext context) {
    final english = _controller.language == PortfolioLanguage.en;
    final saveLabel = switch (_mode) {
      _EditPanelMode.page =>
        _controller.isFirebaseConfigured
            ? (english ? 'Save page' : 'Simpan halaman')
            : (english ? 'Save page draft' : 'Simpan draft halaman'),
      _EditPanelMode.entries =>
        _controller.isFirebaseConfigured
            ? (english ? 'Save' : 'Simpan')
            : (english ? 'Save draft' : 'Simpan draft'),
      _EditPanelMode.contact =>
        _controller.isFirebaseConfigured
            ? (english ? 'Save contacts' : 'Simpan kontak')
            : (english ? 'Save contact draft' : 'Simpan draft kontak'),
      _EditPanelMode.messages =>
        english ? 'Mark all as read' : 'Tandai semua dibaca',
    };
    final saveAction = switch (_mode) {
      _EditPanelMode.page => _savePageSettings,
      _EditPanelMode.entries => _saveSelectedEntry,
      _EditPanelMode.contact => _saveContactActions,
      _EditPanelMode.messages => () async {},
    };

    final editorialTokens = Theme.of(context).extension<QuietEditorialTokens>();
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: MoruSpacing.xl,
        vertical: MoruSpacing.lg,
      ),
      decoration: editorialTokens == null
          ? NeumorphicTokens.decoration(
              context,
              radius: 0,
              depth: 2,
              showBorder: false,
            )
          : BoxDecoration(
              color: editorialTokens.canvas,
              border: Border(
                bottom: BorderSide(color: editorialTokens.borderSubtle),
              ),
            ),
      child: Column(
        children: [
          Row(
            children: [
              IconButton(
                tooltip: 'Kembali',
                onPressed: () =>
                    Navigator.of(context).pushReplacementNamed('/'),
                icon: const Icon(Icons.arrow_back),
              ),
              const Spacer(),
              FilledButton.icon(
                onPressed:
                    _controller.isBusy ||
                        _isUploadingMedia ||
                        _isSavingEntry ||
                        _isSavingPageSettings
                    ? null
                    : saveAction,
                icon: const Icon(Icons.save_outlined, size: 18),
                label: Text(saveLabel),
              ),
              const SizedBox(width: MoruSpacing.sm),
              IconButton(
                onPressed: _controller.isBusy
                    ? null
                    : () => _controller.signOut(),
                icon: const Icon(Icons.logout),
                tooltip: 'Keluar',
              ),
            ],
          ),
          const SizedBox(height: MoruSpacing.lg),
          Align(
            alignment: Alignment.centerLeft,
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: SegmentedButton<_EditPanelMode>(
                style: _quietSegmentButtonStyle(context),
                segments: const [
                  ButtonSegment(
                    value: _EditPanelMode.page,
                    icon: Icon(Icons.dashboard_customize_outlined),
                    label: Text('Halaman Porto'),
                  ),
                  ButtonSegment(
                    value: _EditPanelMode.entries,
                    icon: Icon(Icons.article_outlined),
                    label: Text('Detail Entry'),
                  ),
                  ButtonSegment(
                    value: _EditPanelMode.contact,
                    icon: Icon(Icons.contact_mail_outlined),
                    label: Text('Kontak'),
                  ),
                  ButtonSegment(
                    value: _EditPanelMode.messages,
                    icon: Icon(Icons.message_outlined),
                    label: Text('Pesan'),
                  ),
                ],
                selected: {_mode},
                onSelectionChanged:
                    _isUploadingMedia || _isSavingEntry || _isSavingPageSettings
                    ? null
                    : (selection) {
                        setState(() {
                          _mode = selection.first;
                        });
                      },
              ),
            ),
          ),
          if (_mode == _EditPanelMode.entries) ...[
            const SizedBox(height: MoruSpacing.lg),
            Row(
              children: [
                Expanded(
                  child: DropdownButtonHideUnderline(
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: MoruSpacing.md,
                      ),
                      decoration: BoxDecoration(
                        color:
                            editorialTokens?.surface ??
                            MoruTokens.colorsFor(
                              Theme.of(context).brightness,
                            ).subtle,
                        border: Border.all(
                          color:
                              editorialTokens?.borderSubtle ??
                              Theme.of(context).dividerColor,
                        ),
                        borderRadius: BorderRadius.circular(2),
                      ),
                      child: DropdownButton<String>(
                        value: _selectedSlug,
                        isExpanded: true,
                        icon: const Icon(Icons.expand_more),
                        items: [
                          for (final entry in _controller.entries)
                            DropdownMenuItem(
                              value: entry.slug,
                              child: Text(
                                entry.title,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                        ],
                        onChanged:
                            _isUploadingMedia ||
                                _isSavingEntry ||
                                _isSavingPageSettings
                            ? null
                            : (value) {
                                if (value != null) {
                                  setState(() {
                                    _selectedSlug = value;
                                    _loadSelectedEntry();
                                  });
                                }
                              },
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: MoruSpacing.sm),
                IconButton.filledTonal(
                  onPressed: _isUploadingMedia || _isSavingEntry
                      ? null
                      : _createNewEntry,
                  icon: const Icon(Icons.add),
                  tooltip: 'Tambah Baru',
                ),
                if (_selectedSlug != 'profile') ...[
                  const SizedBox(width: MoruSpacing.sm),
                  IconButton.filledTonal(
                    style: IconButton.styleFrom(
                      foregroundColor: Theme.of(context).colorScheme.error,
                      backgroundColor: Theme.of(
                        context,
                      ).colorScheme.errorContainer.withValues(alpha: 0.5),
                    ),
                    onPressed: _isUploadingMedia || _isSavingEntry
                        ? null
                        : _deleteEntry,
                    icon: const Icon(Icons.delete_outline),
                    tooltip: 'Hapus',
                  ),
                ],
              ],
            ),
          ],
        ],
      ),
    );
  }

  Widget _editorialSurface(
    BuildContext context, {
    required Widget child,
    EdgeInsetsGeometry padding = const EdgeInsets.all(MoruSpacing.lg),
  }) {
    final tokens = Theme.of(context).extension<QuietEditorialTokens>();
    if (tokens == null) {
      return GlassContainer(
        padding: padding,
        borderRadius: MoruRadius.panel,
        child: child,
      );
    }
    return DecoratedBox(
      decoration: BoxDecoration(
        color: tokens.surface,
        border: Border.all(color: tokens.borderSubtle),
        borderRadius: BorderRadius.circular(2),
      ),
      child: Padding(padding: padding, child: child),
    );
  }

  Widget _buildSectionTitleEditor(BuildContext context) {
    if (_controller.sections.isEmpty) {
      return const SizedBox.shrink();
    }

    final theme = Theme.of(context);
    final selectedSection = _selectedSection();

    return _editorialSurface(
      context,
      padding: const EdgeInsets.all(MoruSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.format_list_bulleted_rounded,
                color:
                    theme.extension<QuietEditorialTokens>()?.textSecondary ??
                    theme.colorScheme.primary,
                size: 18,
              ),
              const SizedBox(width: MoruSpacing.sm),
              Text(
                'Daftar Isi & Judul Section',
                style: theme.textTheme.titleMedium?.copyWith(
                  color:
                      theme.extension<QuietEditorialTokens>()?.textPrimary ??
                      theme.colorScheme.primary,
                ),
              ),
            ],
          ),
          const SizedBox(height: MoruSpacing.md),
          DropdownButtonFormField<String>(
            initialValue: selectedSection?.id,
            isExpanded: true,
            decoration: const InputDecoration(labelText: 'Pilih bagian CV'),
            items: [
              for (final section in _controller.sections)
                DropdownMenuItem(
                  value: section.id,
                  child: Text(section.titleFor(_editLanguage)),
                ),
            ],
            onChanged: (value) {
              if (value == null) return;
              setState(() {
                _selectedSectionId = value;
                _loadSelectedSection();
              });
            },
          ),
          const SizedBox(height: MoruSpacing.md),
          TextField(
            controller: _sectionTitleController,
            decoration: const InputDecoration(
              labelText: 'Judul section / daftar isi (ID)',
              prefixIcon: Icon(Icons.title_rounded),
            ),
          ),
          const SizedBox(height: MoruSpacing.md),
          TextField(
            controller: _sectionTitleEnController,
            decoration: const InputDecoration(
              labelText: 'Judul section / table of contents (EN)',
              prefixIcon: Icon(Icons.translate_rounded),
            ),
          ),
          const SizedBox(height: MoruSpacing.md),
          Align(
            alignment: Alignment.centerRight,
            child: FilledButton.tonalIcon(
              onPressed: _controller.isBusy ? null : _saveSelectedSection,
              icon: const Icon(Icons.save_as_outlined, size: 18),
              label: Text(
                _controller.isFirebaseConfigured
                    ? 'Simpan Judul Section'
                    : 'Simpan Judul Draft',
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildContactEditor(BuildContext context) {
    final theme = Theme.of(context);

    return _editorialSurface(
      context,
      padding: const EdgeInsets.all(MoruSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.contact_mail_outlined,
                color:
                    theme.extension<QuietEditorialTokens>()?.textSecondary ??
                    theme.colorScheme.primary,
                size: 18,
              ),
              const SizedBox(width: MoruSpacing.sm),
              Text(
                'Kontak & Action Links',
                style: theme.textTheme.titleMedium?.copyWith(
                  color:
                      theme.extension<QuietEditorialTokens>()?.textPrimary ??
                      theme.colorScheme.primary,
                ),
              ),
            ],
          ),
          const SizedBox(height: MoruSpacing.md),
          TextField(
            controller: _contactLocationController,
            decoration: const InputDecoration(
              labelText: 'Lokasi',
              prefixIcon: Icon(Icons.location_on_outlined),
            ),
          ),
          const SizedBox(height: MoruSpacing.md),
          TextField(
            controller: _contactPhoneController,
            decoration: const InputDecoration(
              labelText: 'Telepon',
              prefixIcon: Icon(Icons.phone_outlined),
            ),
          ),
          const SizedBox(height: MoruSpacing.md),
          TextField(
            controller: _contactEmailController,
            decoration: const InputDecoration(
              labelText: 'Email',
              prefixIcon: Icon(Icons.email_outlined),
            ),
          ),
          const SizedBox(height: MoruSpacing.md),
          TextField(
            controller: _contactLinkedInController,
            decoration: const InputDecoration(
              labelText: 'LinkedIn display atau URL',
              prefixIcon: Icon(Icons.work_outline),
            ),
          ),
          const SizedBox(height: MoruSpacing.md),
          TextField(
            controller: _contactCvUriController,
            decoration: const InputDecoration(
              labelText: 'CV PDF URL atau path',
              prefixIcon: Icon(Icons.picture_as_pdf_outlined),
            ),
          ),
          const SizedBox(height: MoruSpacing.md),
          Align(
            alignment: Alignment.centerRight,
            child: FilledButton.tonalIcon(
              onPressed: _controller.isBusy ? null : _saveContactActions,
              icon: const Icon(Icons.save_outlined, size: 18),
              label: Text(
                _controller.isFirebaseConfigured
                    ? 'Simpan Kontak'
                    : 'Simpan Kontak Draft',
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPageSettingsForm(BuildContext context) {
    final theme = Theme.of(context);
    final availableProjectSlugs = _controller.entries
        .where((entry) => entry.kind == PortfolioEntryKind.project)
        .map((entry) => entry.slug)
        .join(', ');

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _buildSectionTitleEditor(context),
        const SizedBox(height: MoruSpacing.xl),
        _editorialSurface(
          context,
          padding: const EdgeInsets.all(MoruSpacing.lg),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(
                    Icons.dashboard_customize_outlined,
                    color: theme.colorScheme.primary,
                    size: 18,
                  ),
                  const SizedBox(width: MoruSpacing.sm),
                  Text(
                    'Hero / Profil Homepage',
                    style: theme.textTheme.titleMedium?.copyWith(
                      color: theme.colorScheme.primary,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: MoruSpacing.lg),
              TextField(
                controller: _profileTitleController,
                decoration: const InputDecoration(
                  labelText: 'Nama / headline utama (ID)',
                  prefixIcon: Icon(Icons.badge_outlined),
                ),
              ),
              const SizedBox(height: MoruSpacing.md),
              TextField(
                controller: _profileTitleEnController,
                decoration: const InputDecoration(
                  labelText: 'Name / main headline (EN)',
                  prefixIcon: Icon(Icons.translate_rounded),
                ),
              ),
              const SizedBox(height: MoruSpacing.md),
              TextField(
                controller: _profileSubtitleController,
                decoration: const InputDecoration(
                  labelText: 'Subheadline homepage (ID)',
                  prefixIcon: Icon(Icons.short_text_rounded),
                ),
              ),
              const SizedBox(height: MoruSpacing.md),
              TextField(
                controller: _profileSubtitleEnController,
                decoration: const InputDecoration(
                  labelText: 'Homepage subheadline (EN)',
                  prefixIcon: Icon(Icons.translate_rounded),
                ),
              ),
              const SizedBox(height: MoruSpacing.md),
              TextField(
                controller: _profileSummaryController,
                maxLines: 5,
                decoration: const InputDecoration(
                  labelText: 'Ringkasan profil homepage (ID)',
                  alignLabelWithHint: true,
                  prefixIcon: Icon(Icons.notes_outlined),
                ),
              ),
              const SizedBox(height: MoruSpacing.md),
              TextField(
                controller: _profileSummaryEnController,
                maxLines: 5,
                decoration: const InputDecoration(
                  labelText: 'Homepage profile summary (EN)',
                  alignLabelWithHint: true,
                  prefixIcon: Icon(Icons.translate_rounded),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: MoruSpacing.xl),
        _editorialSurface(
          context,
          padding: const EdgeInsets.all(MoruSpacing.lg),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(
                    Icons.auto_awesome_outlined,
                    color: theme.colorScheme.primary,
                    size: 18,
                  ),
                  const SizedBox(width: MoruSpacing.sm),
                  Text(
                    'Sorotan Homepage',
                    style: theme.textTheme.titleMedium?.copyWith(
                      color: theme.colorScheme.primary,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: MoruSpacing.lg),
              TextField(
                controller: _currentlyExploringController,
                maxLines: 6,
                decoration: const InputDecoration(
                  labelText: 'Currently Exploring (satu item per baris)',
                  alignLabelWithHint: true,
                  prefixIcon: Icon(Icons.explore_outlined),
                ),
              ),
              const SizedBox(height: MoruSpacing.md),
              TextField(
                controller: _featuredProjectsController,
                maxLines: 5,
                decoration: const InputDecoration(
                  labelText: 'Featured Project Slugs (satu slug per baris)',
                  alignLabelWithHint: true,
                  prefixIcon: Icon(Icons.star_outline_rounded),
                ),
              ),
              const SizedBox(height: MoruSpacing.sm),
              Text(
                availableProjectSlugs.isEmpty
                    ? 'Belum ada project slug.'
                    : 'Slug project tersedia: $availableProjectSlugs',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: MoruSpacing.lg),
              Align(
                alignment: Alignment.centerRight,
                child: FilledButton.tonalIcon(
                  onPressed: _controller.isBusy ? null : _savePageSettings,
                  icon: const Icon(Icons.save_outlined, size: 18),
                  label: Text(
                    _controller.isFirebaseConfigured
                        ? 'Simpan Halaman Porto'
                        : 'Simpan Halaman Draft',
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildMediaEditor(BuildContext context) {
    final theme = Theme.of(context);

    return _editorialSurface(
      context,
      padding: const EdgeInsets.all(MoruSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.perm_media_outlined,
                color: theme.colorScheme.primary,
                size: 18,
              ),
              const SizedBox(width: MoruSpacing.sm),
              Expanded(
                child: Text(
                  'Media, Dokumen & Link Detail',
                  style: theme.textTheme.titleMedium?.copyWith(
                    color: theme.colorScheme.primary,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: MoruSpacing.sm),
          Text(
            'Tambahkan gambar, GIF, video, dokumen, atau link untuk ditampilkan di halaman detail entry ini.',
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: MoruSpacing.lg),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: [
              FilledButton.tonalIcon(
                onPressed: _controller.isBusy || _isUploadingMedia
                    ? null
                    : _addManualMedia,
                icon: const Icon(Icons.add_link_rounded, size: 18),
                label: const Text('Tambah Link / URL'),
              ),
              FilledButton.icon(
                onPressed:
                    !_controller.isFirebaseConfigured ||
                        _controller.isBusy ||
                        _isUploadingMedia
                    ? null
                    : _uploadMediaFile,
                icon: _isUploadingMedia
                    ? const SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.upload_file_rounded, size: 18),
                label: Text(_isUploadingMedia ? 'Uploading...' : 'Upload File'),
              ),
            ],
          ),
          if (!_controller.isFirebaseConfigured) ...[
            const SizedBox(height: MoruSpacing.md),
            Text(
              'Upload file membutuhkan Firebase aktif. Kamu tetap bisa menambahkan URL manual.',
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.error,
              ),
            ),
          ],
          const SizedBox(height: MoruSpacing.lg),
          if (_mediaItems.isEmpty)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(MoruSpacing.lg),
              decoration: NeumorphicTokens.decoration(
                context,
                radius: MoruRadius.control,
                depth: 2,
                inset: true,
              ),
              child: Text(
                'Belum ada media atau link untuk detail ini.',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            )
          else
            for (int i = 0; i < _mediaItems.length; i++) ...[
              _MediaEditorTile(
                item: _mediaItems[i],
                onEdit: () => _editMediaItem(i),
                onDelete: () => _removeMediaItem(i),
              ),
              if (i < _mediaItems.length - 1)
                const SizedBox(height: MoruSpacing.md),
            ],
        ],
      ),
    );
  }

  Widget _buildEditorForm(BuildContext context) {
    final theme = Theme.of(context);
    final editorial = theme.extension<QuietEditorialTokens>();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (_controller.statusMessage != null)
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: MoruSpacing.md,
              vertical: MoruSpacing.sm,
            ),
            margin: const EdgeInsets.only(bottom: MoruSpacing.xl),
            decoration: editorial == null
                ? NeumorphicTokens.decoration(
                    context,
                    radius: MoruRadius.control,
                    depth: 2,
                    inset: true,
                    color: theme.colorScheme.primaryContainer,
                  )
                : BoxDecoration(
                    color: editorial.info.surface,
                    border: Border.all(color: editorial.info.border),
                    borderRadius: BorderRadius.circular(2),
                  ),
            child: Text(
              _controller.statusMessage!,
              style: theme.textTheme.labelMedium?.copyWith(
                color:
                    editorial?.info.text ??
                    theme.colorScheme.onPrimaryContainer,
              ),
            ),
          ),

        if (_mode == _EditPanelMode.page) ...[
          _buildPageSettingsForm(context),
          const SizedBox(height: MoruSpacing.xxxxl),
        ] else if (_mode == _EditPanelMode.contact) ...[
          _buildContactEditor(context),
          const SizedBox(height: MoruSpacing.xxxxl),
        ] else if (_mode == _EditPanelMode.messages) ...[
          const _MessagesList(),
          const SizedBox(height: MoruSpacing.xxxxl),
        ] else ...[
          SegmentedButton<PortfolioLanguage>(
            style: _quietSegmentButtonStyle(context),
            segments: const [
              ButtonSegment(value: PortfolioLanguage.id, label: Text('ID')),
              ButtonSegment(value: PortfolioLanguage.en, label: Text('EN')),
            ],
            selected: {_editLanguage},
            onSelectionChanged: (s) => setState(() => _editLanguage = s.first),
          ),
          const SizedBox(height: MoruSpacing.xxl),

          // Notion-style inputs
          _DocsInput(
            hint: _editLanguage == PortfolioLanguage.en
                ? 'Project Title'
                : 'Judul Proyek',
            controller: _editLanguage == PortfolioLanguage.en
                ? _titleEnController
                : _titleController,
            style: theme.textTheme.headlineMedium,
          ),
          _DocsInput(
            hint: _editLanguage == PortfolioLanguage.en
                ? 'Subtitle (optional)'
                : 'Subjudul (opsional)',
            controller: _editLanguage == PortfolioLanguage.en
                ? _subtitleEnController
                : _subtitleController,
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),

          const SizedBox(height: MoruSpacing.xl),
          if (_editLanguage == PortfolioLanguage.id) ...[
            Row(
              children: [
                Icon(
                  Icons.date_range_outlined,
                  size: 16,
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
                const SizedBox(width: MoruSpacing.sm),
                Expanded(
                  child: _DocsInput(
                    hint: 'Periode (misal: 2023 - 2024)',
                    controller: _periodController,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
                  ),
                ),
              ],
            ),
            Row(
              children: [
                Icon(
                  Icons.location_on_outlined,
                  size: 16,
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
                const SizedBox(width: MoruSpacing.sm),
                Expanded(
                  child: _DocsInput(
                    hint: 'Lokasi',
                    controller: _locationController,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: MoruSpacing.lg),
          ],

          _DocsInput(
            hint: 'Summary (Ringkasan singkat)',
            controller: _editLanguage == PortfolioLanguage.en
                ? _summaryEnController
                : _summaryController,
            style: theme.textTheme.bodyLarge,
            maxLines: null,
          ),

          const SizedBox(height: MoruSpacing.xl),
          const Divider(),
          const SizedBox(height: MoruSpacing.xl),

          if (_editLanguage == PortfolioLanguage.id) ...[
            const SectionHeading(title: 'PREVIEW IMAGE PATH'),
            _DocsInput(
              hint: 'assets/images/nama_file.png',
              controller: _previewAssetPathController,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: Theme.of(context).colorScheme.primary,
              ),
            ),
            const SizedBox(height: MoruSpacing.xl),
          ],

          _buildMediaEditor(context),
          const SizedBox(height: MoruSpacing.xl),

          const SectionHeading(title: 'OVERVIEW / DETAIL PARAGRAPHS'),
          _DocsInput(
            hint:
                'Tulis paragraf detail di sini. Pisahkan paragraf dengan baris kosong (Enter 2x).',
            controller: _editLanguage == PortfolioLanguage.en
                ? _detailsEnController
                : _detailsController,
            style: theme.textTheme.bodyMedium,
            maxLines: null,
          ),

          const SizedBox(height: MoruSpacing.xl),
          const SectionHeading(title: 'BULLETS / NOTES'),
          _DocsInput(
            hint:
                'Tulis poin-poin. Setiap baris baru akan menjadi satu peluru (bullet).',
            controller: _editLanguage == PortfolioLanguage.en
                ? _bulletsEnController
                : _bulletsController,
            style: theme.textTheme.bodyMedium,
            maxLines: null,
          ),

          const SizedBox(height: MoruSpacing.xl),
          const Divider(),
          const SizedBox(height: MoruSpacing.xl),

          const SectionHeading(title: 'TAGS & METADATA'),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Tags (Satu per baris)',
                      style: theme.textTheme.labelMedium,
                    ),
                    _DocsInput(
                      hint: 'Misal: Flutter\nDart',
                      controller: _tagsController,
                      maxLines: null,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: MoruSpacing.lg),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Categories (Satu per baris)',
                      style: theme.textTheme.labelMedium,
                    ),
                    _DocsInput(
                      hint: 'Misal: Mobile\nWeb',
                      controller: _categoriesController,
                      maxLines: null,
                    ),
                  ],
                ),
              ),
            ],
          ),

          const SizedBox(height: MoruSpacing.xl),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Outcomes (Satu per baris)',
                      style: theme.textTheme.labelMedium,
                    ),
                    _DocsInput(
                      hint: 'Hasil proyek...',
                      controller: _outcomesController,
                      maxLines: null,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: MoruSpacing.lg),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Learnings (Satu per baris)',
                      style: theme.textTheme.labelMedium,
                    ),
                    _DocsInput(
                      hint: 'Hal yang dipelajari...',
                      controller: _learningsController,
                      maxLines: null,
                    ),
                  ],
                ),
              ),
            ],
          ),

          const SizedBox(height: MoruSpacing.xxxxl),
        ],
      ],
    );
  }
}

class _DocsInput extends StatelessWidget {
  const _DocsInput({
    required this.hint,
    required this.controller,
    this.style,
    this.maxLines = 1,
  });

  final String hint;
  final TextEditingController controller;
  final TextStyle? style;
  final int? maxLines;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final editorial = theme.extension<QuietEditorialTokens>();
    final borderRadius = BorderRadius.circular(2);
    final field = TextField(
      controller: controller,
      style: style,
      maxLines: maxLines,
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: style?.copyWith(
          color:
              editorial?.textMuted ??
              style?.color?.withValues(alpha: 0.3) ??
              theme.colorScheme.onSurface.withValues(alpha: 0.3),
        ),
        border: editorial == null
            ? InputBorder.none
            : OutlineInputBorder(
                borderRadius: borderRadius,
                borderSide: BorderSide(color: editorial.borderSubtle),
              ),
        enabledBorder: editorial == null
            ? InputBorder.none
            : OutlineInputBorder(
                borderRadius: borderRadius,
                borderSide: BorderSide(color: editorial.borderSubtle),
              ),
        focusedBorder: editorial == null
            ? InputBorder.none
            : OutlineInputBorder(
                borderRadius: borderRadius,
                borderSide: BorderSide(color: editorial.focus, width: 2),
              ),
        isDense: true,
        contentPadding: const EdgeInsets.symmetric(
          vertical: MoruSpacing.sm,
          horizontal: MoruSpacing.md,
        ),
        filled: true,
        fillColor: editorial?.surface ?? Colors.transparent,
      ),
    );
    if (editorial != null) return field;
    return DecoratedBox(
      decoration: NeumorphicTokens.decoration(
        context,
        radius: MoruRadius.control,
        depth: 2,
        inset: true,
      ),
      child: field,
    );
  }
}

class _MediaEditorTile extends StatelessWidget {
  const _MediaEditorTile({
    required this.item,
    required this.onEdit,
    required this.onDelete,
  });

  final PortfolioMediaItem item;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final radius = theme.extension<QuietEditorialTokens>() == null
        ? MoruRadius.control
        : 2.0;
    return Container(
      padding: const EdgeInsets.all(MoruSpacing.md),
      decoration: NeumorphicTokens.decoration(
        context,
        radius: radius,
        depth: 3,
      ),
      child: Row(
        children: [
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              color: theme.colorScheme.primary.withValues(alpha: 0.10),
              borderRadius: BorderRadius.circular(radius),
            ),
            child: Icon(
              _mediaKindIcon(item.kind),
              color: theme.colorScheme.primary,
              size: 20,
            ),
          ),
          const SizedBox(width: MoruSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.titleMedium,
                ),
                const SizedBox(height: MoruSpacing.xs),
                Text(
                  item.url,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          IconButton(
            tooltip: 'Edit media',
            onPressed: onEdit,
            icon: const Icon(Icons.edit_outlined, size: 18),
          ),
          IconButton(
            tooltip: 'Hapus media',
            onPressed: onDelete,
            icon: const Icon(Icons.delete_outline, size: 18),
            color: theme.colorScheme.error,
          ),
        ],
      ),
    );
  }
}

class _MediaItemDialog extends StatefulWidget {
  const _MediaItemDialog({this.initialItem});

  final PortfolioMediaItem? initialItem;

  @override
  State<_MediaItemDialog> createState() => _MediaItemDialogState();
}

class _MediaItemDialogState extends State<_MediaItemDialog> {
  late PortfolioMediaKind _kind;
  late final TextEditingController _titleController;
  late final TextEditingController _urlController;
  late final TextEditingController _descriptionController;

  @override
  void initState() {
    super.initState();
    final item = widget.initialItem;
    _kind = item?.kind ?? PortfolioMediaKind.link;
    _titleController = TextEditingController(text: item?.title ?? '');
    _urlController = TextEditingController(text: item?.url ?? '');
    _descriptionController = TextEditingController(
      text: item?.description ?? '',
    );
  }

  @override
  void dispose() {
    _titleController.dispose();
    _urlController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  void _submit() {
    final title = _titleController.text.trim();
    final url = _urlController.text.trim();
    if (title.isEmpty || url.isEmpty) return;

    final normalizedUrl =
        url.startsWith('http://') || url.startsWith('https://')
        ? url
        : 'https://$url';

    Navigator.of(context).pop(
      PortfolioMediaItem(
        kind: _kind,
        title: title,
        url: normalizedUrl,
        description: _nullableDialogText(_descriptionController),
        fileName: widget.initialItem?.fileName,
        contentType: widget.initialItem?.contentType,
      ),
    );
  }

  String? _nullableDialogText(TextEditingController controller) {
    final value = controller.text.trim();
    return value.isEmpty ? null : value;
  }

  @override
  Widget build(BuildContext context) {
    final quietEditorial =
        Theme.of(context).extension<QuietEditorialTokens>() != null;
    return AlertDialog(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(
          quietEditorial ? 2 : MoruRadius.floating,
        ),
      ),
      title: Text(
        widget.initialItem == null
            ? 'Tambah Media / Link'
            : 'Edit Media / Link',
      ),
      content: SizedBox(
        width: 460,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              DropdownButtonFormField<PortfolioMediaKind>(
                initialValue: _kind,
                decoration: const InputDecoration(
                  labelText: 'Jenis',
                  prefixIcon: Icon(Icons.category_outlined),
                ),
                items: [
                  for (final kind in PortfolioMediaKind.values)
                    DropdownMenuItem(
                      value: kind,
                      child: Text(kind.labelFor(PortfolioLanguage.id)),
                    ),
                ],
                onChanged: (value) {
                  if (value == null) return;
                  setState(() => _kind = value);
                },
              ),
              const SizedBox(height: MoruSpacing.md),
              TextField(
                controller: _titleController,
                decoration: const InputDecoration(
                  labelText: 'Judul',
                  prefixIcon: Icon(Icons.title_rounded),
                ),
              ),
              const SizedBox(height: MoruSpacing.md),
              TextField(
                controller: _urlController,
                decoration: const InputDecoration(
                  labelText: 'URL',
                  prefixIcon: Icon(Icons.link_rounded),
                ),
              ),
              const SizedBox(height: MoruSpacing.md),
              TextField(
                controller: _descriptionController,
                maxLines: 3,
                decoration: const InputDecoration(
                  labelText: 'Deskripsi singkat (opsional)',
                  alignLabelWithHint: true,
                  prefixIcon: Icon(Icons.notes_outlined),
                ),
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Batal'),
        ),
        FilledButton.icon(
          onPressed: _submit,
          icon: const Icon(Icons.save_outlined, size: 18),
          label: const Text('Simpan'),
        ),
      ],
    );
  }
}

IconData _mediaKindIcon(PortfolioMediaKind kind) {
  return switch (kind) {
    PortfolioMediaKind.image => Icons.image_outlined,
    PortfolioMediaKind.video => Icons.play_circle_outline_rounded,
    PortfolioMediaKind.document => Icons.description_outlined,
    PortfolioMediaKind.link => Icons.link_rounded,
  };
}

class _LoginForm extends StatelessWidget {
  const _LoginForm({
    required this.emailController,
    required this.passwordController,
    required this.isBusy,
    required this.firebaseConfigured,
    required this.language,
    required this.onSignIn,
  });

  final TextEditingController emailController;
  final TextEditingController passwordController;
  final bool isBusy;
  final bool firebaseConfigured;
  final PortfolioLanguage language;
  final VoidCallback onSignIn;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final tokens = theme.extension<QuietEditorialTokens>();
    final quietEditorial = tokens != null;
    final fieldRadius = BorderRadius.circular(
      quietEditorial ? 2 : MoruRadius.control,
    );
    InputDecoration fieldDecoration(String label, IconData icon) =>
        InputDecoration(
          labelText: label,
          prefixIcon: quietEditorial ? null : Icon(icon),
          border: quietEditorial
              ? InputBorder.none
              : OutlineInputBorder(borderRadius: fieldRadius),
          enabledBorder: quietEditorial
              ? InputBorder.none
              : OutlineInputBorder(borderRadius: fieldRadius),
          focusedBorder: quietEditorial
              ? InputBorder.none
              : OutlineInputBorder(borderRadius: fieldRadius),
          filled: !quietEditorial,
          contentPadding: quietEditorial
              ? const EdgeInsets.symmetric(vertical: 12)
              : null,
          labelStyle: quietEditorial
              ? theme.textTheme.bodyMedium?.copyWith(
                  color: tokens.textSecondary,
                )
              : null,
          floatingLabelStyle: quietEditorial
              ? theme.textTheme.bodyMedium?.copyWith(color: tokens.textPrimary)
              : null,
        );
    final login = Column(
      crossAxisAlignment: quietEditorial
          ? CrossAxisAlignment.start
          : CrossAxisAlignment.stretch,
      children: [
        if (quietEditorial)
          Text(
            language == PortfolioLanguage.en ? 'Admin sign in' : 'Masuk admin',
            style: QuietEditorialTheme.withWeight(
              theme.textTheme.bodyMedium?.copyWith(color: tokens.textPrimary),
              FontWeight.w500,
            ),
          )
        else
          SectionHeading(
            title: language == PortfolioLanguage.en
                ? 'ADMIN SIGN IN'
                : 'MASUK ADMIN',
          ),
        SizedBox(height: quietEditorial ? 6 : 0),
        Text(
          firebaseConfigured
              ? (language == PortfolioLanguage.en
                    ? 'Sign in with Firebase Authentication using email and password.'
                    : 'Masuk memakai Firebase Authentication dengan email dan password.')
              : (language == PortfolioLanguage.en
                    ? 'Firebase is not configured. Sign-in opens a local draft for this session.'
                    : 'Firebase belum dikonfigurasi. Login membuka draft lokal untuk sesi ini.'),
          style: theme.textTheme.bodyMedium?.copyWith(
            color: tokens?.textSecondary,
          ),
        ),
        SizedBox(height: quietEditorial ? 20 : MoruSpacing.xl),
        TextField(
          controller: emailController,
          keyboardType: TextInputType.emailAddress,
          textInputAction: TextInputAction.next,
          autofillHints: const [AutofillHints.email],
          style: theme.textTheme.bodyMedium,
          decoration: fieldDecoration('Email', Icons.email_outlined),
        ),
        SizedBox(height: quietEditorial ? 12 : MoruSpacing.lg),
        TextField(
          controller: passwordController,
          textInputAction: TextInputAction.done,
          autofillHints: const [AutofillHints.password],
          style: theme.textTheme.bodyMedium,
          decoration: fieldDecoration('Password', Icons.lock_outline),
          obscureText: true,
          onSubmitted: (_) => isBusy ? null : onSignIn(),
        ),
        SizedBox(height: quietEditorial ? 16 : MoruSpacing.xl),
        if (quietEditorial)
          TextButton.icon(
            onPressed: isBusy ? null : onSignIn,
            icon: isBusy
                ? SizedBox(
                    width: 14,
                    height: 14,
                    child: CircularProgressIndicator(
                      strokeWidth: 1.6,
                      color: tokens.textSecondary,
                    ),
                  )
                : const Icon(QuietEditorialIcons.login, size: 15),
            label: Text(
              isBusy
                  ? (language == PortfolioLanguage.en
                        ? 'Signing in…'
                        : 'Memproses…')
                  : (language == PortfolioLanguage.en
                        ? 'Sign in with Email'
                        : 'Masuk dengan Email'),
            ),
          )
        else
          FilledButton.icon(
            style: FilledButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: MoruSpacing.lg),
              shape: RoundedRectangleBorder(borderRadius: fieldRadius),
            ),
            onPressed: isBusy ? null : onSignIn,
            icon: const Icon(Icons.login),
            label: Text(
              'Masuk dengan Email',
              style: theme.textTheme.labelLarge,
            ),
          ),
      ],
    );
    if (tokens == null) {
      return GlassContainer(
        padding: const EdgeInsets.all(MoruSpacing.xxl),
        child: login,
      );
    }
    return login;
  }
}

class _MessagesList extends StatelessWidget {
  const _MessagesList();

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SectionHeading(title: 'PESAN MASUK'),
        const SizedBox(height: MoruSpacing.lg),
        StreamBuilder<QuerySnapshot>(
          stream: FirebaseFirestore.instance
              .collection('messages')
              .orderBy('createdAt', descending: true)
              .snapshots(),
          builder: (context, snapshot) {
            if (snapshot.hasError) {
              return Center(child: Text('Error: ${snapshot.error}'));
            }

            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            }

            final docs = snapshot.data?.docs ?? [];
            if (docs.isEmpty) {
              return const Center(
                child: Padding(
                  padding: EdgeInsets.all(MoruSpacing.xxl),
                  child: Text('Belum ada pesan masuk.'),
                ),
              );
            }

            return ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: docs.length,
              separatorBuilder: (_, _) =>
                  const SizedBox(height: MoruSpacing.sm),
              itemBuilder: (context, index) {
                final doc = docs[index];
                final data = doc.data() as Map<String, dynamic>;
                final createdAt = data['createdAt'] as Timestamp?;
                final dateStr = createdAt != null
                    ? '${createdAt.toDate().toLocal()}'.split('.')[0]
                    : '';

                return GlassContainer(
                  padding: const EdgeInsets.all(MoruSpacing.lg),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Text(
                              data['name'] ?? 'Unknown',
                              style: Theme.of(context).textTheme.titleMedium,
                            ),
                          ),
                          Text(
                            dateStr,
                            style: Theme.of(context).textTheme.bodySmall
                                ?.copyWith(
                                  color: Theme.of(
                                    context,
                                  ).colorScheme.onSurfaceVariant,
                                ),
                          ),
                        ],
                      ),
                      if (data['email'] != null &&
                          data['email'].toString().isNotEmpty) ...[
                        const SizedBox(height: MoruSpacing.xs),
                        Row(
                          children: [
                            Icon(
                              Icons.email_outlined,
                              size: 14,
                              color: Theme.of(context).colorScheme.primary,
                            ),
                            const SizedBox(width: MoruSpacing.xs),
                            Text(
                              data['email'],
                              style: Theme.of(context).textTheme.bodyMedium
                                  ?.copyWith(
                                    color: Theme.of(
                                      context,
                                    ).colorScheme.primary,
                                  ),
                            ),
                          ],
                        ),
                      ],
                      const SizedBox(height: MoruSpacing.md),
                      Text(
                        data['message'] ?? '',
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                    ],
                  ),
                );
              },
            );
          },
        ),
      ],
    );
  }
}
