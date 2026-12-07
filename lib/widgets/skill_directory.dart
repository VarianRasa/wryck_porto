import 'dart:math' as math;

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../models/portfolio_models.dart';
import '../theme/moru_tokens.dart';
import '../theme/quiet_editorial_icons.dart';
import '../theme/quiet_editorial_theme.dart';

enum SkillGlyph {
  python,
  javascript,
  dart,
  rust,
  html,
  css,
  php,
  flutter,
  database,
  sqlite,
  supabase,
  firebase,
  postgresql,
  vscode,
  androidStudio,
  zed,
  git,
  github,
  figma,
  pencil,
  figcraft,
  canva,
  drawio,
  capcut,
  adobe,
  lucidchart,
  microsoftOffice,
  word,
  excel,
  powerpoint,
  access,
  googleWorkspace,
  trello,
  notion,
  zoom,
  claude,
  codex,
  opencode,
  hermes,
  pi,
  factoryDroid,
  bnsp,
  ibm,
  hacktiv8,
  cuIcon,
}

class SkillLinkSpec {
  const SkillLinkSpec({
    required this.id,
    required this.label,
    required this.aliases,
    this.officialUrl,
    this.glyph = SkillGlyph.cuIcon,
    this.fallbackIcon = CupertinoIcons.sparkles,
  });

  final String id;
  final String label;
  final List<String> aliases;
  final String? officialUrl;
  final SkillGlyph glyph;
  final IconData fallbackIcon;
}

class SkillLinkGroup {
  const SkillLinkGroup({required this.title, required this.items});

  final String? title;
  final List<SkillLinkSpec> items;
}

class SkillDirectory {
  SkillDirectory._();

