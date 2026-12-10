import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:posthog_flutter/posthog_flutter.dart';

import '../data/portfolio_content.dart' as content;
import '../models/portfolio_models.dart';
import '../posthog/posthog.dart';
import '../services/firebase_portfolio_backend.dart';

class PortfolioController extends ChangeNotifier {
  PortfolioController({PortfolioBackend? backend})
    : _backend = backend ?? const DisabledPortfolioBackend(),
      _contactActions = List<ContactAction>.of(content.contactActions),
      _sections = List<PortfolioSection>.of(content.portfolioSections),
      _pageSettings = PortfolioPageSettings(
        currentlyExploring: content.currentlyExploring,
        featuredProjectSlugs: content.featuredProjectSlugs,
      ),
      _entries = List<PortfolioEntry>.of(content.portfolioEntries);

  final PortfolioBackend _backend;
  List<PortfolioEntry> _entries;
  List<ContactAction> _contactActions;
  List<PortfolioSection> _sections;
  PortfolioPageSettings _pageSettings;

  PortfolioLanguage language = PortfolioLanguage.id;
  ThemeMode themeMode = ThemeMode.system;
  String selectedFilterId = 'all';
  String query = '';
  PortfolioAuthUser? user;
  String? statusMessage;
  bool isBusy = false;

  bool get isFirebaseConfigured => _backend.isConfigured;

  bool get isSignedIn => user != null;

  bool get isLocalDraftMode => user?.isLocalDraft ?? false;

  List<PortfolioEntry> get entries => List.unmodifiable(_entries);

  List<ContactAction> get contactActions => List.unmodifiable(_contactActions);

  List<PortfolioSection> get sections => List.unmodifiable(_sections);

  PortfolioPageSettings get pageSettings => _pageSettings;

  Map<String, PortfolioSection> get sectionById => {
    for (final section in _sections) section.id: section,
  };

  Map<String, PortfolioEntry> get entryBySlug => {
    for (final entry in _entries) entry.slug: entry,
  };

  List<PortfolioEntry> get visibleProjects {
    final selectedFilter = content.projectFilters.firstWhere(
      (filter) => filter.id == selectedFilterId,
      orElse: () => content.projectFilters.first,
    );
    final allowedSlugs = selectedFilter.projectSlugs.toSet();
    final normalizedFilterLabel = selectedFilter.label.trim().toLowerCase();
    final normalizedQuery = query.trim().toLowerCase();

    return _entries.where((entry) {
      if (entry.kind != PortfolioEntryKind.project) {
        return false;
      }
      if (selectedFilter.id != 'all') {
        final matchesSlug = allowedSlugs.contains(entry.slug);
        final matchesCategory = entry.categories.any(
          (category) => category.trim().toLowerCase() == normalizedFilterLabel,
        );
        if (!matchesSlug && !matchesCategory) {
          return false;
        }
      }
      if (normalizedQuery.isEmpty) {
        return true;
      }

      final searchable = [
        entry.title,
        entry.titleEn,
        entry.subtitle,
        entry.subtitleEn,
        entry.summary,
        entry.summaryEn,
        ...entry.tags,
        ...entry.categories,
      ].whereType<String>().join(' ').toLowerCase();

      return searchable.contains(normalizedQuery);
    }).toList();
  }

  List<PortfolioEntry> get visibleFeaturedProjects {
    final visibleSlugs = visibleProjects.map((entry) => entry.slug).toSet();
    return _pageSettings.featuredProjectSlugs
        .map((slug) => entryBySlug[slug])
        .whereType<PortfolioEntry>()
        .where((entry) => visibleSlugs.contains(entry.slug))
        .toList();
  }

  Future<void> initialize() async {
    user = await _backend.currentUser();
    if (user != null) {
      await _identifyUser(user!);
    }
    await loadRemoteEntries();
  }

