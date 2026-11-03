import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../motion.dart';

/// Adds a low-contrast, theme-colored liquid contour behind a page surface.
///
/// Pass one shared [phase] when several surfaces belong to the same page.
/// Standalone editorial routes animate locally on web and stop for reduced
/// motion, inactive routes, and backgrounded tabs.
class EditorialLiquidSurface extends StatefulWidget {
  const EditorialLiquidSurface({
    super.key,
    required this.backgroundColor,
    required this.liquidColor,
    required this.child,
    this.phase,
    this.animate = true,
  });

  final Color backgroundColor;
  final Color liquidColor;
  final Widget child;
  final Animation<double>? phase;
  final bool animate;

  @override
  State<EditorialLiquidSurface> createState() => _EditorialLiquidSurfaceState();
}

class _EditorialLiquidSurfaceState extends State<EditorialLiquidSurface>
    with SingleTickerProviderStateMixin, WidgetsBindingObserver {
  AnimationController? _controller;
  bool _reduceMotion = false;
  bool _tickerEnabled = true;
  bool _appResumed = true;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _createControllerIfNeeded();
  }

  void _createControllerIfNeeded() {
    if (widget.phase == null && widget.animate && kIsWeb) {
      _controller ??= AnimationController(
        vsync: this,
        duration: const Duration(seconds: 34),
      );
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _reduceMotion = reducedMotion(context);
    _tickerEnabled = TickerMode.valuesOf(context).enabled;
    _syncController();
  }

  @override
  void didUpdateWidget(covariant EditorialLiquidSurface oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.phase != widget.phase ||
        oldWidget.animate != widget.animate) {
      if (widget.phase != null || !widget.animate) {
        _controller?.dispose();
        _controller = null;
      } else {
        _createControllerIfNeeded();
      }
      _syncController();
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    _appResumed = state == AppLifecycleState.resumed;
    _syncController();
  }

  void _syncController() {
    final controller = _controller;
    if (controller == null) return;
    final shouldAnimate =
        !_reduceMotion && _tickerEnabled && _appResumed && widget.animate;
    if (shouldAnimate && !controller.isAnimating) {
      controller.repeat();
    } else if (!shouldAnimate && controller.isAnimating) {
      controller.stop();
      controller.value = 0;
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final animationAllowed = widget.animate && !reducedMotion(context);
    final phase = animationAllowed ? widget.phase ?? _controller : null;
    return ColoredBox(
      color: widget.backgroundColor,
      child: RepaintBoundary(
        child: CustomPaint(
          painter: _LiquidContourPainter(
            color: widget.liquidColor,
            phase: phase,
          ),
          child: widget.child,
        ),
      ),
    );
  }
}

class _LiquidContourPainter extends CustomPainter {
  _LiquidContourPainter({required this.color, required this.phase})
    : super(repaint: phase);

  final Color color;
  final Animation<double>? phase;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    final time = (phase?.value ?? 0) * math.pi * 2;
    final amplitude = (size.height * .045).clamp(10.0, 38.0).toDouble();
    final stroke = Paint()
      ..color = color.withValues(alpha: .13)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.7;

    for (var row = 0; row < 7; row++) {
      final baseY = size.height * (row + .5) / 7;
      var x = -size.width * .08;
      var y = baseY + math.sin(time + row * .83) * amplitude;
      final path = Path()..moveTo(x, y);
      for (var segment = 0; segment < 4; segment++) {
        final segmentWidth = size.width * .29;
        final nextX = x + segmentWidth;
        final nextY =
            baseY +
            math.sin(time + row * .83 + (segment + 1) * .92) * amplitude;
        final bend = math.sin(time * .7 + row + segment * 1.4) * amplitude;
        path.cubicTo(
          x + segmentWidth * .34,
          y + bend,
          x + segmentWidth * .68,
          nextY - bend,
          nextX,
          nextY,
        );
        x = nextX;
        y = nextY;
      }
      canvas.drawPath(path, stroke);
    }
  }

  @override
  bool shouldRepaint(covariant _LiquidContourPainter oldDelegate) =>
      oldDelegate.color != color || oldDelegate.phase != phase;
}