  static const List<SkillLinkSpec> catalog = [
    SkillLinkSpec(
      id: 'python',
      label: 'Python',
      aliases: ['python'],
      officialUrl: 'https://www.python.org/',
      glyph: SkillGlyph.python,
    ),
    SkillLinkSpec(
      id: 'javascript',
      label: 'JavaScript',
      aliases: ['javascript', 'js'],
      officialUrl: 'https://developer.mozilla.org/en-US/docs/Web/JavaScript',
      glyph: SkillGlyph.javascript,
    ),
    SkillLinkSpec(
      id: 'dart',
      label: 'Dart',
      aliases: ['dart'],
      officialUrl: 'https://dart.dev/',
      glyph: SkillGlyph.dart,
    ),
    SkillLinkSpec(
      id: 'rust',
      label: 'Rust',
      aliases: ['rust'],
      officialUrl: 'https://www.rust-lang.org/',
      glyph: SkillGlyph.rust,
    ),
    SkillLinkSpec(
      id: 'html',
      label: 'HTML',
      aliases: ['html'],
      officialUrl: 'https://developer.mozilla.org/en-US/docs/Web/HTML',
      glyph: SkillGlyph.html,
    ),
    SkillLinkSpec(
      id: 'css',
      label: 'CSS',
      aliases: ['css'],
      officialUrl: 'https://developer.mozilla.org/en-US/docs/Web/CSS',
      glyph: SkillGlyph.css,
    ),
    SkillLinkSpec(
      id: 'php',
      label: 'PHP',
      aliases: ['php'],
      officialUrl: 'https://www.php.net/',
      glyph: SkillGlyph.php,
    ),
    SkillLinkSpec(
      id: 'flutter',
      label: 'Flutter',
      aliases: ['flutter', 'flutter (framework)', 'flutter development'],
      officialUrl: 'https://flutter.dev/',
      glyph: SkillGlyph.flutter,
    ),
    SkillLinkSpec(
      id: 'sql',
      label: 'SQL',
      aliases: ['sql'],
      officialUrl: 'https://developer.mozilla.org/en-US/docs/Glossary/SQL',
      glyph: SkillGlyph.database,
    ),
    SkillLinkSpec(
      id: 'sqlite',
      label: 'SQLite',
      aliases: ['sqlite'],
      officialUrl: 'https://www.sqlite.org/',
      glyph: SkillGlyph.sqlite,
    ),
    SkillLinkSpec(
      id: 'supabase',
      label: 'Supabase',
      aliases: ['supabase'],
      officialUrl: 'https://supabase.com/',
      glyph: SkillGlyph.supabase,
    ),
    SkillLinkSpec(
      id: 'firebase',
      label: 'Firebase',
      aliases: ['firebase'],
      officialUrl: 'https://firebase.google.com/',
      glyph: SkillGlyph.firebase,
    ),
    SkillLinkSpec(
      id: 'postgresql',
      label: 'PostgreSQL',
      aliases: ['postgresql', 'postgres'],
      officialUrl: 'https://www.postgresql.org/',
      glyph: SkillGlyph.postgresql,
    ),
    SkillLinkSpec(
      id: 'vscode',
      label: 'Visual Studio Code',
      aliases: ['visual studio code', 'vs code', 'vscode'],
      officialUrl: 'https://code.visualstudio.com/',
      glyph: SkillGlyph.vscode,
    ),
    SkillLinkSpec(
      id: 'android-studio',
      label: 'Android Studio',
      aliases: ['android studio'],
      officialUrl: 'https://developer.android.com/studio',
      glyph: SkillGlyph.androidStudio,
    ),
    SkillLinkSpec(
      id: 'zed',
      label: 'Zed',
      aliases: ['zed'],
      officialUrl: 'https://zed.dev/',
      glyph: SkillGlyph.zed,
    ),
    SkillLinkSpec(
      id: 'git',
      label: 'Git',
      aliases: ['git'],
      officialUrl: 'https://git-scm.com/',
      glyph: SkillGlyph.git,
    ),
    SkillLinkSpec(
      id: 'github',
      label: 'GitHub',
      aliases: ['github'],
      officialUrl: 'https://github.com/',
      glyph: SkillGlyph.github,
    ),
    SkillLinkSpec(
      id: 'figma',
      label: 'Figma',
      aliases: ['figma'],
      officialUrl: 'https://www.figma.com/',
      glyph: SkillGlyph.figma,
    ),
    SkillLinkSpec(
      id: 'pencil',
      label: 'Pencil',
      aliases: ['pencil'],
      officialUrl: 'https://pen.dev/',
      glyph: SkillGlyph.pencil,
    ),
    SkillLinkSpec(
      id: 'figcraft',
      label: 'FigCraft',
      aliases: ['figcraft'],
      officialUrl: 'https://getartcraft.com/apps/figcraft',
      glyph: SkillGlyph.figcraft,
    ),
    SkillLinkSpec(
      id: 'canva',
      label: 'Canva',
      aliases: ['canva'],
      officialUrl: 'https://www.canva.com/',
      glyph: SkillGlyph.canva,
    ),
    SkillLinkSpec(
      id: 'drawio',
      label: 'Draw.io',
      aliases: ['draw.io', 'drawio'],
      officialUrl: 'https://www.drawio.com/',
      glyph: SkillGlyph.drawio,
    ),
    SkillLinkSpec(
      id: 'capcut',
      label: 'CapCut',
      aliases: ['capcut'],
      officialUrl: 'https://www.capcut.com/',
      glyph: SkillGlyph.capcut,
    ),
    SkillLinkSpec(
      id: 'picsart',
      label: 'Picsart',
      aliases: ['pictsart', 'picsart'],
      officialUrl: 'https://picsart.com/',
      fallbackIcon: CupertinoIcons.photo,
    ),
    SkillLinkSpec(
      id: 'lucidchart',
      label: 'Lucidchart',
      aliases: ['lucidchart'],
      officialUrl: 'https://www.lucidchart.com/',
      glyph: SkillGlyph.lucidchart,
    ),
    SkillLinkSpec(
      id: 'adobe',
      label: 'Adobe',
      aliases: ['adobe'],
      officialUrl: 'https://www.adobe.com/',
      glyph: SkillGlyph.adobe,
    ),
    SkillLinkSpec(
      id: 'claude-code',
      label: 'Claude Code',
      aliases: ['claude code'],
      officialUrl: 'https://www.anthropic.com/claude-code',
      glyph: SkillGlyph.claude,
    ),
    SkillLinkSpec(
      id: 'codex',
      label: 'Codex',
      aliases: ['codex'],
      officialUrl: 'https://openai.com/codex/',
      glyph: SkillGlyph.codex,
    ),
    SkillLinkSpec(
      id: 'opencode',
      label: 'OpenCode',
      aliases: ['opencode'],
      officialUrl: 'https://opencode.ai/',
      glyph: SkillGlyph.opencode,
    ),
    SkillLinkSpec(
      id: 'hermes-agent',
      label: 'Hermes Agent',
      aliases: ['hermes agent'],
      officialUrl: 'https://hermes-agent.org/',
      glyph: SkillGlyph.hermes,
    ),
    SkillLinkSpec(
      id: 'pi-agent',
      label: 'Pi Agent',
      aliases: ['pi agent'],
      officialUrl: 'https://pi.dev/',
      glyph: SkillGlyph.pi,
    ),
    SkillLinkSpec(
      id: 'factory-droid',
      label: 'Factory Droid',
      aliases: ['factory droid'],
      officialUrl: 'https://factory.ai/',
      glyph: SkillGlyph.factoryDroid,
    ),
    SkillLinkSpec(
      id: 'microsoft-office',
      label: 'Microsoft Office',
      aliases: ['microsoft office'],
      officialUrl: 'https://www.microsoft.com/microsoft-365',
      glyph: SkillGlyph.microsoftOffice,
    ),
    SkillLinkSpec(
      id: 'word',
      label: 'Word',
      aliases: ['word'],
      officialUrl: 'https://www.microsoft.com/microsoft-365/word',
      glyph: SkillGlyph.word,
    ),
    SkillLinkSpec(
      id: 'excel',
      label: 'Excel',
      aliases: ['excel'],
      officialUrl: 'https://www.microsoft.com/microsoft-365/excel',
      glyph: SkillGlyph.excel,
    ),
    SkillLinkSpec(
      id: 'powerpoint',
      label: 'PowerPoint',
      aliases: ['powerpoint'],
      officialUrl: 'https://www.microsoft.com/microsoft-365/powerpoint',
      glyph: SkillGlyph.powerpoint,
    ),
    SkillLinkSpec(
      id: 'access',
      label: 'Access',
      aliases: ['access'],
      officialUrl: 'https://www.microsoft.com/microsoft-365/access',
      glyph: SkillGlyph.access,
    ),
    SkillLinkSpec(
      id: 'google-workspace',
      label: 'Google Workspace',
      aliases: ['google workspace'],
      officialUrl: 'https://workspace.google.com/',
      glyph: SkillGlyph.googleWorkspace,
    ),
    SkillLinkSpec(
      id: 'trello',
      label: 'Trello',
      aliases: ['trello'],
      officialUrl: 'https://trello.com/',
      glyph: SkillGlyph.trello,
    ),
    SkillLinkSpec(
      id: 'notion',
      label: 'Notion',
      aliases: ['notion'],
      officialUrl: 'https://www.notion.com/',
      glyph: SkillGlyph.notion,
    ),
    SkillLinkSpec(
      id: 'zoom',
      label: 'Zoom',
      aliases: ['zoom'],
      officialUrl: 'https://zoom.us/',
      glyph: SkillGlyph.zoom,
    ),
    SkillLinkSpec(
      id: 'bnsp',
      label: 'BNSP',
      aliases: ['bnsp', 'junior web programmer'],
      officialUrl: 'https://bnsp.go.id/',
      glyph: SkillGlyph.bnsp,
    ),
    SkillLinkSpec(
      id: 'ibm-skillsbuild',
      label: 'IBM SkillsBuild',
      aliases: ['ibm skillsbuild', 'ibm', 'ibm/hactiv8', 'ibm/hacktiv8'],
      officialUrl: 'https://skillsbuild.org/',
      glyph: SkillGlyph.ibm,
    ),
    SkillLinkSpec(
      id: 'ibm-granite',
      label: 'IBM Granite',
      aliases: ['ibm granite'],
      officialUrl: 'https://www.ibm.com/granite',
      glyph: SkillGlyph.ibm,
    ),
    SkillLinkSpec(
      id: 'hacktiv8',
      label: 'Hacktiv8',
      aliases: ['hacktiv8', 'hactiv8'],
      officialUrl: 'https://www.hacktiv8.com/',
      glyph: SkillGlyph.hacktiv8,
    ),
    SkillLinkSpec(
      id: 'generative-ai',
      label: 'Generative AI',
      aliases: ['generative ai'],
      officialUrl: 'https://www.ibm.com/topics/generative-ai',
      fallbackIcon: CupertinoIcons.sparkles,
    ),
    SkillLinkSpec(
      id: 'web-development',
      label: 'Web Development',
      aliases: ['web development'],
      officialUrl: 'https://developer.mozilla.org/en-US/docs/Learn_web_development',
      fallbackIcon: CupertinoIcons.globe,
    ),
    SkillLinkSpec(
      id: 'software-development',
      label: 'Software Development',
      aliases: ['software development', 'flutter developer'],
      officialUrl: 'https://developer.mozilla.org/',
      fallbackIcon: CupertinoIcons.chevron_left_slash_chevron_right,
    ),
    SkillLinkSpec(
      id: 'system-analysis',
      label: 'System Analysis',
      aliases: ['system analysis'],
      officialUrl: 'https://www.uml.org/',
      fallbackIcon: CupertinoIcons.flowchart,
    ),
    SkillLinkSpec(
      id: 'ui-ux-design',
      label: 'UI/UX Design',
      aliases: ['ui/ux design', 'ui/ux designer'],
      officialUrl: 'https://www.nngroup.com/',
      fallbackIcon: CupertinoIcons.layers_alt,
    ),
    SkillLinkSpec(
      id: 'product-designer',
      label: 'Product Designer',
      aliases: ['product designer', 'product design'],
      officialUrl: 'https://www.figma.com/resource-library/what-is-product-design/',
      fallbackIcon: CupertinoIcons.cube_box,
    ),
    SkillLinkSpec(
      id: 'database-management',
      label: 'Database Management',
      aliases: ['database management', 'data engineer'],
      officialUrl: 'https://www.postgresql.org/docs/',
      glyph: SkillGlyph.database,
    ),
    SkillLinkSpec(
      id: 'artificial-intelligence',
      label: 'Artificial Intelligence',
      aliases: ['artificial intelligence', 'data analyst', 'data scientist'],
      officialUrl: 'https://ai.google/',
      fallbackIcon: CupertinoIcons.sparkles,
    ),
    SkillLinkSpec(
      id: 'indonesian',
      label: 'Bahasa Indonesia',
      aliases: ['indonesia', 'indonesian'],
      officialUrl: 'https://kbbi.kemdikbud.go.id/',
      fallbackIcon: CupertinoIcons.globe,
    ),
    SkillLinkSpec(
      id: 'english',
      label: 'English',
      aliases: ['english'],
      officialUrl: 'https://dictionary.cambridge.org/',
      fallbackIcon: CupertinoIcons.globe,
    ),
    SkillLinkSpec(
      id: 'problem-solving',
      label: 'Problem-Solving',
      aliases: ['problem-solving', 'problem solving'],
      fallbackIcon: CupertinoIcons.lightbulb,
    ),
    SkillLinkSpec(
      id: 'analytical-thinking',
      label: 'Analytical Thinking',
      aliases: ['analytical thinking'],
      fallbackIcon: CupertinoIcons.chart_bar,
    ),
    SkillLinkSpec(
      id: 'teamwork',
      label: 'Teamwork',
      aliases: ['teamwork'],
      fallbackIcon: CupertinoIcons.person_2,
    ),
    SkillLinkSpec(
      id: 'communication',
      label: 'Communication',
      aliases: ['communication'],
      fallbackIcon: CupertinoIcons.chat_bubble_2,
    ),
    SkillLinkSpec(
      id: 'adaptability',
      label: 'Adaptability',
      aliases: ['adaptability', 'adaptation'],
      fallbackIcon: CupertinoIcons.arrow_2_circlepath,
    ),
    SkillLinkSpec(
      id: 'creativity',
      label: 'Creativity',
      aliases: ['creativity', 'creative'],
      fallbackIcon: CupertinoIcons.paintbrush,
    ),
  ];

