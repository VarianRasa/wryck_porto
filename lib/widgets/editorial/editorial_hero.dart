import 'dart:math' as math;
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../models/portfolio_models.dart';
import '../../theme/editorial_theme.dart';
import '../motion.dart';
import 'portrait_renderer.dart';

class PortraitSettingsControls extends StatelessWidget {
  const PortraitSettingsControls({
    super.key,
    required this.language,
    required this.settings,
    required this.onChanged,
    required this.reduceMotion,
  });

  final PortfolioLanguage language;
  final PortraitSettings settings;
  final ValueChanged<PortraitSettings> onChanged;
  final bool reduceMotion;

  @override
  Widget build(BuildContext context) {
    final en = language == PortfolioLanguage.en;
    Widget toggle({
      required Key key,
      required String title,
      required String subtitle,
      required bool value,
      required bool enabled,
      required ValueChanged<bool> onChanged,
    }) => Material(
      key: key,
      color: Colors.transparent,
      child: InkWell(
        onTap: enabled ? () => onChanged(!value) : null,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 56),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [Text(title), Text(subtitle)],
                  ),
                ),
                Switch(value: value, onChanged: enabled ? onChanged : null),
              ],
            ),
          ),
        ),
      ),
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        toggle(
          key: const ValueKey('editorial-setting-toga'),
          title: settings.togaPinned
              ? (en ? 'Toga pinned' : 'Toga dikunci')
              : (en ? 'Show toga' : 'Tampilkan toga'),
          subtitle: en
              ? 'Pin the edited graduation portrait.'
              : 'Kunci portrait toga hasil edit.',
          value: settings.togaPinned,
          enabled: true,
          onChanged: (value) => onChanged(settings.copyWith(togaPinned: value)),
        ),
        toggle(
          key: const ValueKey('editorial-setting-motion'),
          title: en ? 'Portrait motion' : 'Gerak portrait',
          subtitle: reduceMotion
              ? (en
                    ? 'Disabled by reduced motion'
                    : 'Nonaktif karena reduced motion')
              : settings.motionEnabled
              ? (en ? 'Motion on' : 'Gerak aktif')
              : (en ? 'Motion off' : 'Gerak mati'),
          value: settings.motionEnabled && !reduceMotion,
          enabled: !reduceMotion,
          onChanged: (value) => onChanged(
            settings.copyWith(
              motionEnabled: value,
              liquidEnabled: value ? settings.liquidEnabled : false,
            ),
          ),
        ),
        toggle(
          key: const ValueKey('editorial-setting-liquid'),
          title: en ? 'Liquid effect' : 'Efek liquid',
          subtitle: settings.liquidEnabled
              ? (en ? 'Liquid on' : 'Liquid aktif')
              : (en ? 'Liquid off' : 'Liquid mati'),
          value:
              settings.liquidEnabled && settings.motionEnabled && !reduceMotion,
          enabled: !reduceMotion && settings.motionEnabled,
          onChanged: (value) =>
              onChanged(settings.copyWith(liquidEnabled: value)),
        ),
      ],
    );
  }
}

class PortraitSettingsDock extends StatelessWidget {
  const PortraitSettingsDock({
    super.key,
    required this.language,
    required this.settings,
    required this.onChanged,
    required this.reduceMotion,
  });

  final PortfolioLanguage language;
  final PortraitSettings settings;
  final ValueChanged<PortraitSettings> onChanged;
  final bool reduceMotion;

