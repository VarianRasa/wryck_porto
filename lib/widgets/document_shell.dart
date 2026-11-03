import 'package:flutter/material.dart';

import '../theme/editorial_theme.dart';
import '../theme/moru_tokens.dart';
import 'editorial/editorial_liquid_surface.dart';

class DocumentShell extends StatelessWidget {
  const DocumentShell({
    super.key,
    required this.child,
    this.sideNavigation,
    this.floatingSideNavigation,
    this.onDismissNavigation,
    this.scrollController,
    this.onScrollOffset,
    this.scrollIntroOverlay,
    this.scrollIntroFactor = 0,
    this.editorial = false,
    this.liquidColor,
  });

  final Widget child;
  final Widget? sideNavigation;
  final Widget? floatingSideNavigation;
  final VoidCallback? onDismissNavigation;
  final ScrollController? scrollController;
  final ValueChanged<double>? onScrollOffset;
  final Widget? scrollIntroOverlay;
  final double scrollIntroFactor;
  final bool editorial;
  final Color? liquidColor;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: Stack(
        fit: StackFit.expand,
        children: [
          if (editorial)
            EditorialLiquidSurface(
              backgroundColor: Theme.of(context).scaffoldBackgroundColor,
              liquidColor:
                  liquidColor ??
                  Theme.of(context).extension<EditorialStyle>()?.accent ??
                  Theme.of(context).colorScheme.primary,
              child: const SizedBox.expand(),
            ),
          LayoutBuilder(
            builder: (context, constraints) {
              final isDesktop = constraints.maxWidth >= MoruBreakpoint.wide;
              final isPanelOpen = sideNavigation != null;
              final panelWidth = constraints.maxWidth < MoruBreakpoint.medium
                  ? constraints.maxWidth
                  : (constraints.maxWidth * 0.9)
                        .clamp(0.0, isDesktop ? 420.0 : 460.0)
                        .toDouble();
              final reduceMotion = MediaQuery.disableAnimationsOf(context);
              final content = _PageContent(
                editorial: editorial,
                scrollController: scrollController,
                onScrollOffset: onScrollOffset,
                scrollIntroFactor: scrollIntroFactor,
                child: child,
              );
              final page = Center(
                child: ConstrainedBox(
                  key: const ValueKey('moru-outer-container'),
                  constraints: BoxConstraints(
                    maxWidth: editorial
                        ? double.infinity
                        : MoruBreakpoint.containerMax,
                  ),
                  child: content,
                ),
              );

              return Stack(
                fit: StackFit.expand,
                children: [
                  AnimatedPadding(
                    key: const ValueKey('panel-aware-page-padding'),
                    padding: EdgeInsets.only(
                      right:
                          constraints.maxWidth >= MoruBreakpoint.expanded &&
                              isPanelOpen
                          ? panelWidth
                          : 0,
                    ),
                    duration: reduceMotion ? Duration.zero : MoruMotion.base,
                    curve: MoruMotion.standard,
                    child: page,
                  ),
                  if (isPanelOpen)
                    Positioned.fill(
                      right: panelWidth,
                      child: GestureDetector(
                        onTap: onDismissNavigation,
                        behavior: HitTestBehavior.opaque,
                        child: const SizedBox.expand(),
                      ),
                    ),
                  ?scrollIntroOverlay,
                  if (floatingSideNavigation != null)
                    Positioned(
                      right: MoruSpacing.lg,
                      bottom: MoruSpacing.lg,
                      child: floatingSideNavigation!,
                    ),
                  if (sideNavigation != null || floatingSideNavigation != null)
                    Positioned(
                      top: 0,
                      right: 0,
                      bottom: 0,
                      child: SizedBox(
                        width: panelWidth,
                        child: SafeArea(
                          left: false,
                          right: false,
                          child: AnimatedSlide(
                            offset: isPanelOpen
                                ? Offset.zero
                                : const Offset(1, 0),
                            duration: reduceMotion
                                ? Duration.zero
                                : MoruMotion.entrance,
                            curve: MoruMotion.enter,
                            child: AnimatedOpacity(
                              opacity: isPanelOpen ? 1 : 0,
                              duration: reduceMotion
                                  ? Duration.zero
                                  : MoruMotion.fast,
                              curve: MoruMotion.standard,
                              child: IgnorePointer(
                                ignoring: !isPanelOpen,
                                child: AnimatedSwitcher(
                                  duration: reduceMotion
                                      ? Duration.zero
                                      : MoruMotion.base,
                                  reverseDuration: reduceMotion
                                      ? Duration.zero
                                      : MoruMotion.fast,
                                  switchInCurve: MoruMotion.enter,
                                  switchOutCurve: MoruMotion.exit,
                                  transitionBuilder: (child, animation) {
                                    final content = SingleChildScrollView(
                                      padding: const EdgeInsets.fromLTRB(
                                        MoruSpacing.xl,
                                        MoruSpacing.xs,
                                        MoruSpacing.xl,
                                        MoruSpacing.xxl,
                                      ),
                                      child: child,
                                    );
                                    final faded = FadeTransition(
                                      opacity: animation,
                                      child: content,
                                    );
                                    if (reduceMotion) return faded;
                                    return SlideTransition(
                                      position: Tween<Offset>(
                                        begin: const Offset(0.045, 0),
                                        end: Offset.zero,
                                      ).animate(animation),
                                      child: faded,
                                    );
                                  },
                                  child:
                                      sideNavigation ??
                                      const SizedBox.shrink(
                                        key: ValueKey('closed-panel'),
                                      ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}

class _PageContent extends StatelessWidget {
  const _PageContent({
    required this.child,
    this.scrollController,
    this.onScrollOffset,
    this.scrollIntroFactor = 0,
    this.editorial = false,
  });

  final Widget child;
  final ScrollController? scrollController;
  final ValueChanged<double>? onScrollOffset;
  final double scrollIntroFactor;
  final bool editorial;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final isNarrow = constraints.maxWidth < MoruBreakpoint.medium;
        final horizontalPadding = isNarrow ? MoruSpacing.lg : MoruSpacing.xxl;
        final contentWidth = editorial
            ? constraints.maxWidth
            : (constraints.maxWidth - horizontalPadding * 2)
                  .clamp(0.0, MoruBreakpoint.readingMax)
                  .toDouble();
        return SizedBox.expand(
          child: NotificationListener<ScrollNotification>(
            onNotification: (notification) {
              if (notification.depth == 0 &&
                  (notification is ScrollUpdateNotification ||
                      notification is ScrollEndNotification ||
                      notification is OverscrollNotification)) {
                final pixels = notification.metrics.pixels;
                WidgetsBinding.instance.addPostFrameCallback((_) {
                  if (context.mounted) onScrollOffset?.call(pixels);
                });
              }
              return false;
            },
            child: SingleChildScrollView(
              key: const ValueKey('portfolio-scroll-view'),
              controller: scrollController,
              padding: editorial
                  ? EdgeInsets.zero
                  : EdgeInsets.fromLTRB(
                      isNarrow ? MoruSpacing.lg : MoruSpacing.xxl,
                      isNarrow ? MoruSpacing.xl : MoruSpacing.xxl,
                      isNarrow ? MoruSpacing.lg : MoruSpacing.xxl,
                      MoruSpacing.xxxxl,
                    ),
              child: Align(
                alignment: Alignment.topCenter,
                child: SizedBox(
                  width: contentWidth,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      if (scrollIntroFactor > 0)
                        SizedBox(
                          height: constraints.maxHeight * scrollIntroFactor,
                        ),
                      child,
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
