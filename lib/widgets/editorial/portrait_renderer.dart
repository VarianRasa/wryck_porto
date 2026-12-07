import 'package:flutter/material.dart';
import 'portrait_renderer_stub.dart'
    if (dart.library.js_interop) 'portrait_renderer_web.dart'
    as platform;

@immutable
class PortraitRenderState {
  const PortraitRenderState({
    required this.active,
    required this.motion,
    required this.reducedMotion,
    required this.toga,
    required this.dark,
    this.backgroundColor = const Color(0xfff4f4ed),
    this.liquid = true,
    this.pose = Offset.zero,
    this.portraitLeft = 0,
    this.portraitWidth,
    this.liquidPointer = Offset.zero,
  });
  final bool active, motion, reducedMotion, toga, dark, liquid;
  final Color backgroundColor;
  final Offset pose, liquidPointer;
  final double portraitLeft;
  final double? portraitWidth;
}

class PortraitRenderer extends StatelessWidget {
  const PortraitRenderer({
    super.key,
    required this.state,
    required this.onReady,
    required this.onFailure,
  });
  final PortraitRenderState state;
  final ValueChanged<bool> onReady;
  final VoidCallback onFailure;

  @override
  Widget build(BuildContext context) => platform.buildPortraitRenderer(
    state: state,
    onReady: onReady,
    onFailure: onFailure,
  );
}