  static final Map<String, SkillLinkSpec> _byAlias = {
    for (final spec in catalog)
      for (final alias in spec.aliases) alias: spec,
  };

  static bool supportsEntry(PortfolioEntry entry) {
    return entry.kind == PortfolioEntryKind.skill ||
        entry.kind == PortfolioEntryKind.tools ||
        entry.kind == PortfolioEntryKind.certification ||
        entry.kind == PortfolioEntryKind.language;
  }

  static SkillLinkSpec? matchToken(String raw) {
    final normalized = raw.trim().toLowerCase().replaceAll(RegExp(r'\.+$'), '');
    if (normalized.isEmpty) return null;
    final direct = _byAlias[normalized];
    if (direct != null) return direct;
    // Strip trailing qualifiers like "(Native Proficiency)" or "(framework)".
    final withoutParens = normalized
        .replaceAll(RegExp(r'\s*\([^)]*\)'), '')
        .trim();
    if (withoutParens != normalized) {
      return _byAlias[withoutParens];
    }
    return null;
  }

  static List<SkillLinkSpec> _matchPhraseTokens(String text) {
    final results = <SkillLinkSpec>[];
    final seen = <String>{};
    // Expand "Microsoft Office (Word, Excel, PowerPoint)" into Office + sub-apps.
    final rawParts = text.split(RegExp(r'[,;()]'));
    for (final rawPart in rawParts) {
      final part = rawPart.trim();
      if (part.isEmpty) continue;
      final subParts = part.split(RegExp(r'\s+(?:and|dan)\s+|/'));
      final candidates = subParts.length > 1 ? [part, ...subParts] : [part];
      for (final candidate in candidates) {
        final spec = matchToken(candidate);
        if (spec != null && seen.add(spec.id)) {
          results.add(spec);
        }
      }
      // Handle compact combined tokens like "Git/GitHub" or "IBM/Hactiv8".
      if (part.contains('/')) {
        for (final piece in part.split('/')) {
          final spec = matchToken(piece);
          if (spec != null && seen.add(spec.id)) {
            results.add(spec);
          }
        }
      }
    }
    return results;
  }

