import 'dart:js_interop';
import 'package:flutter/material.dart';
import 'package:web/web.dart' as web;
import 'portrait_renderer.dart';

@JS('WryckPortrait.create')
external _PortraitHandle _create(web.HTMLElement element, JSObject options);

extension type _PortraitHandle(JSObject _) implements JSObject {
  external void update(JSObject state);
  external void dispose();
}

Widget buildPortraitRenderer({
  required PortraitRenderState state,
  required ValueChanged<bool> onReady,
  required VoidCallback onFailure,
}) => _WebPortrait(state: state, onReady: onReady, onFailure: onFailure);

class _WebPortrait extends StatefulWidget {
  const _WebPortrait({
    required this.state,
    required this.onReady,
    required this.onFailure,
  });
  final PortraitRenderState state;
  final ValueChanged<bool> onReady;
  final VoidCallback onFailure;
  @override
  State<_WebPortrait> createState() => _WebPortraitState();
}

class _WebPortraitState extends State<_WebPortrait> {
  _PortraitHandle? _handle;
  bool _disposed = false;

  JSObject get _state =>
      {
            'active': widget.state.active,
            'motion': widget.state.motion,
            'reducedMotion': widget.state.reducedMotion,
            'toga': widget.state.toga,
            'dark': widget.state.dark,
            'backgroundColor': widget.state.backgroundColor.toARGB32(),
            'liquid': widget.state.liquid,
            'x': widget.state.pose.dx,
            'y': widget.state.pose.dy,
            'liquidX': widget.state.liquidPointer.dx,
            'liquidY': widget.state.liquidPointer.dy,
            'portraitLeft': widget.state.portraitLeft,
            'portraitWidth': widget.state.portraitWidth,
          }.jsify()!
          as JSObject;

  void _notify(bool ready) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || _disposed) return;
      if (ready) {
        widget.onReady(true);
      } else {
        widget.onFailure();
      }
    });
    WidgetsBinding.instance.ensureVisualUpdate();
  }

  @override
  void didUpdateWidget(covariant _WebPortrait oldWidget) {
    super.didUpdateWidget(oldWidget);
    _handle?.update(_state);
  }

  @override
  void dispose() {
    _disposed = true;
    _handle?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => HtmlElementView.fromTagName(
    tagName: 'div',
    onElementCreated: (element) {
      if (_disposed) return;
      final host = element as web.HTMLElement;
      host.setAttribute('aria-hidden', 'true');
      host.style
        ..width = '100%'
        ..height = '100%'
        ..pointerEvents = 'none';
      try {
        _handle = _create(
          host,
          {
                'ready': (() => _notify(true)).toJS,
                'failure': (() => _notify(false)).toJS,
              }.jsify()!
              as JSObject,
        );
        _handle!.update(_state);
      } catch (_) {
        _notify(false);
      }
    },
  );
}