  Future<void> loadRemoteEntries() async {
    if (!_backend.isConfigured) {
      return;
    }

    await _runBusy(() async {
      final remoteEntries = await _backend.loadEntries();
      if (remoteEntries != null && remoteEntries.isNotEmpty) {
        _entries = _mergeEntries(remoteEntries);
        statusMessage = 'Konten dimuat dari Firestore.';
      }

      final remoteContacts = await _backend.loadContactActions();
      if (remoteContacts != null && remoteContacts.isNotEmpty) {
        _contactActions = _mergeContactActions(remoteContacts);
        statusMessage = 'Konten dimuat dari Firestore.';
      }

      final remoteSections = await _backend.loadSections();
      if (remoteSections != null && remoteSections.isNotEmpty) {
        _sections = _mergeSections(remoteSections);
        statusMessage = 'Konten dimuat dari Firestore.';
      }

      final remotePageSettings = await _backend.loadPageSettings();
      if (remotePageSettings != null) {
        _pageSettings = remotePageSettings;
        statusMessage = 'Konten dimuat dari Firestore.';
      }

      PortfolioLog.info('portfolio remote content loaded', {
        'source': 'firestore',
      });
    });
  }

  void setLanguage(PortfolioLanguage value) {
    language = value;
    notifyListeners();
  }

  void setThemeMode(ThemeMode value) {
    themeMode = value;
    notifyListeners();
  }

  void setQuery(String value) {
    query = value;
    notifyListeners();
  }

  void setFilter(String value) {
    selectedFilterId = value;
    notifyListeners();
  }

  Future<void> signIn({required String email, required String password}) async {
    await _runBusy(() async {
      user = await _backend.signInWithEmail(email: email, password: password);
      await _identifyUser(user!);
      await Posthog().capture(
        eventName: 'editor_signed_in',
        properties: {
          'backend': _backend.isConfigured ? 'firebase' : 'local_draft',
        },
      );
      PortfolioLog.info('portfolio editor signed in', {
        'backend': _backend.isConfigured ? 'firebase' : 'local_draft',
      });
      statusMessage = isLocalDraftMode
          ? 'Firebase belum dikonfigurasi. Edit berjalan sebagai local draft.'
          : 'Masuk sebagai ${user!.email}.';
      if (_backend.isConfigured) {
        final remoteEntries = await _backend.loadEntries();
        if (remoteEntries != null && remoteEntries.isNotEmpty) {
          _entries = _mergeEntries(remoteEntries);
        }
        final remoteContacts = await _backend.loadContactActions();
        if (remoteContacts != null && remoteContacts.isNotEmpty) {
          _contactActions = _mergeContactActions(remoteContacts);
        }
        final remoteSections = await _backend.loadSections();
        if (remoteSections != null && remoteSections.isNotEmpty) {
          _sections = _mergeSections(remoteSections);
        }
        final remotePageSettings = await _backend.loadPageSettings();
        if (remotePageSettings != null) {
          _pageSettings = remotePageSettings;
        }
      }
    });
  }

  Future<void> signOut() async {
    await _runBusy(() async {
      await _backend.signOut();
      await Posthog().capture(eventName: 'editor_signed_out');
      await Posthog().reset();
      user = null;
      statusMessage = 'Keluar dari edit panel.';
    });
  }

  Future<bool> saveEntry(PortfolioEntry updatedEntry) async {
    final index = _entries.indexWhere(
      (entry) => entry.slug == updatedEntry.slug,
    );
    final isNewEntry = index == -1;
    if (isNewEntry) {
      _entries = [..._entries, updatedEntry];
    } else {
      _entries = [
        ..._entries.take(index),
        updatedEntry,
        ..._entries.skip(index + 1),
      ];
    }
    notifyListeners();

    return _runBusy(() async {
      if (_backend.isConfigured) {
        await _backend.saveEntries(_entries);
        statusMessage = 'Perubahan disimpan ke Firestore.';
      } else {
        statusMessage = 'Perubahan tersimpan sebagai local draft sesi ini.';
      }
      try {
        await Posthog().capture(
          eventName: 'portfolio_entry_saved',
          properties: {
            'entry_kind': updatedEntry.kind.name,
            'operation': isNewEntry ? 'created' : 'updated',
            'storage': _backend.isConfigured ? 'firestore' : 'local_draft',
          },
        );
      } catch (_) {
        debugPrint('PostHog entry-save event failed.');
      }
    });
  }

  Future<void> deleteEntry(String slug) async {
    final index = _entries.indexWhere((entry) => entry.slug == slug);
    if (index == -1) return;

    _entries = [..._entries.take(index), ..._entries.skip(index + 1)];
    notifyListeners();

    await _runBusy(() async {
      if (_backend.isConfigured) {
        await _backend.saveEntries(_entries);
        statusMessage = 'Konten dihapus dari Firestore.';
      } else {
        statusMessage = 'Konten dihapus dari local draft sesi ini.';
      }
      await Posthog().capture(
        eventName: 'portfolio_entry_deleted',
        properties: {
          'storage': _backend.isConfigured ? 'firestore' : 'local_draft',
        },
      );
    });
  }