  static List<SkillLinkGroup> groupsForEntry(
    PortfolioEntry entry,
    PortfolioLanguage language,
  ) {
    if (!supportsEntry(entry)) return const [];

    final groups = <SkillLinkGroup>[];
    final seenIds = <String>{};

    for (final bullet in entry.bulletsFor(language)) {
      final colonIndex = bullet.indexOf(':');
      String? heading;
      String body = bullet;
      if (colonIndex > 0 && colonIndex < bullet.length - 1) {
        heading = bullet.substring(0, colonIndex).trim();
        body = bullet.substring(colonIndex + 1).trim();
      }
      final matched = _matchPhraseTokens(body);
      final unique = matched.where((item) => seenIds.add(item.id)).toList();
      if (unique.isNotEmpty) {
        groups.add(SkillLinkGroup(title: heading, items: unique));
      }
    }

    // For Certification or legacy narrative bullets without comma lists,
    // scan tags, bullets, and summary for known issuers and technologies.
    final extraItems = <SkillLinkSpec>[];
    for (final tag in entry.tags) {
      final spec = matchToken(tag);
      if (spec != null && seenIds.add(spec.id)) {
        extraItems.add(spec);
      }
    }
    if (extraItems.isEmpty && groups.isEmpty) {
      final corpus = [
        entry.summaryFor(language),
        ...entry.bulletsFor(language),
      ].join(' ').toLowerCase();
      for (final spec in catalog) {
        for (final alias in spec.aliases) {
          if (alias.length < 3) continue;
          final pattern = RegExp(
            '(^|[^a-z0-9])${RegExp.escape(alias)}([^a-z0-9]|\$)',
          );
          if (pattern.hasMatch(corpus) && seenIds.add(spec.id)) {
            extraItems.add(spec);
            break;
          }
        }
      }
    } else if (extraItems.isNotEmpty) {
      groups.add(
        SkillLinkGroup(
          title: language == PortfolioLanguage.en
              ? 'Additional links'
              : 'Tautan lainnya',
          items: extraItems,
        ),
      );
    }

    if (groups.isEmpty && extraItems.isNotEmpty) {
      groups.add(SkillLinkGroup(title: null, items: extraItems));
    }

    return groups;
  }

  static bool hasLinksForEntry(
    PortfolioEntry entry,
    PortfolioLanguage language,
  ) => groupsForEntry(entry, language).isNotEmpty;
}

class SkillLinksSection extends StatelessWidget {
  const SkillLinksSection({
    super.key,
    required this.groups,
    required this.language,
  });

  final List<SkillLinkGroup> groups;
  final PortfolioLanguage language;

  @override
  Widget build(BuildContext context) {
    final quietTokens = Theme.of(context).extension<QuietEditorialTokens>();
    final theme = Theme.of(context);
    final labelColor =
        quietTokens?.textMuted ?? theme.colorScheme.onSurfaceVariant;

    return Column(
      key: const ValueKey('skill-links-section'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (var i = 0; i < groups.length; i++) ...[
          if (i > 0) const SizedBox(height: 16),
          if (groups[i].title != null && groups[i].title!.isNotEmpty) ...[
            Text(
              groups[i].title!,
              style: QuietEditorialTheme.withWeight(
                theme.textTheme.bodySmall?.copyWith(color: labelColor),
                FontWeight.w500,
              ),
            ),
            const SizedBox(height: 8),
          ],
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final spec in groups[i].items)
                SkillLinkChip(spec: spec, language: language),
            ],
          ),
        ],
      ],
    );
  }
}

