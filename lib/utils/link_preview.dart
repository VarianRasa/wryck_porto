import '../models/portfolio_models.dart';

enum LinkPreviewType { figma, pdf, document, image, video, website, external }

class LinkPreviewInfo {
  const LinkPreviewInfo._({
    required this.sourceUri,
    required this.type,
    required this.embedUri,
    required this.canOpenExternally,
  });

  factory LinkPreviewInfo.fromUri(
    Uri sourceUri, {
    String? contentType,
    String? fileName,
    PortfolioMediaKind? mediaKind,
    bool allowBlockedHost = false,
  }) {
    final scheme = sourceUri.scheme.toLowerCase();
    final isPublicWebUrl =
        (scheme == 'https' || scheme == 'http') &&
        sourceUri.host.isNotEmpty &&
        sourceUri.userInfo.isEmpty &&
        !_isLocalHost(sourceUri.host);
    final isEmbeddableWebUrl = isPublicWebUrl && scheme == 'https';
    final canOpenExternally =
        isPublicWebUrl || scheme == 'mailto' || scheme == 'tel';
    if (!isEmbeddableWebUrl) {
      return LinkPreviewInfo._(
        sourceUri: sourceUri,
        type: LinkPreviewType.external,
        embedUri: null,
        canOpenExternally: canOpenExternally,
      );
    }
    final host = sourceUri.host.toLowerCase();

    final figmaUri = _figmaEmbedUri(sourceUri, host);
    if (figmaUri != null) {
      return LinkPreviewInfo._(
        sourceUri: sourceUri,
        type: LinkPreviewType.figma,
        embedUri: figmaUri,
        canOpenExternally: true,
      );
    }

    final googleUri = _googleDocumentPreviewUri(sourceUri, host);
    if (googleUri != null) {
      return LinkPreviewInfo._(
        sourceUri: sourceUri,
        type: LinkPreviewType.document,
        embedUri: googleUri,
        canOpenExternally: true,
      );
    }

    final mime = (contentType ?? '').split(';').first.trim().toLowerCase();
    final pathSegments = sourceUri.pathSegments;
    final path = pathSegments.isEmpty ? '' : pathSegments.last;
    final extension = _extension(fileName ?? path);
    if (extension == 'pdf' || mime == 'application/pdf') {
      return _preview(sourceUri, LinkPreviewType.pdf);
    }
    if (_officeExtensions.contains(extension) ||
        _officeMimeTypes.contains(mime)) {
      if (_hasSensitiveQuery(sourceUri)) {
        return LinkPreviewInfo._(
          sourceUri: sourceUri,
          type: LinkPreviewType.document,
          embedUri: null,
          canOpenExternally: true,
        );
      }
      final viewerUri = Uri.https(
        'view.officeapps.live.com',
        '/op/embed.aspx',
        {'src': sourceUri.toString()},
      );
      return LinkPreviewInfo._(
        sourceUri: sourceUri,
        type: LinkPreviewType.document,
        embedUri: viewerUri,
        canOpenExternally: true,
      );
    }
    if (mediaKind == PortfolioMediaKind.image ||
        mime.startsWith('image/') ||
        _imageExtensions.contains(extension)) {
      return _preview(sourceUri, LinkPreviewType.image);
    }
    if (mediaKind == PortfolioMediaKind.video ||
        mime.startsWith('video/') ||
        _videoExtensions.contains(extension)) {
      return _preview(sourceUri, LinkPreviewType.video);
    }
    if (mediaKind == PortfolioMediaKind.document) {
      return _preview(sourceUri, LinkPreviewType.document);
    }
    final canEmbedWebsite =
        !sourceUri.hasQuery &&
        !sourceUri.hasFragment &&
        (allowBlockedHost || !_isBlockedEmbedHost(host));
    return LinkPreviewInfo._(
      sourceUri: sourceUri,
      type: LinkPreviewType.website,
      embedUri: canEmbedWebsite ? sourceUri : null,
      canOpenExternally: true,
    );
  }

  final Uri sourceUri;
  final LinkPreviewType type;
  final Uri? embedUri;
  final bool canOpenExternally;

  bool get canEmbed => embedUri != null;

  bool get isMobileWebPreview =>
      type == LinkPreviewType.website &&
      sourceUri.host.toLowerCase() == 'focusbro-35cd2.web.app';

  bool get isWebsiteWithPreviewFallback {
    final lowerHost = sourceUri.host.toLowerCase();
    return type == LinkPreviewType.website &&
        lowerHost != 'github.com' &&
        !lowerHost.endsWith('.github.com');
  }