  Future<void> saveContactActions(List<ContactAction> updatedActions) async {
    _contactActions = updatedActions;
    notifyListeners();

    await _runBusy(() async {
      if (_backend.isConfigured) {
        await _backend.saveContactActions(_contactActions);
        statusMessage = 'Kontak disimpan ke Firestore.';
      } else {
        statusMessage = 'Kontak tersimpan sebagai local draft sesi ini.';
      }
    });
  }

  Future<void> saveSection(PortfolioSection updatedSection) async {
    final index = _sections.indexWhere(
      (section) => section.id == updatedSection.id,
    );
    if (index == -1) {
      _sections = [..._sections, updatedSection];
    } else {
      _sections = [
        ..._sections.take(index),
        updatedSection,
        ..._sections.skip(index + 1),
      ];
    }
    notifyListeners();

    await _runBusy(() async {
      if (_backend.isConfigured) {
        await _backend.saveSections(_sections);
        statusMessage = 'Judul section disimpan ke Firestore.';
      } else {
        statusMessage = 'Judul section tersimpan sebagai local draft sesi ini.';
      }
    });
  }

  Future<void> savePageSettings(PortfolioPageSettings settings) async {
    _pageSettings = settings;
    notifyListeners();

    await _runBusy(() async {
      if (_backend.isConfigured) {
        await _backend.savePageSettings(_pageSettings);
        statusMessage = 'Pengaturan halaman porto disimpan ke Firestore.';
      } else {
        statusMessage =
            'Pengaturan halaman porto tersimpan sebagai local draft sesi ini.';
      }
    });
  }

  Future<String?> uploadEntryMedia({
    required String entrySlug,
    required String fileName,
    required Uint8List bytes,
    String? contentType,
  }) async {
    isBusy = true;
    statusMessage = null;
    notifyListeners();

    try {
      final url = await _backend.uploadEntryMedia(
        entrySlug: entrySlug,
        fileName: fileName,
        bytes: bytes,
        contentType: contentType,
      );
      try {
        await Posthog().capture(
          eventName: 'portfolio_media_uploaded',
          properties: {
            'content_type': contentType ?? 'unknown',
            'storage': _backend.isConfigured ? 'firebase' : 'local_draft',
          },
        );
      } catch (_) {
        debugPrint('PostHog media-upload event failed.');
      }
      statusMessage = 'Media berhasil diupload.';
      return url;
    } on PortfolioBackendException catch (error) {
      PortfolioLog.warn('portfolio media upload failed', {
        'backend': _backend.isConfigured ? 'firebase' : 'local_draft',
        'failure_type': 'portfolio_backend',
      });
      statusMessage = error.message;
      return null;
    } catch (error) {
      PortfolioLog.warn('portfolio media upload failed', {
        'backend': _backend.isConfigured ? 'firebase' : 'local_draft',
        'failure_type': 'unexpected',
      });
      statusMessage = 'Terjadi kesalahan saat upload media: $error';
      return null;
    } finally {
      isBusy = false;
      notifyListeners();
    }
  }

  /// Links the anonymous session to the authenticated portfolio editor.
  ///
  /// Firebase supplies a stable UID; local drafts have no verified identity.
  Future<void> _identifyUser(PortfolioAuthUser authenticatedUser) {
    if (authenticatedUser.isLocalDraft) {
      return Future<void>.value();
    }

    return Posthog().identify(userId: authenticatedUser.distinctId);
  }