class SkillLinkChip extends StatefulWidget {
  const SkillLinkChip({
    super.key,
    required this.spec,
    required this.language,
  });

  final SkillLinkSpec spec;
  final PortfolioLanguage language;

  @override
  State<SkillLinkChip> createState() => _SkillLinkChipState();
}

class _SkillLinkChipState extends State<SkillLinkChip> {
  bool _hovered = false;
  bool _focused = false;

  bool get _hasLink => widget.spec.officialUrl != null;

  Future<void> _openOfficial() async {
    final raw = widget.spec.officialUrl;
    if (raw == null) return;
    final uri = Uri.tryParse(raw);
    if (uri == null) return;
    await launchUrl(uri, mode: LaunchMode.externalApplication);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final quietTokens = theme.extension<QuietEditorialTokens>();
    final emphasized = _hovered || _focused;

    final inkColor =
        quietTokens?.textPrimary ?? theme.colorScheme.onSurface;
    final mutedColor =
        quietTokens?.textMuted ?? theme.colorScheme.onSurfaceVariant;
    final hoverFill =
        quietTokens?.hover ??
        theme.colorScheme.surfaceContainerHighest.withValues(alpha: 0.5);
    final borderColor = _focused
        ? (quietTokens?.focus ?? theme.colorScheme.primary)
        : (emphasized
              ? (quietTokens?.borderStrong ?? theme.dividerColor)
              : (quietTokens?.borderSubtle ?? theme.dividerColor));

    final chipBody = ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 44),
      child: AnimatedContainer(
        duration: MediaQuery.disableAnimationsOf(context)
            ? Duration.zero
            : MoruMotion.base,
        curve: MoruMotion.standard,
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
        decoration: BoxDecoration(
          color: emphasized ? hoverFill : Colors.transparent,
          borderRadius: BorderRadius.circular(_focused ? 3 : 2),
          border: Border.all(
            color: borderColor,
            width: _focused ? 1.5 : 1,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            SkillGlyphIcon(
              spec: widget.spec,
              color: inkColor,
              size: 16,
            ),
            const SizedBox(width: 8),
            Text(
              widget.spec.label,
              style: QuietEditorialTheme.withWeight(
                theme.textTheme.bodySmall?.copyWith(
                  fontSize: 13,
                  color: inkColor,
                ),
                FontWeight.w500,
              ),
            ),
            if (_hasLink) ...[
              const SizedBox(width: 6),
              Icon(
                QuietEditorialIcons.externalLink,
                size: 12,
                color: emphasized ? inkColor : mutedColor,
              ),
            ],
          ],
        ),
      ),
    );

    if (!_hasLink) {
      return Semantics(
        label: widget.spec.label,
        child: chipBody,
      );
    }

    final tooltip = widget.language == PortfolioLanguage.en
        ? 'Open official site: ${widget.spec.officialUrl}'
        : 'Buka situs resmi: ${widget.spec.officialUrl}';

    return Tooltip(
      message: tooltip,
      child: Semantics(
        button: true,
        link: true,
        label: '${widget.spec.label} (${widget.spec.officialUrl})',
        child: MouseRegion(
          cursor: SystemMouseCursors.click,
          onEnter: (_) => setState(() => _hovered = true),
          onExit: (_) => setState(() => _hovered = false),
          child: InkWell(
            key: ValueKey('skill-link-${widget.spec.id}'),
            onTap: _openOfficial,
            onFocusChange: (focused) => setState(() => _focused = focused),
            focusColor: Colors.transparent,
            hoverColor: Colors.transparent,
            splashColor: Colors.transparent,
            borderRadius: BorderRadius.circular(2),
            child: chipBody,
          ),
        ),
      ),
    );
  }
}

class SkillGlyphIcon extends StatelessWidget {
  const SkillGlyphIcon({
    super.key,
    required this.spec,
    required this.color,
    this.size = 16,
  });

  final SkillLinkSpec spec;
  final Color color;
  final double size;

  @override
  Widget build(BuildContext context) {
    if (spec.glyph == SkillGlyph.cuIcon) {
      return Icon(spec.fallbackIcon, size: size, color: color);
    }
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(
        painter: _SkillGlyphPainter(glyph: spec.glyph, color: color),
      ),
    );
  }
}

class _SkillGlyphPainter extends CustomPainter {
  const _SkillGlyphPainter({required this.glyph, required this.color});

  final SkillGlyph glyph;
  final Color color;

