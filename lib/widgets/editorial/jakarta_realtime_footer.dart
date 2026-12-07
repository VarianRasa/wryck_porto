import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';

import '../../theme/quiet_editorial_theme.dart';

bool get _isAutomatedWidgetTest =>
    WidgetsBinding.instance.runtimeType.toString().contains('Test');

class JakartaRealtimeFooter extends StatefulWidget {
  const JakartaRealtimeFooter({
    super.key,
    required this.isEnglish,
    this.showDoodle = false,
  });

  final bool isEnglish;
  final bool showDoodle;

  @override
  State<JakartaRealtimeFooter> createState() => _JakartaRealtimeFooterState();
}

class _JakartaRealtimeFooterState extends State<JakartaRealtimeFooter> {
  late DateTime _jakartaTime;
  Timer? _minuteTimer;

  @override
  void initState() {
    super.initState();
    _jakartaTime = _currentJakartaTime();
    _minuteTimer = Timer.periodic(const Duration(minutes: 1), (_) {
      if (!mounted) return;
      setState(() => _jakartaTime = _currentJakartaTime());
    });
  }

  DateTime _currentJakartaTime() =>
      DateTime.now().toUtc().add(const Duration(hours: 7));

  String get _timeLabel {
    final minute = _jakartaTime.minute.toString().padLeft(2, '0');
    if (widget.isEnglish) {
      final hour = _jakartaTime.hour % 12 == 0 ? 12 : _jakartaTime.hour % 12;
      final period = _jakartaTime.hour < 12 ? 'am' : 'pm';
      return '$hour:$minute $period in Jakarta, Indonesia';
    }
    final hour = _jakartaTime.hour.toString().padLeft(2, '0');
    return '$hour:$minute WIB · Jakarta, Indonesia';
  }