  @override
  Widget build(BuildContext context) {
    final en = language == PortfolioLanguage.en;
    final motionAvailable = !reduceMotion;
    final compact = MediaQuery.sizeOf(context).width < 560;
    String label(String short, String full) => compact ? short : full;

    return Wrap(
      alignment: WrapAlignment.end,
      spacing: 8,
      runSpacing: 8,
      children: [
        _EditorialActionButton(
          key: const ValueKey('hero-setting-toga'),
          label: settings.togaPinned
              ? label(
                  en ? 'Toga on' : 'Toga aktif',
                  en ? 'Toga pinned' : 'Toga aktif',
                )
              : label(
                  en ? 'Toga' : 'Toga',
                  en ? 'Show toga' : 'Tampilkan toga',
                ),
          selected: settings.togaPinned,
          enabled: true,
          onPressed: () =>
              onChanged(settings.copyWith(togaPinned: !settings.togaPinned)),
        ),
        _EditorialActionButton(
          key: const ValueKey('hero-setting-motion'),
          label: reduceMotion
              ? (en ? 'Reduced motion' : 'Gerak minim')
              : label(
                  settings.motionEnabled
                      ? (en ? 'Motion' : 'Gerak')
                      : (en ? 'Motion off' : 'Gerak mati'),
                  settings.motionEnabled
                      ? (en ? 'Motion on' : 'Gerak aktif')
                      : (en ? 'Motion off' : 'Gerak mati'),
                ),
          selected: settings.motionEnabled && motionAvailable,
          enabled: motionAvailable,
          onPressed: motionAvailable
              ? () => onChanged(
                  settings.copyWith(
                    motionEnabled: !settings.motionEnabled,
                    liquidEnabled: settings.motionEnabled
                        ? false
                        : settings.liquidEnabled,
                  ),
                )
              : null,
        ),
        _EditorialActionButton(
          key: const ValueKey('hero-setting-liquid'),
          label: label(
            settings.liquidEnabled && settings.motionEnabled
                ? (en ? 'Liquid' : 'Liquid aktif')
                : (en ? 'Liquid off' : 'Liquid mati'),
            settings.liquidEnabled && settings.motionEnabled
                ? (en ? 'Liquid on' : 'Liquid aktif')
                : (en ? 'Liquid off' : 'Liquid mati'),
          ),
          selected: settings.liquidEnabled && settings.motionEnabled,
          enabled: motionAvailable && settings.motionEnabled,
          onPressed: motionAvailable && settings.motionEnabled
              ? () => onChanged(
                  settings.copyWith(liquidEnabled: !settings.liquidEnabled),
                )
              : null,
        ),
      ],
    );
  }
}

class _EditorialActionFrame extends CustomPainter {
  const _EditorialActionFrame({required this.color});

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;
    final cut = math.min(14.0, size.width * .2);
    final path = Path()
      ..moveTo(0, 1)
      ..lineTo(size.width - cut, 1)
      ..lineTo(size.width - 1, cut)
      ..lineTo(size.width - 1, size.height - 1)
      ..lineTo(1, size.height - 1)
      ..close();
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant _EditorialActionFrame oldDelegate) =>
      oldDelegate.color != color;
}