  void _paintMonogram(Canvas canvas, Size size, String text, {bool boxed = false}) {
    final stroke = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.25
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    if (boxed) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(1, 1, size.width - 2, size.height - 2),
          const Radius.circular(2.5),
        ),
        stroke,
      );
    }
    final tp = TextPainter(
      text: TextSpan(
        text: text,
        style: TextStyle(
          color: color,
          fontSize: text.length >= 3 ? size.width * 0.42 : size.width * 0.52,
          fontWeight: FontWeight.w700,
          height: 1.0,
          letterSpacing: -0.4,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    tp.paint(
      canvas,
      Offset((size.width - tp.width) / 2, (size.height - tp.height) / 2),
    );
  }

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final stroke = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.3
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    final fill = Paint()
      ..color = color
      ..style = PaintingStyle.fill;

    switch (glyph) {
      case SkillGlyph.python:
        // Interlocked twin blocks reminiscent of the Python emblem.
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromLTWH(w * 0.16, h * 0.10, w * 0.50, h * 0.44),
            const Radius.circular(3),
          ),
          stroke,
        );
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromLTWH(w * 0.34, h * 0.46, w * 0.50, h * 0.44),
            const Radius.circular(3),
          ),
          stroke,
        );
        canvas.drawCircle(Offset(w * 0.31, h * 0.25), 1.0, fill);
        canvas.drawCircle(Offset(w * 0.69, h * 0.75), 1.0, fill);
      case SkillGlyph.javascript:
        _paintMonogram(canvas, size, 'JS', boxed: true);
      case SkillGlyph.dart:
        final dartPath = Path()
          ..moveTo(w * 0.20, h * 0.42)
          ..lineTo(w * 0.58, h * 0.12)
          ..lineTo(w * 0.88, h * 0.36)
          ..lineTo(w * 0.88, h * 0.78)
          ..lineTo(w * 0.46, h * 0.88)
          ..lineTo(w * 0.12, h * 0.54)
          ..close();
        canvas.drawPath(dartPath, stroke);
        canvas.drawLine(
          Offset(w * 0.20, h * 0.42),
          Offset(w * 0.88, h * 0.78),
          stroke,
        );
      case SkillGlyph.rust:
        // Gear ring with R core.
        canvas.drawCircle(Offset(w * 0.5, h * 0.5), w * 0.34, stroke);
        for (var i = 0; i < 8; i++) {
          final angle = i * math.pi / 4;
          canvas.drawLine(
            Offset(w * 0.5 + math.cos(angle) * w * 0.34, h * 0.5 + math.sin(angle) * h * 0.34),
            Offset(w * 0.5 + math.cos(angle) * w * 0.45, h * 0.5 + math.sin(angle) * h * 0.45),
            stroke,
          );
        }
        _paintMonogram(canvas, size, 'R');
      case SkillGlyph.html:
        final htmlPath = Path()
          ..moveTo(w * 0.42, h * 0.26)
          ..lineTo(w * 0.16, h * 0.50)
          ..lineTo(w * 0.42, h * 0.74)
          ..moveTo(w * 0.58, h * 0.26)
          ..lineTo(w * 0.84, h * 0.50)
          ..lineTo(w * 0.58, h * 0.74);
        canvas.drawPath(htmlPath, stroke);
      case SkillGlyph.css:
        _paintMonogram(canvas, size, '#', boxed: true);
      case SkillGlyph.php:
        _paintMonogram(canvas, size, 'PHP', boxed: true);
      case SkillGlyph.flutter:
        final upperWing = Path()
          ..moveTo(w * 0.55, h * 0.10)
          ..lineTo(w * 0.84, h * 0.10)
          ..lineTo(w * 0.32, h * 0.62)
          ..lineTo(w * 0.18, h * 0.48)
          ..close();
        final lowerWing = Path()
          ..moveTo(w * 0.55, h * 0.48)
          ..lineTo(w * 0.84, h * 0.48)
          ..lineTo(w * 0.58, h * 0.74)
          ..lineTo(w * 0.84, h * 0.92)
          ..lineTo(w * 0.54, h * 0.92)
          ..lineTo(w * 0.34, h * 0.72)
          ..close();
        canvas.drawPath(upperWing, stroke);
        canvas.drawPath(lowerWing, stroke);
      case SkillGlyph.database || SkillGlyph.postgresql || SkillGlyph.sqlite:
        // Stacked cylinder layers.
        canvas.drawOval(Rect.fromLTWH(w * 0.18, h * 0.12, w * 0.64, h * 0.24), stroke);
        final body = Path()
          ..moveTo(w * 0.18, h * 0.24)
          ..lineTo(w * 0.18, h * 0.76)
          ..arcToPoint(
            Offset(w * 0.82, h * 0.76),
            radius: Radius.elliptical(w * 0.32, h * 0.12),
            clockwise: false,
          )
          ..lineTo(w * 0.82, h * 0.24);
        canvas.drawPath(body, stroke);
        canvas.drawArc(
          Rect.fromLTWH(w * 0.18, h * 0.40, w * 0.64, h * 0.22),
          0,
          math.pi,
          false,
          stroke,
        );
      case SkillGlyph.supabase:
        final bolt = Path()
          ..moveTo(w * 0.56, h * 0.10)
          ..lineTo(w * 0.22, h * 0.56)
          ..lineTo(w * 0.50, h * 0.56)
          ..lineTo(w * 0.44, h * 0.90)
          ..lineTo(w * 0.78, h * 0.44)
          ..lineTo(w * 0.50, h * 0.44)
          ..close();
        canvas.drawPath(bolt, stroke);
      case SkillGlyph.firebase:
        final flame = Path()
          ..moveTo(w * 0.24, h * 0.76)
          ..lineTo(w * 0.34, h * 0.14)
          ..lineTo(w * 0.52, h * 0.42)
          ..lineTo(w * 0.68, h * 0.24)
          ..lineTo(w * 0.78, h * 0.76)
          ..lineTo(w * 0.50, h * 0.90)
          ..close();
        canvas.drawPath(flame, stroke);
      case SkillGlyph.vscode:
        final ribbon = Path()
          ..moveTo(w * 0.20, h * 0.32)
          ..lineTo(w * 0.76, h * 0.82)
          ..lineTo(w * 0.76, h * 0.18)
          ..lineTo(w * 0.20, h * 0.68);
        canvas.drawPath(ribbon, stroke);
      case SkillGlyph.androidStudio:
        canvas.drawCircle(Offset(w * 0.5, h * 0.24), 1.6, stroke);
        canvas.drawLine(Offset(w * 0.5, h * 0.28), Offset(w * 0.22, h * 0.86), stroke);
        canvas.drawLine(Offset(w * 0.5, h * 0.28), Offset(w * 0.78, h * 0.86), stroke);
        canvas.drawArc(Rect.fromLTWH(w * 0.22, h * 0.42, w * 0.56, h * 0.34), 0, math.pi, false, stroke);
      case SkillGlyph.zed:
        _paintMonogram(canvas, size, 'Z', boxed: true);
      case SkillGlyph.git:
        canvas.drawLine(Offset(w * 0.32, h * 0.20), Offset(w * 0.32, h * 0.80), stroke);
        canvas.drawLine(Offset(w * 0.32, h * 0.38), Offset(w * 0.70, h * 0.58), stroke);
        canvas.drawCircle(Offset(w * 0.32, h * 0.20), 1.8, fill);
        canvas.drawCircle(Offset(w * 0.32, h * 0.80), 1.8, fill);
        canvas.drawCircle(Offset(w * 0.70, h * 0.58), 1.8, fill);
      case SkillGlyph.github:
        canvas.drawCircle(Offset(w * 0.50, h * 0.54), w * 0.34, stroke);
        final ears = Path()
          ..moveTo(w * 0.28, h * 0.30)
          ..lineTo(w * 0.32, h * 0.14)
          ..lineTo(w * 0.42, h * 0.22)
          ..moveTo(w * 0.72, h * 0.30)
          ..lineTo(w * 0.68, h * 0.14)
          ..lineTo(w * 0.58, h * 0.22);
        canvas.drawPath(ears, stroke);
      case SkillGlyph.figma:
        final r = w * 0.14;
        canvas.drawRRect(
          RRect.fromRectAndRadius(Rect.fromLTWH(w * 0.22, h * 0.10, w * 0.28, h * 0.26), Radius.circular(r)),
          stroke,
        );
        canvas.drawRRect(
          RRect.fromRectAndRadius(Rect.fromLTWH(w * 0.50, h * 0.10, w * 0.28, h * 0.26), Radius.circular(r)),
          stroke,
        );
        canvas.drawRRect(
          RRect.fromRectAndRadius(Rect.fromLTWH(w * 0.22, h * 0.36, w * 0.28, h * 0.26), Radius.circular(r)),
          stroke,
        );
        canvas.drawCircle(Offset(w * 0.64, h * 0.49), w * 0.13, stroke);
        canvas.drawRRect(
          RRect.fromRectAndRadius(Rect.fromLTWH(w * 0.22, h * 0.62, w * 0.28, h * 0.26), Radius.circular(r)),
          stroke,
        );
      case SkillGlyph.pencil:
        final pen = Path()
          ..moveTo(w * 0.72, h * 0.14)
          ..lineTo(w * 0.86, h * 0.28)
          ..lineTo(w * 0.34, h * 0.80)
          ..lineTo(w * 0.16, h * 0.84)
          ..lineTo(w * 0.20, h * 0.66)
          ..close();
        canvas.drawPath(pen, stroke);
      case SkillGlyph.figcraft:
        canvas.drawRect(Rect.fromLTWH(w * 0.18, h * 0.18, 4, 4), stroke);
        canvas.drawRect(Rect.fromLTWH(w * 0.68, h * 0.68, 4, 4), stroke);
        canvas.drawLine(Offset(w * 0.34, h * 0.26), Offset(w * 0.72, h * 0.64), stroke);
      case SkillGlyph.canva:
        _paintMonogram(canvas, size, 'C', boxed: true);
      case SkillGlyph.drawio || SkillGlyph.lucidchart:
        canvas.drawRect(Rect.fromLTWH(w * 0.36, h * 0.14, w * 0.28, h * 0.22), stroke);
        canvas.drawRect(Rect.fromLTWH(w * 0.14, h * 0.64, w * 0.28, h * 0.22), stroke);
        canvas.drawRect(Rect.fromLTWH(w * 0.58, h * 0.64, w * 0.28, h * 0.22), stroke);
        canvas.drawLine(Offset(w * 0.50, h * 0.36), Offset(w * 0.28, h * 0.64), stroke);
        canvas.drawLine(Offset(w * 0.50, h * 0.36), Offset(w * 0.72, h * 0.64), stroke);
      case SkillGlyph.capcut:
        final cut = Path()
          ..moveTo(w * 0.20, h * 0.24)
          ..lineTo(w * 0.80, h * 0.50)
          ..lineTo(w * 0.20, h * 0.76)
          ..moveTo(w * 0.80, h * 0.24)
          ..lineTo(w * 0.20, h * 0.50)
          ..lineTo(w * 0.80, h * 0.76);
        canvas.drawPath(cut, stroke);
      case SkillGlyph.adobe:
        final aPath = Path()
          ..moveTo(w * 0.18, h * 0.82)
          ..lineTo(w * 0.50, h * 0.16)
          ..lineTo(w * 0.82, h * 0.82);
        canvas.drawPath(aPath, stroke);
      case SkillGlyph.microsoftOffice:
        canvas.drawRect(Rect.fromLTWH(w * 0.16, h * 0.16, w * 0.30, h * 0.30), stroke);
        canvas.drawRect(Rect.fromLTWH(w * 0.54, h * 0.16, w * 0.30, h * 0.30), stroke);
        canvas.drawRect(Rect.fromLTWH(w * 0.16, h * 0.54, w * 0.30, h * 0.30), stroke);
        canvas.drawRect(Rect.fromLTWH(w * 0.54, h * 0.54, w * 0.30, h * 0.30), stroke);
      case SkillGlyph.word:
        _paintMonogram(canvas, size, 'W', boxed: true);
      case SkillGlyph.excel:
        _paintMonogram(canvas, size, 'X', boxed: true);
      case SkillGlyph.powerpoint:
        _paintMonogram(canvas, size, 'P', boxed: true);
      case SkillGlyph.access:
        _paintMonogram(canvas, size, 'A', boxed: true);
      case SkillGlyph.googleWorkspace:
        canvas.drawCircle(Offset(w * 0.30, h * 0.30), 2.0, stroke);
        canvas.drawCircle(Offset(w * 0.70, h * 0.30), 2.0, stroke);
        canvas.drawCircle(Offset(w * 0.30, h * 0.70), 2.0, stroke);
        canvas.drawCircle(Offset(w * 0.70, h * 0.70), 2.0, stroke);
      case SkillGlyph.trello:
        canvas.drawRRect(
          RRect.fromRectAndRadius(Rect.fromLTWH(1, 1, w - 2, h - 2), const Radius.circular(2.5)),
          stroke,
        );
        canvas.drawRect(Rect.fromLTWH(w * 0.24, h * 0.24, w * 0.20, h * 0.52), stroke);
        canvas.drawRect(Rect.fromLTWH(w * 0.56, h * 0.24, w * 0.20, h * 0.34), stroke);
      case SkillGlyph.notion:
        _paintMonogram(canvas, size, 'N', boxed: true);
      case SkillGlyph.zoom:
        canvas.drawRRect(
          RRect.fromRectAndRadius(Rect.fromLTWH(w * 0.12, h * 0.26, w * 0.52, h * 0.48), const Radius.circular(2.5)),
          stroke,
        );
        final lens = Path()
          ..moveTo(w * 0.68, h * 0.40)
          ..lineTo(w * 0.88, h * 0.28)
          ..lineTo(w * 0.88, h * 0.72)
          ..lineTo(w * 0.68, h * 0.60)
          ..close();
        canvas.drawPath(lens, stroke);
      case SkillGlyph.claude:
        // Six-ray starburst mark.
        for (var i = 0; i < 6; i++) {
          final a = i * math.pi / 3;
          canvas.drawLine(
            Offset(w * 0.5 + math.cos(a) * w * 0.14, h * 0.5 + math.sin(a) * h * 0.14),
            Offset(w * 0.5 + math.cos(a) * w * 0.42, h * 0.5 + math.sin(a) * h * 0.42),
            stroke,
          );
        }
      case SkillGlyph.codex:
        final hex = Path();
        for (var i = 0; i < 6; i++) {
          final a = i * math.pi / 3 - math.pi / 6;
          final pt = Offset(
            w * 0.5 + math.cos(a) * w * 0.38,
            h * 0.5 + math.sin(a) * h * 0.38,
          );
          if (i == 0) {
            hex.moveTo(pt.dx, pt.dy);
          } else {
            hex.lineTo(pt.dx, pt.dy);
          }
        }
        hex.close();
        canvas.drawPath(hex, stroke);
        canvas.drawCircle(Offset(w * 0.5, h * 0.5), 1.6, fill);
      case SkillGlyph.opencode:
        _paintMonogram(canvas, size, '>_', boxed: true);
      case SkillGlyph.hermes:
        final wings = Path()
          ..moveTo(w * 0.14, h * 0.36)
          ..quadraticBezierTo(w * 0.50, h * 0.14, w * 0.86, h * 0.36)
          ..moveTo(w * 0.24, h * 0.62)
          ..quadraticBezierTo(w * 0.50, h * 0.44, w * 0.76, h * 0.62);
        canvas.drawPath(wings, stroke);
        canvas.drawLine(Offset(w * 0.5, h * 0.24), Offset(w * 0.5, h * 0.84), stroke);
      case SkillGlyph.pi:
        _paintMonogram(canvas, size, 'π', boxed: true);
      case SkillGlyph.factoryDroid:
        canvas.drawRRect(
          RRect.fromRectAndRadius(Rect.fromLTWH(w * 0.18, h * 0.24, w * 0.64, h * 0.54), const Radius.circular(3)),
          stroke,
        );
        canvas.drawCircle(Offset(w * 0.38, h * 0.50), 1.2, fill);
        canvas.drawCircle(Offset(w * 0.62, h * 0.50), 1.2, fill);
        canvas.drawLine(Offset(w * 0.5, h * 0.10), Offset(w * 0.5, h * 0.24), stroke);
      case SkillGlyph.bnsp:
        canvas.drawCircle(Offset(w * 0.50, h * 0.42), w * 0.28, stroke);
        canvas.drawLine(Offset(w * 0.38, h * 0.68), Offset(w * 0.32, h * 0.90), stroke);
        canvas.drawLine(Offset(w * 0.62, h * 0.68), Offset(w * 0.68, h * 0.90), stroke);
      case SkillGlyph.ibm:
        _paintMonogram(canvas, size, 'IBM');
      case SkillGlyph.hacktiv8:
        _paintMonogram(canvas, size, 'H8', boxed: true);
      case SkillGlyph.cuIcon:
        break;
    }
  }

  @override
  bool shouldRepaint(covariant _SkillGlyphPainter oldDelegate) =>
      oldDelegate.glyph != glyph || oldDelegate.color != color;
}