  List<PortfolioEntry> _mergeEntries(List<PortfolioEntry> remoteEntries) {
    final remoteBySlug = {for (final entry in remoteEntries) entry.slug: entry};
    final localSlugs = _entries.map((entry) => entry.slug).toSet();
    final mergedLocal = _entries.map((local) {
      final remote = remoteBySlug[local.slug];
      if (remote == null) return local;
      final isStaleLegacySeed =
          (local.slug == 'profile' &&
              (remote.summary.contains('rekayasa data') ||
                  remote.summary.contains('sains data') ||
                  (remote.summaryEn ?? '').contains('data science') ||
                  (remote.subtitleEn ?? '') ==
                      'Fresh Graduate in Information Systems')) ||
          (local.slug == 'skills' && remote.summary.contains('PHP')) ||
          (local.slug == 'interests' &&
              remote.summary.contains('Data Scientist')) ||
          (local.slug == 'tools' &&
              remote.summary.startsWith('VS Code, Figma, Microsoft Office')) ||
          (local.slug == 'languages' &&
              (remote.summary.contains('Basic') ||
                  (remote.summaryEn ?? '').contains('Basic')));
      var merged = isStaleLegacySeed ? local : remote;
      if ((merged.previewAssetPath == null ||
              merged.previewAssetPath!.isEmpty) &&
          local.previewAssetPath != null &&
          local.previewAssetPath!.isNotEmpty) {
        merged = merged.copyWith(previewAssetPath: local.previewAssetPath);
      }
      if (merged.mediaItems.isEmpty && local.mediaItems.isNotEmpty) {
        merged = merged.copyWith(mediaItems: local.mediaItems);
      } else if (local.slug == 'smart-employee-jsc-redesign' &&
          !merged.mediaItems.any(
            (item) => item.url.contains('smartemployee-app-59c4f.web.app'),
          )) {
        merged = merged.copyWith(
          mediaItems: [local.mediaItems.first, ...merged.mediaItems],
        );
      } else if (local.mediaItems.isNotEmpty &&
          _needsProjectMediaSync(local.slug, merged.mediaItems)) {
        merged = merged.copyWith(mediaItems: local.mediaItems);
      }
      if (remote.mediaItems.isNotEmpty && merged.mediaItems.isEmpty) {
        merged = merged.copyWith(mediaItems: remote.mediaItems);
      }
      // Gallery items are curated in code only:
      // * where local content defines a gallery, local items always win
      //   (a stale Firestore doc must not wipe or alter them);
      // * where local content has no gallery, remote items are dropped
      //   instead of letting the doc change the PROJECT PREVIEW layout.
      // The model allowlist additionally validates any previewItems that
      // come over the wire.
      merged = merged.copyWith(previewItems: local.previewItems);
      return merged;
    }).toList();
    final remoteOnly = remoteEntries
        .where((entry) => !localSlugs.contains(entry.slug))
        // Gallery items are curated in code only; a remote-only entry must
        // never gain a gallery (or change PROJECT PREVIEW layout) from
        // Firestore data. The model allowlist additionally validates any
        // previewItems that do arrive over the wire.
        .map(
          (entry) => entry.previewItems.isEmpty
              ? entry
              : entry.copyWith(previewItems: const []),
        )
        .toList();
    return List<PortfolioEntry>.unmodifiable([...mergedLocal, ...remoteOnly]);
  }

  bool _needsProjectMediaSync(
    String slug,
    List<PortfolioMediaItem> remoteItems,
  ) {
    final urls = remoteItems.map((item) => item.url).toSet();
    return switch (slug) {
      'wryck-porto' => urls.contains('https://wryck-porto.web.app/'),
      'varian-canvas' => !urls.contains('https://varian.web.app/'),
      'var-lifeos' => !urls.contains('https://var-lifeos.web.app/'),
      'focusbro' =>
        !urls.contains('https://focusbro-workspace.web.app/') ||
            !urls.contains(
              'https://varianwarrick.web.app/videos/focusbro-demo.mp4',
            ),
      'warrieck-timer' =>
        !urls.contains('https://warrieck-timer.web.app/') ||
            !urls.contains('https://github.com/VarianRasa/warrieck'),
      _ => false,
    };
  }

  List<ContactAction> _mergeContactActions(List<ContactAction> remoteActions) {
    final remoteByLabel = {
      for (final action in remoteActions) action.label: action,
    };
    return _contactActions
        .map((action) => remoteByLabel[action.label] ?? action)
        .toList(growable: false);
  }

  List<PortfolioSection> _mergeSections(List<PortfolioSection> remoteSections) {
    final remoteById = {
      for (final section in remoteSections) section.id: section,
    };
    return _sections
        .map((section) => remoteById[section.id] ?? section)
        .toList(growable: false);
  }

  Future<bool> _runBusy(Future<void> Function() action) async {
    isBusy = true;
    statusMessage = null;
    notifyListeners();

    var succeeded = false;
    try {
      await action();
      succeeded = true;
    } on PortfolioBackendException catch (error) {
      statusMessage = error.message;
    } catch (error) {
      statusMessage = 'Terjadi kesalahan: $error';
    } finally {
      isBusy = false;
      notifyListeners();
    }
    return succeeded;
  }
}