  static const _officeExtensions = {
    'doc',
    'docx',
    'ppt',
    'pptx',
    'xls',
    'xlsx',
  };
  static const _officeMimeTypes = {
    'application/msword',
    'application/vnd.openxmlformats-officedocument.wordprocessingml.document',
    'application/vnd.ms-powerpoint',
    'application/vnd.openxmlformats-officedocument.presentationml.presentation',
    'application/vnd.ms-excel',
    'application/vnd.openxmlformats-officedocument.spreadsheetml.sheet',
  };
  static const _imageExtensions = {
    'avif',
    'gif',
    'jpeg',
    'jpg',
    'png',
    'svg',
    'webp',
  };
  static const _videoExtensions = {
    'm4v',
    'mov',
    'mp4',
    'mpeg',
    'mpg',
    'ogv',
    'webm',
  };

  static LinkPreviewInfo _preview(Uri uri, LinkPreviewType type) {
    return LinkPreviewInfo._(
      sourceUri: uri,
      type: type,
      embedUri: uri,
      canOpenExternally: true,
    );
  }

  static Uri? _figmaEmbedUri(Uri uri, String host) {
    if (host != 'figma.com' && !host.endsWith('.figma.com')) return null;
    final segments = uri.pathSegments;
    if (segments.length < 2) return null;
    final type = switch (segments.first) {
      'design' || 'proto' || 'board' || 'slides' || 'deck' => segments.first,
      'file' => 'design',
      _ => null,
    };
    if (type == null || segments[1].isEmpty) return null;

    final query = <String, String>{
      'embed-host': 'wryck-porto',
      'footer': 'false',
      'viewport-controls': 'true',
      'page-selector': 'true',
      'theme': 'system',
    };
    for (final name in const [
      'node-id',
      'starting-point-node-id',
      'version-id',
    ]) {
      final value = uri.queryParameters[name];
      if (value != null && value.isNotEmpty) query[name] = value;
    }
    return Uri(
      scheme: 'https',
      host: 'embed.figma.com',
      pathSegments: [type, ...segments.skip(1)],
      queryParameters: query,
    );
  }

  static Uri? _googleDocumentPreviewUri(Uri uri, String host) {
    if (host == 'drive.google.com') {
      final segments = uri.pathSegments;
      final key = uri.queryParameters['resourcekey'];
      final foldersIndex = segments.indexOf('folders');
      if (foldersIndex >= 0 && foldersIndex + 1 < segments.length) {
        final folderId = segments[foldersIndex + 1];
        if (folderId.isEmpty) return null;
        return Uri(
          scheme: 'https',
          host: host,
          pathSegments: const ['embeddedfolderview'],
          queryParameters: {
            'id': folderId,
            if (key != null && key.isNotEmpty) 'resourcekey': key,
          },
          fragment: 'list',
        );
      }
      final idIndex = segments.indexOf('d');
      final fileId = idIndex >= 0 && idIndex + 1 < segments.length
          ? segments[idIndex + 1]
          : uri.queryParameters['id'];
      if (fileId == null || fileId.isEmpty) return null;
      return Uri(
        scheme: 'https',
        host: host,
        pathSegments: ['file', 'd', fileId, 'preview'],
        queryParameters:
            key == null || key.isEmpty ? null : {'resourcekey': key},
      );
    }

    if (host != 'docs.google.com') return null;
    final segments = uri.pathSegments;
    if (segments.length < 3) return null;
    final route = segments[0];
    if (!const {'document', 'spreadsheets', 'presentation'}.contains(route) ||
        segments[1] != 'd') {
      return null;
    }
    final fileId = segments[2];
    if (fileId.isEmpty) return null;
    return Uri(
      scheme: 'https',
      host: host,
      pathSegments: [route, 'd', fileId, 'preview'],
    );
  }

  static String _extension(String path) {
    final dot = path.lastIndexOf('.');
    return dot <= 0 || dot == path.length - 1
        ? ''
        : path.substring(dot + 1).toLowerCase();
  }

  static bool _hasSensitiveQuery(Uri uri) {
    const sensitiveNames = {
      'access_token',
      'auth',
      'authorization',
      'credential',
      'key',
      'secret',
      'sig',
      'signature',
      'token',
      'x-amz-credential',
      'x-amz-signature',
      'x-goog-signature',
    };
    return uri.queryParameters.keys.any(
      (name) => sensitiveNames.contains(name.toLowerCase()),
    );
  }

  static bool _isBlockedEmbedHost(String host) {
    final normalized = host.toLowerCase();
    return normalized == 'github.com' ||
        normalized.endsWith('.github.com');
  }

  static bool _isLocalHost(String host) {
    final normalized = host.toLowerCase();
    if (normalized == 'localhost' ||
        normalized.endsWith('.localhost') ||
        normalized.endsWith('.local') ||
        normalized.startsWith('[')) {
      return true;
    }
    final octets = normalized.split('.');
    if (octets.length != 4) return false;
    final values = octets.map(int.tryParse).toList();
    if (values.any((value) => value == null || value < 0 || value > 255)) {
      return false;
    }
    final first = values[0]!;
    final second = values[1]!;
    return first == 0 ||
        first == 10 ||
        first == 127 ||
        (first == 169 && second == 254) ||
        (first == 172 && second >= 16 && second <= 31) ||
        (first == 192 && second == 168);
  }
}