  @override
  void dispose() {
    _minuteTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final tokens = QuietEditorialTokens.of(context);
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 48,
          child: Divider(height: 1, color: tokens.borderSubtle),
        ),
        const SizedBox(height: 12),
        Semantics(
          label: widget.isEnglish
              ? 'Current time: $_timeLabel'
              : 'Waktu saat ini: $_timeLabel',
          child: ExcludeSemantics(
            child: Wrap(
              spacing: 8,
              runSpacing: 4,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Text(
                  _timeLabel,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: tokens.textMuted,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
                if (widget.showDoodle) WarrickDoodle(isEnglish: widget.isEnglish),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class HairlineDoodleWalker extends StatefulWidget {
  const HairlineDoodleWalker({
    super.key,
    required this.isEnglish,
    this.continuousWalk,
  });

  final bool isEnglish;
  final bool? continuousWalk;

  @override
  State<HairlineDoodleWalker> createState() => _HairlineDoodleWalkerState();
}

class _HairlineDoodleWalkerState extends State<HairlineDoodleWalker>
    with SingleTickerProviderStateMixin {
  static const _doodleWidth = 32.0;
  static const _passSeconds = 14.0;
  static const _cycleSeconds = _passSeconds * 2.0;
  static const _stridesPerSecond = 26.0 / _passSeconds;

  late final Ticker _ticker = createTicker(_handleTick);
  final ValueNotifier<Duration> _walkTime = ValueNotifier(Duration.zero);
  Duration _lastTick = Duration.zero;

  bool? _reduceMotion;
  bool? _continuous;
  bool _paused = false;

  bool get _isContinuous => widget.continuousWalk ?? !_isAutomatedWidgetTest;

  bool get _shouldWalk =>
      !(MediaQuery.maybeDisableAnimationsOf(context) ?? false) &&
      _isContinuous &&
      !_paused;

  void _handleTick(Duration elapsed) {
    final delta = elapsed - _lastTick;
    _lastTick = elapsed;
    if (delta > Duration.zero && _shouldWalk) {
      _walkTime.value += delta;
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _syncAnimation();
  }

  @override
  void didUpdateWidget(covariant HairlineDoodleWalker oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.continuousWalk != widget.continuousWalk) {
      _syncAnimation();
    }
  }

  void _syncAnimation() {
    final reduced = MediaQuery.disableAnimationsOf(context);
    final continuous = _isContinuous;
    if (_reduceMotion == reduced && _continuous == continuous) return;
    _reduceMotion = reduced;
    _continuous = continuous;
    _updateTickerState();
  }

  void _updateTickerState() {
    final shouldTick = !(_reduceMotion ?? false) && _isContinuous && !_paused;
    if (shouldTick && !_ticker.isActive) {
      _lastTick = Duration.zero;
      _ticker.start();
    } else if (!shouldTick && _ticker.isActive) {
      _ticker.stop();
      _lastTick = Duration.zero;
    }
  }

  void _togglePause() {
    if (MediaQuery.disableAnimationsOf(context)) return;
    setState(() {
      _paused = !_paused;
      _updateTickerState();
    });
  }

  @override
  void dispose() {
    _ticker.dispose();
    _walkTime.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final tokens = QuietEditorialTokens.of(context);
    final reduced = MediaQuery.disableAnimationsOf(context);
    final activeWalk = _shouldWalk;

    return SizedBox(
      height: 32,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final maxTravel = math.max(0.0, constraints.maxWidth - _doodleWidth);
          return Stack(
            clipBehavior: Clip.none,
            children: [
              Align(
                alignment: Alignment.bottomCenter,
                child: Divider(height: 1, color: tokens.borderSubtle),
              ),
              ValueListenableBuilder<Duration>(
                valueListenable: _walkTime,
                builder: (context, walkTime, _) {
                  final seconds =
                      reduced ? 0.0 : walkTime.inMicroseconds / 1000000.0;
                  final phase = (seconds % _cycleSeconds) / _passSeconds;
                  final movingLeft = phase <= 1.0;
                  final raw = movingLeft ? phase : 2.0 - phase;
                  // Ease cleanly at both ends while pacing steps smoothly across.
                  final eased = Curves.easeInOutSine.transform(raw);
                  final left = maxTravel * (1.0 - eased);
                  final stride =
                      reduced || _paused ? 0.0 : seconds * _stridesPerSecond;
                  final bounce = reduced || _paused
                      ? 0.0
                      : -math.sin(stride * math.pi).abs() * 1.1;

                  return Positioned(
                    left: left,
                    bottom: 0,
                    child: GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: _togglePause,
                      child: MouseRegion(
                        cursor: SystemMouseCursors.click,
                        child: Transform.translate(
                          offset: Offset(0, bounce),
                          child: Transform.flip(
                            flipX: movingLeft && activeWalk,
                            child: WarrickDoodle(
                              key: const ValueKey('quiet-doodle-figure'),
                              isEnglish: widget.isEnglish,
                              externalPhase: stride,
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
        },
      ),
    );
  }
}

class WarrickDoodle extends StatefulWidget {
  const WarrickDoodle({
    super.key,
    required this.isEnglish,
    this.externalPhase,
  });

  final bool isEnglish;
  final double? externalPhase;

  @override
  State<WarrickDoodle> createState() => _WarrickDoodleState();
}

class _WarrickDoodleState extends State<WarrickDoodle>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1600),
  );
  bool? _reduceMotion;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    if (_reduceMotion == reduceMotion) return;
    _reduceMotion = reduceMotion;
    if (reduceMotion || widget.externalPhase != null) {
      _controller.stop();
    } else {
      _controller.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final tokens = QuietEditorialTokens.of(context);
    final reduced = MediaQuery.disableAnimationsOf(context);
    return Semantics(
      image: true,
      label: widget.isEnglish
          ? 'Small line-art illustration walking along the header divider'
          : 'Ilustrasi garis kecil berjalan di atas garis pemisah header',
      child: ExcludeSemantics(
        child: TickerMode(
          enabled: !reduced,
          child: AnimatedBuilder(
            animation: _controller,
            builder: (context, _) {
              final motion = reduced
                  ? 0.0
                  : (widget.externalPhase ?? _controller.value);
              return CustomPaint(
                size: const Size(32, 34),
                painter: _WarrickDoodlePainter(
                  progress: motion,
                  canvas: tokens.canvas,
                  line: tokens.textPrimary,
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}

class _WarrickDoodlePainter extends CustomPainter {
  const _WarrickDoodlePainter({
    required this.progress,
    required this.canvas,
    required this.line,
  });

  final double progress;
  final Color canvas;
  final Color line;

  @override
  void paint(Canvas canvasTarget, Size size) {
    final fill = Paint()
      ..style = PaintingStyle.fill
      ..color = canvas;
    final inkFill = Paint()
      ..style = PaintingStyle.fill
      ..color = line;
    final stroke = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.15
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..color = line;

    // Legs striding along the hairline divider (y = 34)
    final stride = math.sin(progress * math.pi * 2) * 3.2;
    canvasTarget.drawLine(
      const Offset(14.5, 25),
      Offset(14.5 - stride, 33.5),
      stroke,
    );
    canvasTarget.drawLine(
      const Offset(17.5, 25),
      Offset(17.5 + stride, 33.5),
      stroke,
    );

    // Coat / torso silhouette in fine editorial line-art
    final body = Path()
      ..moveTo(11.5, 16)
      ..quadraticBezierTo(16, 14.5, 20.5, 16)
      ..lineTo(21.5, 25.5)
      ..lineTo(10.5, 25.5)
      ..close();
    canvasTarget.drawPath(body, fill);
    canvasTarget.drawPath(body, stroke);

    // Subtle counter-swinging arm while walking
    final armSwing = math.sin(progress * math.pi * 2) * 0.28;
    canvasTarget.save();
    canvasTarget.translate(20.5, 17.5);
    canvasTarget.rotate(armSwing);
    canvasTarget.drawLine(Offset.zero, const Offset(4.5, 3.2), stroke);
    canvasTarget.restore();

    // Head
    canvasTarget.drawOval(const Rect.fromLTWH(11.5, 5.5, 9, 9.5), fill);
    canvasTarget.drawOval(const Rect.fromLTWH(11.5, 5.5, 9, 9.5), stroke);

    // Hair contour
    final hair = Path()
      ..moveTo(11.4, 9.5)
      ..cubicTo(11.2, 5.2, 14.2, 3.6, 16.5, 4.0)
      ..cubicTo(19.2, 4.1, 20.8, 6.2, 20.5, 9.2)
      ..quadraticBezierTo(18.0, 7.3, 15.8, 8.0)
      ..quadraticBezierTo(13.5, 7.6, 11.4, 9.5);
    canvasTarget.drawPath(hair, inkFill);

    // Occasional natural blink across the walk
    final blinkCycle = progress % 7.0;
    final blink = blinkCycle > 3.45 && blinkCycle < 3.62;
    if (blink) {
      canvasTarget.drawLine(
        const Offset(13.7, 10.4),
        const Offset(15.0, 10.4),
        stroke,
      );
      canvasTarget.drawLine(
        const Offset(17.1, 10.4),
        const Offset(18.4, 10.4),
        stroke,
      );
    } else {
      canvasTarget.drawCircle(const Offset(14.3, 10.4), 0.7, inkFill);
      canvasTarget.drawCircle(const Offset(17.7, 10.4), 0.7, inkFill);
    }
  }

  @override
  bool shouldRepaint(covariant _WarrickDoodlePainter oldDelegate) =>
      oldDelegate.progress != progress ||
      oldDelegate.canvas != canvas ||
      oldDelegate.line != line;
}