class _EditorialActionButton extends StatelessWidget {
  const _EditorialActionButton({
    super.key,
    required this.label,
    required this.selected,
    required this.enabled,
    required this.onPressed,
  });
  final String label;
  final bool selected;
  final bool enabled;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).extension<EditorialStyle>()!;
    return Semantics(
      button: true,
      toggled: selected,
      enabled: enabled,
      child: MouseRegion(
        cursor: enabled ? SystemMouseCursors.click : MouseCursor.defer,
        child: Material(
          color: selected ? colors.lime : colors.paper.withValues(alpha: .88),
          child: InkWell(
            onTap: onPressed,
            child: CustomPaint(
              foregroundPainter: _EditorialActionFrame(color: colors.muted),
              child: ConstrainedBox(
                constraints: const BoxConstraints(minHeight: 44),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 10,
                  ),
                  child: Text(
                    label,
                    style: TextStyle(
                      fontFamily: 'Mona Sans',
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      letterSpacing: .4,
                      color: colors.ink,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

@immutable
class PortraitSettings {
  const PortraitSettings({
    this.togaPinned = false,
    this.motionEnabled = true,
    this.liquidEnabled = true,
  });

  final bool togaPinned;
  final bool motionEnabled;
  final bool liquidEnabled;

  PortraitSettings copyWith({
    bool? togaPinned,
    bool? motionEnabled,
    bool? liquidEnabled,
  }) => PortraitSettings(
    togaPinned: togaPinned ?? this.togaPinned,
    motionEnabled: motionEnabled ?? this.motionEnabled,
    liquidEnabled: liquidEnabled ?? this.liquidEnabled,
  );
}

class EditorialHero extends StatefulWidget {
  const EditorialHero({
    super.key,
    required this.language,
    required this.brightness,
    required this.active,
    this.settings,
    this.onSettingsChanged,
    this.overlay,
    this.stageHeightOverride,
    this.portraitScale = 1,
    this.backgroundOverlay,
  });
  final PortfolioLanguage language;
  final Brightness brightness;
  final bool active;
  final PortraitSettings? settings;
  final ValueChanged<PortraitSettings>? onSettingsChanged;
  final Widget? overlay;
  final double? stageHeightOverride;
  final double portraitScale;
  final Widget? backgroundOverlay;
  @override
  State<EditorialHero> createState() => _EditorialHeroState();
}

class _EditorialHeroState extends State<EditorialHero> {
  PortraitSettings _localSettings = const PortraitSettings();
  bool _hovered = false;
  bool _keyboardFocused = false;
  bool _ready = false, _failed = false;
  Offset _pose = Offset.zero;
  Offset _liquidPointer = Offset.zero;
  int _retry = 0;
  bool get _en => widget.language == PortfolioLanguage.en;
  PortraitSettings get settings => widget.settings ?? _localSettings;

  bool get _toga => settings.togaPinned || (_hovered && settings.motionEnabled);

  @override
  void didUpdateWidget(covariant EditorialHero oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.settings?.motionEnabled != settings.motionEnabled &&
        !settings.motionEnabled) {
      _hovered = false;
      _pose = Offset.zero;
    }
  }

  void updateSettings(PortraitSettings next) {
    if (widget.settings == null) {
      setState(() => _localSettings = next);
    } else {
      widget.onSettingsChanged?.call(next);
    }
  }

  void pinOutfit() =>
      updateSettings(settings.copyWith(togaPinned: !settings.togaPinned));

  KeyEventResult _key(FocusNode node, KeyEvent event) {
    if (event is! KeyDownEvent) return KeyEventResult.ignored;
    final key = event.logicalKey;
    if (key == LogicalKeyboardKey.escape) {
      updateSettings(settings.copyWith(togaPinned: false));
      setState(() {
        _hovered = false;
        _pose = Offset.zero;
      });
    } else if (key == LogicalKeyboardKey.keyG) {
      pinOutfit();
    } else if (key == LogicalKeyboardKey.home) {
      setState(() => _pose = Offset.zero);
    } else if ({
      LogicalKeyboardKey.arrowLeft,
      LogicalKeyboardKey.arrowRight,
      LogicalKeyboardKey.arrowUp,
      LogicalKeyboardKey.arrowDown,
    }.contains(key)) {
      setState(
        () => _pose = Offset(
          (_pose.dx +
                  (key == LogicalKeyboardKey.arrowLeft
                      ? -.25
                      : key == LogicalKeyboardKey.arrowRight
                      ? .25
                      : 0))
              .clamp(-1, 1),
          (_pose.dy +
                  (key == LogicalKeyboardKey.arrowUp
                      ? -.25
                      : key == LogicalKeyboardKey.arrowDown
                      ? .25
                      : 0))
              .clamp(-1, 1),
        ),
      );
    } else {
      return KeyEventResult.ignored;
    }
    return KeyEventResult.handled;
  }

  @override
  Widget build(BuildContext context) {
    final reduce = reducedMotion(context);
    final motion = settings.motionEnabled;
    final liquid = settings.liquidEnabled;
    final static = reduce || !motion || !_ready || _failed;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        LayoutBuilder(
          builder: (context, constraints) {
            final width = constraints.maxWidth;
            final media = MediaQuery.of(context);
            final viewportHeight =
                media.size.height - media.padding.top - media.padding.bottom;
            final stageHeight =
                widget.stageHeightOverride ??
                (media.size.width < 560
                    ? math.max(660.0, viewportHeight - 68)
                    : math.max(460.0, viewportHeight - 68));
            final portraitWidth =
                math.min(stageHeight * .75, math.max(width - 48, 0.0)) *
                widget.portraitScale;
            final portraitHeight = portraitWidth * 4 / 3;
            final centerOnWideDesktop = media.size.width >= 1080;
            final portraitLeft = centerOnWideDesktop
                ? (width - portraitWidth) / 2
                : width - portraitWidth;
            final rect = Rect.fromLTWH(
              portraitLeft,
              stageHeight - portraitHeight,
              portraitWidth,
              portraitHeight,
            );
            return Semantics(
              container: true,
              label: _en
                  ? 'Muhammad Varian Warrick. ${_toga ? "AI-edited graduation portrait" : "Suit portrait"}. Focus portrait; use arrow keys to move, G to toggle graduation outfit, Home to reset, Escape to clear.'
                  : 'Muhammad Varian Warrick. ${_toga ? "Portrait toga hasil edit AI" : "Portrait mengenakan jas"}. Fokuskan portrait; gunakan tombol panah untuk menggerakkan, G untuk mengganti toga, Home untuk reset, Escape untuk kembali.',
              child: Focus(
                autofocus: false,
                onFocusChange: (focused) {
                  if (_keyboardFocused != focused) {
                    setState(() => _keyboardFocused = focused);
                  }
                },
                onKeyEvent: _key,
                child: MouseRegion(
                  onHover: (event) {
                    if (event.kind != PointerDeviceKind.mouse ||
                        reduce ||
                        !settings.motionEnabled) {
                      return;
                    }
                    final p = event.localPosition;
                    final insidePortrait = rect.contains(p);
                    final relative = Offset(
                      (p.dx - rect.left) / rect.width,
                      (p.dy - rect.top) / rect.height,
                    );
                    setState(() {
                      _hovered = insidePortrait && !settings.togaPinned;
                      _pose = Offset(
                        ((relative.dx * 2) - 1).clamp(-1, 1),
                        ((relative.dy * 2) - 1).clamp(-1, 1),
                      );
                      _liquidPointer = Offset(
                        (p.dx / width).clamp(0, 1),
                        (1 - p.dy / stageHeight).clamp(0, 1),
                      );
                    });
                  },
                  onExit: (_) {
                    setState(() {
                      _hovered = false;
                      _pose = Offset.zero;
                      _liquidPointer = Offset.zero;
                    });
                  },
                  child: Listener(
                    onPointerMove: (event) {
                      if (event.kind != PointerDeviceKind.touch ||
                          reduce ||
                          !settings.motionEnabled) {
                        return;
                      }
                      final p = event.localPosition;
                      setState(() {
                        _pose = Offset(
                          (((p.dx - rect.left) / rect.width * 2) - 1).clamp(
                            -1,
                            1,
                          ),
                          (((p.dy - rect.top) / rect.height * 2) - 1).clamp(
                            -1,
                            1,
                          ),
                        );
                        _liquidPointer = Offset(
                          (p.dx / width).clamp(0, 1),
                          (1 - p.dy / stageHeight).clamp(0, 1),
                        );
                      });
                    },
                    onPointerUp: (event) {
                      if (event.kind == PointerDeviceKind.touch) {
                        setState(() {
                          _pose = Offset.zero;
                          _liquidPointer = Offset.zero;
                        });
                      }
                    },
                    onPointerCancel: (event) {
                      if (event.kind == PointerDeviceKind.touch) {
                        setState(() {
                          _pose = Offset.zero;
                          _liquidPointer = Offset.zero;
                        });
                      }
                    },
                    child: SizedBox(
                      key: const ValueKey('portrait-stage'),
                      height: stageHeight,
                      child: ClipRect(
                        child: Stack(
                          clipBehavior: Clip.hardEdge,
                          children: [
                            if (widget.backgroundOverlay != null)
                              Positioned.fill(
                                child: IgnorePointer(
                                  child: widget.backgroundOverlay!,
                                ),
                              ),
                            Positioned.fromRect(
                              rect: rect,
                              child: ExcludeSemantics(
                                child: Image.asset(
                                  _toga
                                      ? 'assets/redesign/editorial_teal/depth-study/toga-v4/portrait-toga.png'
                                      : 'assets/redesign/editorial_teal/portraits/portrait-color.png',
                                  key: const ValueKey('portrait-static-image'),
                                  opacity: AlwaysStoppedAnimation(
                                    static ? 1 : 0,
                                  ),
                                  fit: BoxFit.contain,
                                  errorBuilder: (_, _, _) => Center(
                                    child: TextButton(
                                      onPressed: () => setState(() {
                                        _retry++;
                                        _failed = false;
                                      }),
                                      child: Text(
                                        _en
                                            ? 'Retry portrait'
                                            : 'Coba muat portrait',
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                            if (!reduce && motion && !_failed)
                              Positioned.fill(
                                child: IgnorePointer(
                                  child: PortraitRenderer(
                                    key: ValueKey(_retry),
                                    state: PortraitRenderState(
                                      active: widget.active,
                                      motion: motion,
                                      reducedMotion: reduce,
                                      toga: _toga,
                                      dark:
                                          widget.brightness == Brightness.dark,
                                      backgroundColor: Theme.of(
                                        context,
                                      ).colorScheme.surface,
                                      pose: _pose,
                                      liquid: liquid,
                                      liquidPointer: _liquidPointer,
                                      portraitLeft: rect.left,
                                      portraitWidth: rect.width,
                                    ),
                                    onReady: (ready) {
                                      if (mounted && _ready != ready) {
                                        setState(() => _ready = ready);
                                      }
                                    },
                                    onFailure: () {
                                      if (mounted) {
                                        setState(() {
                                          _failed = true;
                                          _ready = false;
                                        });
                                      }
                                    },
                                  ),
                                ),
                              ),
                            if (widget.overlay != null)
                              Positioned(
                                left: 0,
                                top: 0,
                                right: 0,
                                bottom: 0,
                                child: widget.overlay!,
                              ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ],
    );
  }
}
