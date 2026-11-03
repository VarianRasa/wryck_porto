import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../theme/editorial_theme.dart';
import '../motion.dart';
import 'editorial_liquid_surface.dart';

const _editorialSocialPhotoDirectory = 'assets/redesign/editorial_teal/photos/';

class _EditorialSocialMobileGallery extends StatefulWidget {
  const _EditorialSocialMobileGallery({
    required this.photos,
    required this.cardWidth,
    required this.placeholderColor,
    required this.en,
    required this.hoverPreview,
  });

  final List<String> photos;
  final double cardWidth;
  final Color placeholderColor;
  final bool en;
  final bool hoverPreview;

  @override
  State<_EditorialSocialMobileGallery> createState() =>
      _EditorialSocialMobileGalleryState();
}

class _EditorialSocialMobileGalleryState
    extends State<_EditorialSocialMobileGallery> {
  final List<bool> _hovered = List.filled(5, false);
  static const _gridKey = ValueKey('editorial-social-photo-grid');
  final _galleryStackKey = GlobalKey();
  Offset _pointerPosition = Offset.zero;
  int? _previewIndex;

  String _captionFor(int index, {required bool en}) => switch (index) {
    0 => en ? 'Portrait' : 'Potret',
    1 => en ? 'Journey' : 'Perjalanan',
    2 => en ? 'Campus' : 'Kampus',
    3 => en ? 'Together' : 'Kebersamaan',
    _ => en ? 'Everyday' : 'Keseharian',
  };

  Offset _previewPositionFor(Offset globalPosition) {
    final renderObject = _galleryStackKey.currentContext?.findRenderObject();
    if (renderObject is! RenderBox) return globalPosition;

    const previewWidth = 176.0;
    const previewHeight = 196.0;
    final localPointer = renderObject.globalToLocal(globalPosition);
    return Offset(
      (localPointer.dx + 18).clamp(
        12.0,
        math.max(12.0, renderObject.size.width - previewWidth - 12).toDouble(),
      ),
      (localPointer.dy + 18).clamp(
        12.0,
        math
            .max(12.0, renderObject.size.height - previewHeight - 12)
            .toDouble(),
      ),
    );
  }

  void _showPreview(int index, Offset globalPosition) {
    setState(() {
      _pointerPosition = _previewPositionFor(globalPosition);
      _previewIndex = index;
    });
  }

  void _movePreview(int index, Offset globalPosition) {
    final position = _previewPositionFor(globalPosition);
    if (_previewIndex != index || _pointerPosition != position) {
      setState(() {
        _pointerPosition = position;
        _previewIndex = index;
      });
    }
  }

  void _hidePreview(int index) {
    if (_previewIndex == index) {
      setState(() => _previewIndex = null);
    }
  }

  Widget _buildPreview() {
    final index = _previewIndex;
    if (index == null || index < 0 || index >= widget.photos.length) {
      return const SizedBox.shrink();
    }
    const previewWidth = 176.0;
    const previewHeight = 196.0;
    final left = _pointerPosition.dx;
    final top = _pointerPosition.dy;
    return Positioned(
      left: left,
      top: top,
      child: IgnorePointer(
        child: Material(
          key: const ValueKey('editorial-social-hover-preview'),
          color: Colors.transparent,
          elevation: 8,
          child: SizedBox(
            width: previewWidth,
            height: previewHeight,
            child: Stack(
              fit: StackFit.expand,
              children: [
                Image.asset(
                  '$_editorialSocialPhotoDirectory${widget.photos[index]}',
                  fit: BoxFit.cover,
                  errorBuilder: (_, _, _) =>
                      ColoredBox(color: widget.placeholderColor),
                ),
                Align(
                  alignment: Alignment.bottomLeft,
                  child: ColoredBox(
                    color: const Color(0xdd111112),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 7,
                      ),
                      child: Text(
                        _captionFor(index, en: widget.en),
                        style: const TextStyle(
                          color: Color(0xfff4f4ed),
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _photoTile(int index, double width) {
    final highlighted = _hovered[index];
    const keyPrefix = 'editorial-social-photo-scale-';
    return MouseRegion(
      onEnter: (event) {
        setState(() => _hovered[index] = true);
        if (widget.hoverPreview) _showPreview(index, event.position);
      },
      onHover: widget.hoverPreview
          ? (event) => _movePreview(index, event.position)
          : null,
      onExit: (_) {
        setState(() => _hovered[index] = false);
        _hidePreview(index);
      },
      child: AnimatedScale(
        key: ValueKey('$keyPrefix$index'),
        scale: highlighted ? 1.055 : 1,
        duration: reducedMotion(context)
            ? Duration.zero
            : const Duration(milliseconds: 180),
        curve: Curves.easeOutCubic,
        child: AnimatedContainer(
          key: ValueKey('editorial-social-photo-${_position(index)}'),
          duration: reducedMotion(context)
              ? Duration.zero
              : const Duration(milliseconds: 180),
          decoration: BoxDecoration(
            border: Border.all(
              color: highlighted ? const Color(0xffd2ff00) : Colors.transparent,
              width: 2,
            ),
          ),
          clipBehavior: Clip.antiAlias,
          child: ColoredBox(
            color: widget.placeholderColor,
            child: Image.asset(
              '$_editorialSocialPhotoDirectory${widget.photos[index]}',
              width: width,
              height: width * 1.15,
              fit: BoxFit.contain,
              excludeFromSemantics: true,
              errorBuilder: (_, _, _) =>
                  ColoredBox(color: widget.placeholderColor),
            ),
          ),
        ),
      ),
    );
  }

  String _position(int index) => '$index';

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final gap = 12.0;
    final cardWidth = ((width - 40 - gap) / 2).clamp(96.0, 190.0);
    return Column(
      children: [
        LayoutBuilder(
          builder: (context, constraints) {
            final size = Size(
              constraints.maxWidth,
              cardWidth * 1.15 * 3 + gap * 2,
            );
            return SizedBox.fromSize(
              key: _galleryStackKey,
              size: size,
              child: Stack(
                key: const ValueKey('editorial-social-mobile-gallery-stack'),
                clipBehavior: Clip.none,
                children: [
                  GridView.builder(
                    key: _gridKey,
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: widget.photos.length,
                    gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      crossAxisSpacing: gap,
                      mainAxisSpacing: gap,
                      mainAxisExtent: cardWidth * 1.15,
                    ),
                    itemBuilder: (context, index) =>
                        _photoTile(index, cardWidth),
                  ),
                  if (widget.hoverPreview && _previewIndex != null)
                    _buildPreview(),
                ],
              ),
            );
          },
        ),
        const SizedBox(height: 12),
        Text(
          widget.en
              ? 'Hover a photo to preview'
              : 'Arahkan kursor untuk pratinjau',
          textAlign: TextAlign.center,
          style: TextStyle(color: widget.placeholderColor),
        ),
      ],
    );
  }
}

class _EditorialSocialDesktopCard extends StatefulWidget {
  const _EditorialSocialDesktopCard({
    super.key,
    required this.index,
    required this.asset,
    required this.width,
    required this.height,
    required this.angle,
    required this.caption,
    this.onHover,
    this.onExit,
  });

  final int index;
  final String asset;
  final double width;
  final double height;
  final double angle;
  final String caption;
  final ValueChanged<Offset>? onHover;
  final VoidCallback? onExit;

  @override
  State<_EditorialSocialDesktopCard> createState() =>
      _EditorialSocialDesktopCardState();
}

class _EditorialSocialDesktopCardState
    extends State<_EditorialSocialDesktopCard> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final reduce = reducedMotion(context);
    return MouseRegion(
      onEnter: (event) {
        setState(() => _hovered = true);
        widget.onHover?.call(event.position);
      },
      onHover: (event) => widget.onHover?.call(event.position),
      onExit: (_) {
        setState(() => _hovered = false);
        widget.onExit?.call();
      },
      child: AnimatedScale(
        key: ValueKey('editorial-social-photo-scale-${widget.index}'),
        scale: _hovered ? 1.14 : 1,
        duration: reduce ? Duration.zero : const Duration(milliseconds: 280),
        curve: Curves.easeOutCubic,
        child: Transform.rotate(
          angle: widget.angle,
          child: Container(
            key: ValueKey('editorial-social-photo-${widget.index}'),
            width: widget.width,
            height: widget.height,
            decoration: BoxDecoration(
              border: Border.all(
                color: _hovered ? const Color(0xffd2ff00) : Colors.transparent,
                width: 3,
              ),
            ),
            clipBehavior: Clip.antiAlias,
            child: ColoredBox(
              color: const Color(0xff282c20),
              child: Image.asset(
                '$_editorialSocialPhotoDirectory${widget.asset}',
                fit: BoxFit.contain,
                excludeFromSemantics: true,
                errorBuilder: (_, _, _) => const ColoredBox(
                  color: Color(0xff282c20),
                  child: Center(
                    child: ExcludeSemantics(
                      child: Icon(
                        Icons.image_not_supported_outlined,
                        color: Color(0xffd2ff00),
                      ),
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

class EditorialSocial extends StatefulWidget {
  const EditorialSocial({
    super.key,
    required this.en,
    required this.onOpen,
    this.hoverPreview = true,
    this.liquidPhase,
  });

  static const _desktopStackKey = ValueKey('editorial-social-gallery-stack');
  static const _photos = [
    'IMG-20260627-WA0146.jpg',
    'IMG-20260622-WA0000.jpg',
    'IMG-20250921-WA0010.jpg',
    'IMG-20260628-WA0039.jpg',
    'IMG20260908121115.jpg',
  ];

  static String _captionForPhoto(int index, {required bool en}) =>
      switch (index) {
        0 => en ? 'A day above the clouds' : 'Sehari di atas awan',
        1 => en ? 'A moment between projects' : 'Momen di sela proyek',
        2 => en ? 'At the university' : 'Di lingkungan kampus',
        3 => en ? 'On the trail' : 'Di jalur pendakian',
        _ => en ? 'Outside the frame' : 'Di luar bingkai',
      };

  final bool en;
  final ValueChanged<Uri> onOpen;
  final bool hoverPreview;
  final Animation<double>? liquidPhase;

  @override
  State<EditorialSocial> createState() => _EditorialSocialState();
}

class _EditorialSocialState extends State<EditorialSocial> {
  final _desktopStackKeyController = GlobalKey();
  Offset _desktopPreviewPosition = Offset.zero;
  int? _desktopPreviewIndex;

  Offset _desktopPreviewPositionFor(Offset globalPosition) {
    final renderObject = _desktopStackKeyController.currentContext
        ?.findRenderObject();
    if (renderObject is! RenderBox) return globalPosition;

    const previewWidth = 188.0;
    const previewHeight = 228.0;
    final screen = MediaQuery.sizeOf(context);
    final topLeft = Offset(
      (globalPosition.dx + 20).clamp(
        12.0,
        math.max(12.0, screen.width - previewWidth - 12).toDouble(),
      ),
      (globalPosition.dy + 20).clamp(
        12.0,
        math.max(12.0, screen.height - previewHeight - 12).toDouble(),
      ),
    );
    return renderObject.globalToLocal(topLeft);
  }

  void _showDesktopPreview(int index, Offset globalPosition) {
    setState(() {
      _desktopPreviewIndex = index;
      _desktopPreviewPosition = _desktopPreviewPositionFor(globalPosition);
    });
  }

  void _hideDesktopPreview(int index) {
    if (_desktopPreviewIndex == index) {
      setState(() => _desktopPreviewIndex = null);
    }
  }

  Widget _buildDesktopPreview() {
    const previewWidth = 188.0;
    const previewHeight = 228.0;
    final left = _desktopPreviewPosition.dx;
    final top = _desktopPreviewPosition.dy;
    final index = _desktopPreviewIndex!;
    return Positioned(
      left: left,
      top: top,
      child: IgnorePointer(
        child: Material(
          key: const ValueKey('editorial-social-hover-preview'),
          elevation: 10,
          color: const Color(0xff111112),
          child: SizedBox(
            width: previewWidth,
            height: previewHeight,
            child: Stack(
              fit: StackFit.expand,
              children: [
                Image.asset(
                  '$_editorialSocialPhotoDirectory${EditorialSocial._photos[index]}',
                  fit: BoxFit.cover,
                  errorBuilder: (_, _, _) =>
                      const ColoredBox(color: Color(0xff282c20)),
                ),
                Align(
                  alignment: Alignment.bottomLeft,
                  child: ColoredBox(
                    color: const Color(0xdd111112),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 8,
                      ),
                      child: Text(
                        EditorialSocial._captionForPhoto(index, en: widget.en),
                        style: const TextStyle(
                          color: Color(0xfff4f4ed),
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).extension<EditorialStyle>()!;
    return EditorialLiquidSurface(
      key: const ValueKey('editorial-social'),
      backgroundColor: colors.darkOlive,
      liquidColor: colors.lime,
      phase: widget.liquidPhase,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 80),
        child: Column(
          children: [
            Text(
              widget.en ? 'BEYOND THE WORK' : 'DI LUAR KARYA',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: colors.lime,
                fontSize: 12,
                letterSpacing: 2,
              ),
            ),
            const SizedBox(height: 16),
            Text(
              widget.en ? 'LET’S CONNECT' : 'TETAP TERHUBUNG',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: const Color(0xfff4f4ed),
                fontWeight: FontWeight.w900,
                fontSize: MediaQuery.sizeOf(context).width < 600 ? 36 : 72,
                height: 1,
              ),
            ),
            const SizedBox(height: 36),
            LayoutBuilder(
              builder: (context, constraints) {
                final width = math.min(constraints.maxWidth, 820.0);
                final social = widget;
                if (width < 560) {
                  return _EditorialSocialMobileGallery(
                    photos: EditorialSocial._photos,
                    cardWidth: math.min(width * .58, 220.0),
                    placeholderColor: colors.muted,
                    en: social.en,
                    hoverPreview: social.hoverPreview,
                  );
                }
                final cardWidth = width * .22;
                final cardHeight = cardWidth * 1.35;
                final gallerySize = Size(width, cardHeight * 1.5);
                return SizedBox.fromSize(
                  key: _desktopStackKeyController,
                  size: gallerySize,
                  child: Stack(
                    key: EditorialSocial._desktopStackKey,
                    alignment: Alignment.center,
                    clipBehavior: Clip.none,
                    children: [
                      for (final i in [0, 4, 1, 3, 2])
                        Positioned(
                          left: (width - cardWidth) / 2 + (i - 2) * width * .17,
                          top: (i - 2).abs() * cardHeight * .09,
                          child: _EditorialSocialDesktopCard(
                            key: ValueKey('editorial-social-photo-$i'),
                            index: i,
                            asset: EditorialSocial._photos[i],
                            width: cardWidth,
                            height: cardHeight,
                            angle: (i - 2) * .12,
                            caption: EditorialSocial._captionForPhoto(
                              i,
                              en: social.en,
                            ),
                            onHover: social.hoverPreview
                                ? (position) => _showDesktopPreview(i, position)
                                : null,
                            onExit: social.hoverPreview
                                ? () => _hideDesktopPreview(i)
                                : null,
                          ),
                        ),
                      if (social.hoverPreview && _desktopPreviewIndex != null)
                        _buildDesktopPreview(),
                    ],
                  ),
                );
              },
            ),
            const SizedBox(height: 36),
            Text(
              widget.en
                  ? 'Follow along for more of the journey.'
                  : 'Ikuti cerita dan perjalanan saya.',
              textAlign: TextAlign.center,
              style: const TextStyle(color: Color(0xfff4f4ed), fontSize: 16),
            ),
            const SizedBox(height: 24),
            Wrap(
              alignment: WrapAlignment.center,
              spacing: 12,
              runSpacing: 8,
              children: [
                for (final link in [
                  ('X', 'https://x.com/warrieck'),
                  ('Instagram', 'https://www.instagram.com/varianrasa__/'),
                  ('Facebook', 'https://www.facebook.com/share/1Ly4Cz6RfC/'),
                ])
                  OutlinedButton(
                    onPressed: () => widget.onOpen(Uri.parse(link.$2)),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: const Color(0xfff4f4ed),
                      side: const BorderSide(color: Color(0xfff4f4ed)),
                    ),
                    child: Text(link.$1),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
