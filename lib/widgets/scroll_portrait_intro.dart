import 'dart:math' as math;
import 'package:flutter/foundation.dart';

import 'package:flutter/material.dart';

import '../theme/moru_tokens.dart';

/// Keeps the opening profile line drawing pinned while it travels into the hero.
class ScrollPortraitIntro extends StatelessWidget {
  const ScrollPortraitIntro({
    super.key,
    required this.scrollOffset,
    required this.viewportHeight,
    required this.heroPortraitKey,
  });

  final ValueListenable<double> scrollOffset;
  final double viewportHeight;
  final GlobalKey heroPortraitKey;

  static const lineArtAsset = 'assets/images/profile_line_art.png';
  static const portraitAsset = 'assets/images/profile_portrait.png';

  @override
  Widget build(BuildContext context) {
    if (MediaQuery.disableAnimationsOf(context)) {
      return const SizedBox.shrink();
    }

    return Positioned.fill(
      child: IgnorePointer(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final viewport = Size(constraints.maxWidth, constraints.maxHeight);
            final overlayRenderObject = context.findRenderObject();
            final heroRenderObject = heroPortraitKey.currentContext
                ?.findRenderObject();
            final heroRect =
                overlayRenderObject is RenderBox &&
                    heroRenderObject is RenderBox &&
                    overlayRenderObject.hasSize &&
                    heroRenderObject.hasSize
                ? (overlayRenderObject.globalToLocal(
                        heroRenderObject.localToGlobal(Offset.zero),
                      ) &
                      heroRenderObject.size)
                : null;
            final effectiveViewportHeight = math.min(
              viewportHeight,
              viewport.height,
            );
            final theme = Theme.of(context);
            final colors = MoruTokens.colorsFor(theme.brightness);
            return ValueListenableBuilder<double>(
              valueListenable: scrollOffset,
              builder: (context, offset, _) {
                final progress = (offset / (effectiveViewportHeight * 1.12))
                    .clamp(0.0, 1.0);
                final travel = MoruMotion.standard.transform(
                  (progress / 0.68).clamp(0.0, 1.0),
                );
                final pageWidth = math.min(
                  viewport.width,
                  MoruBreakpoint.containerMax,
                );
                final innerWidth = pageWidth;
                final isNarrow = innerWidth < MoruBreakpoint.medium;
                final horizontalInset = isNarrow
                    ? MoruSpacing.lg
                    : MoruSpacing.xxl;
                final horizontalPadding = horizontalInset * 2;
                final contentWidth = (innerWidth - horizontalPadding).clamp(
                  0.0,
                  MoruBreakpoint.readingMax,
                );
                final contentLeft =
                    (viewport.width - pageWidth) / 2 +
                    horizontalInset +
                    (innerWidth - horizontalPadding - contentWidth) / 2;
                final isWideHero = contentWidth >= MoruBreakpoint.expanded;
                final targetWidth = isWideHero
                    ? 360.0
                    : math.min(340.0, contentWidth * 0.88);
                final openingWidth = math.min(
                  viewport.width * 0.86,
                  viewport.height * 0.62,
                );
                final width = _mix(openingWidth, targetWidth, travel);
                final height = width * 1.25;
                final openingCenter = Offset(
                  viewport.width / 2,
                  viewport.height * 0.48,
                );
                final targetLeft =
                    contentLeft +
                    (isWideHero
                        ? contentWidth - targetWidth
                        : (contentWidth - targetWidth) / 2);
                final heroCenter =
                    heroRect?.center ??
                    Offset(
                      targetLeft + targetWidth / 2,
                      viewport.height * 0.12 + height / 2,
                    );
                final finalWidth = heroRect?.width ?? targetWidth;
                final center = Offset.lerp(openingCenter, heroCenter, travel)!;
                final lineArtOpacity =
                    1 -
                    MoruMotion.standard.transform(
                      ((progress - 0.28) / 0.4).clamp(0.0, 1.0),
                    );
                final handoffProgress = MoruMotion.standard.transform(
                  ((progress - 0.72) / 0.25).clamp(0.0, 1.0),
                );
                final handoffCenter = Offset.lerp(
                  center,
                  heroCenter,
                  handoffProgress,
                )!;
                final handoffWidth = _mix(width, finalWidth, handoffProgress);
                final fadeOut = 1 - handoffProgress;

                return Opacity(
                  key: const ValueKey('scroll-portrait-intro'),
                  opacity: fadeOut,
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      DecoratedBox(
                        decoration: BoxDecoration(
                          gradient: RadialGradient(
                            center: Alignment(
                              ((center.dx / viewport.width) * 2 - 1).clamp(
                                -1.0,
                                1.0,
                              ),
                              ((center.dy / viewport.height) * 2 - 1).clamp(
                                -1.0,
                                1.0,
                              ),
                            ),
                            radius: 0.86,
                            colors: [
                              colors.surface.withValues(
                                alpha: 0.72 * (1 - progress),
                              ),
                              theme.scaffoldBackgroundColor.withValues(
                                alpha: 0,
                              ),
                            ],
                          ),
                        ),
                      ),
                      Positioned(
                        left: handoffCenter.dx - handoffWidth / 2,
                        top: handoffCenter.dy - handoffWidth * 1.25 / 2,
                        width: handoffWidth,
                        height: handoffWidth * 1.25,
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            color: theme.scaffoldBackgroundColor,
                            borderRadius: BorderRadius.circular(
                              MoruRadius.feature,
                            ),
                            border: Border.all(color: colors.rim),
                            boxShadow: [
                              BoxShadow(
                                color: colors.shadowShade.withValues(
                                  alpha: 0.12 * (1 - progress),
                                ),
                                blurRadius: 20,
                                offset: const Offset(0, 8),
                              ),
                            ],
                          ),
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(
                              MoruRadius.feature,
                            ),
                            child: Stack(
                              fit: StackFit.expand,
                              children: [
                                Opacity(
                                  key: const ValueKey('line-art-opacity'),
                                  opacity: lineArtOpacity,
                                  child: Padding(
                                    padding: EdgeInsets.all(MoruSpacing.md),
                                    child: ColorFiltered(
                                      colorFilter: ColorFilter.mode(
                                        theme.colorScheme.onSurface,
                                        BlendMode.srcIn,
                                      ),
                                      child: Image.asset(
                                        lineArtAsset,
                                        key: const ValueKey('profile-line-art'),
                                        fit: BoxFit.cover,
                                        alignment: const Alignment(0, -0.12),
                                      ),
                                    ),
                                  ),
                                ),
                                Opacity(
                                  key: const ValueKey('original-photo-opacity'),
                                  opacity: 1 - fadeOut,
                                  child: Image.asset(
                                    portraitAsset,
                                    key: const ValueKey(
                                      'profile-original-reveal',
                                    ),
                                    fit: BoxFit.cover,
                                    alignment: const Alignment(0, -0.12),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              },
            );
          },
        ),
      ),
    );
  }

  static double _mix(double start, double end, double progress) =>
      start + (end - start) * progress;
}
