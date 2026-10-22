import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../models/portfolio_models.dart';
import '../services/profile_quote_service.dart';
import '../theme/moru_tokens.dart';
import 'motion.dart';
import 'neumorphic_surface.dart';

class ProfileQuoteBubble extends StatefulWidget {
  const ProfileQuoteBubble({super.key, required this.language, this.service});

  final PortfolioLanguage language;
  final ProfileQuoteService? service;

  @override
  State<ProfileQuoteBubble> createState() => _ProfileQuoteBubbleState();
}

class _ProfileQuoteBubbleState extends State<ProfileQuoteBubble> {
  static const _rotationInterval = Duration(seconds: 8);
  static const _quotesId = [
    ProfileQuote(
      text: 'Langkah kecil hari ini membangun karya besar esok.',
      attribution: '',
    ),
    ProfileQuote(text: 'Terus belajar, terus bertumbuh.', attribution: ''),
    ProfileQuote(text: 'Kualitas lahir dari konsistensi.', attribution: ''),
  ];
  static const _quotesEn = [
    ProfileQuote(
      text: 'Small steps today shape meaningful work tomorrow.',
      attribution: '',
    ),
    ProfileQuote(text: 'Keep learning. Keep building.', attribution: ''),
    ProfileQuote(
      text: 'Consistency turns ideas into progress.',
      attribution: '',
    ),
  ];

  late final ProfileQuoteService _service;
  late final bool _ownsService;
  late List<ProfileQuote> _quotes;
  Timer? _rotationTimer;
  var _index = 0;
  var _hasRemoteQuotes = false;

  @override
  void initState() {
    super.initState();
    _ownsService = widget.service == null;
    _service = widget.service ?? ProfileQuoteService();
    _quotes = _fallbackQuotes;
    _rotationTimer = Timer.periodic(_rotationInterval, (_) => _rotate());
    if (kIsWeb || widget.service != null) unawaited(_loadRemoteQuotes());
  }

  @override
  void didUpdateWidget(covariant ProfileQuoteBubble oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.language != widget.language && !_hasRemoteQuotes) {
      setState(() {
        _quotes = _fallbackQuotes;
        _index = 0;
      });
    }
  }

  List<ProfileQuote> get _fallbackQuotes =>
      widget.language == PortfolioLanguage.en ? _quotesEn : _quotesId;

  Future<void> _loadRemoteQuotes() async {
    final quotes = await _service.fetchQuotes();
    if (!mounted || quotes.isEmpty) return;
    quotes.shuffle();
    setState(() {
      _quotes = quotes;
      _index = 0;
      _hasRemoteQuotes = true;
    });
  }

  void _rotate() {
    if (!mounted || _quotes.length < 2) return;
    setState(() => _index = (_index + 1) % _quotes.length);
  }

  Future<void> _openSource(Uri sourceUri) async {
    await launchUrl(sourceUri, mode: LaunchMode.externalApplication);
  }

  @override
  void dispose() {
    _rotationTimer?.cancel();
    if (_ownsService) _service.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final quote = _quotes[_index];
    final isEnglish = widget.language == PortfolioLanguage.en;
    final shadow = NeumorphicTokens.decoration(
      context,
      radius: MoruRadius.floating,
      depth: 2,
    ).boxShadow;

    return Semantics(
      key: const ValueKey('profile-quote-bubble'),
      container: true,
      liveRegion: true,
      label: '${isEnglish ? 'Quote' : 'Kutipan'}: ${quote.text}',
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 280),
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            Container(
              padding: const EdgeInsets.fromLTRB(
                MoruSpacing.md,
                MoruSpacing.sm,
                MoruSpacing.md,
                MoruSpacing.xs,
              ),
              decoration: BoxDecoration(
                color: theme.colorScheme.surface,
                borderRadius: BorderRadius.circular(MoruRadius.floating),
                border: Border.all(color: theme.colorScheme.outlineVariant),
                boxShadow: shadow,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(
                        Icons.format_quote_rounded,
                        size: 18,
                        color: theme.colorScheme.primary,
                      ),
                      const SizedBox(width: MoruSpacing.xs),
                      Expanded(
                        child: AnimatedSwitcher(
                          duration: motionDuration(context, MoruMotion.fast),
                          child: Text(
                            quote.text,
                            key: ValueKey(quote.text),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: theme.colorScheme.onSurface,
                              fontWeight: FontWeight.w600,
                              height: 1.25,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  if (quote.attribution.isNotEmpty ||
                      quote.sourceUri != null) ...[
                    const SizedBox(height: MoruSpacing.xs),
                    Row(
                      children: [
                        if (quote.attribution.isNotEmpty)
                          Expanded(
                            child: Text(
                              '— ${quote.attribution}',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: theme.textTheme.labelSmall?.copyWith(
                                color: theme.colorScheme.onSurfaceVariant,
                              ),
                            ),
                          ),
                        if (quote.sourceUri case final sourceUri?) ...[
                          if (quote.attribution.isNotEmpty)
                            const SizedBox(width: MoruSpacing.xs),
                          Tooltip(
                            message:
                                quote.sourceTitle ??
                                (isEnglish ? 'Quote source' : 'Sumber kutipan'),
                            child: InkWell(
                              onTap: () => _openSource(sourceUri),
                              borderRadius: BorderRadius.circular(
                                MoruRadius.control,
                              ),
                              child: Padding(
                                padding: const EdgeInsets.all(MoruSpacing.xs),
                                child: Text(
                                  isEnglish ? 'Source' : 'Sumber',
                                  style: theme.textTheme.labelSmall?.copyWith(
                                    color: theme.colorScheme.primary,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ],
                ],
              ),
            ),
            Positioned(
              left: 22,
              bottom: -4,
              child: Transform.rotate(
                angle: math.pi / 4,
                child: Container(
                  width: 10,
                  height: 10,
                  decoration: BoxDecoration(
                    color: theme.colorScheme.surface,
                    border: Border.all(color: theme.colorScheme.outlineVariant),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
