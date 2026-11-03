import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../theme/editorial_theme.dart';
import '../motion.dart';

class _EditorialSocialMobileGallery extends StatefulWidget {
  const _EditorialSocialMobileGallery({
    required this.photos,
    required this.cardWidth,
    required this.placeholderColor,
    required this.en,
  });

  final List<String> photos;
  final double cardWidth;
  final Color placeholderColor;
  final bool en;

  @override
  State<_EditorialSocialMobileGallery> createState() =>
      _EditorialSocialMobileGalleryState();
}

class _EditorialSocialMobileGalleryState
    extends State<_EditorialSocialMobileGallery> {
  final _controller = ScrollController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _scroll(bool forward) {
    if (!_controller.hasClients) return;
    final next = (_controller.offset + (forward ? 240 : -240)).clamp(
      0.0,
      _controller.position.maxScrollExtent,
    );
    if (reducedMotion(context)) {
      _controller.jumpTo(next);
      return;
    }
    _controller.animateTo(
      next,
      duration: const Duration(milliseconds: 320),
      curve: Curves.easeOutCubic,
    );
  }

  @override
  Widget build(BuildContext context) => Column(
    children: [
      SizedBox(
        height: widget.cardWidth * 1.35,
        child: SingleChildScrollView(
          key: const ValueKey('editorial-social-gallery'),
          controller: _controller,
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              for (var index = 0; index < widget.photos.length; index++) ...[
                if (index > 0) const SizedBox(width: 12),
                SizedBox(
                  width: widget.cardWidth,
                  height: widget.cardWidth * 1.35,
                  child: Image.asset(
                    'assets/redesign/editorial_teal/photos/${widget.photos[index]}',
                    fit: BoxFit.cover,
                    excludeFromSemantics: true,
                    errorBuilder: (_, _, _) =>
                        ColoredBox(color: widget.placeholderColor),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
      const SizedBox(height: 12),
      Wrap(
        alignment: WrapAlignment.center,
        crossAxisAlignment: WrapCrossAlignment.center,
        spacing: 8,
        children: [
          IconButton(
            tooltip: widget.en ? 'Previous photos' : 'Foto sebelumnya',
            onPressed: () => _scroll(false),
            icon: const Icon(Icons.arrow_back),
          ),
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 160),
            child: Text(
              widget.en ? 'Swipe to explore' : 'Geser untuk melihat',
              textAlign: TextAlign.center,
              style: TextStyle(color: widget.placeholderColor),
            ),
          ),
          IconButton(
            tooltip: widget.en ? 'Next photos' : 'Foto berikutnya',
            onPressed: () => _scroll(true),
            icon: const Icon(Icons.arrow_forward),
          ),
        ],
      ),
    ],
  );
}

class EditorialSocial extends StatelessWidget {
  const EditorialSocial({super.key, required this.en, required this.onOpen});

  final bool en;
  final ValueChanged<Uri> onOpen;

  static const _photos = [
    'IMG-20260627-WA0146.jpg',
    'IMG-20260622-WA0000.jpg',
    'IMG-20250921-WA0010.jpg',
    'IMG-20260628-WA0039.jpg',
    'IMG20260908121115.jpg',
  ];

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).extension<EditorialStyle>()!;
    return Container(
      key: const ValueKey('editorial-social'),
      color: colors.darkOlive,
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 80),
      child: Column(
        children: [
          Text(
            en ? 'BEYOND THE WORK' : 'DI LUAR KARYA',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: colors.lime,
              fontSize: 12,
              letterSpacing: 2,
            ),
          ),
          const SizedBox(height: 16),
          Text(
            en ? 'LET’S CONNECT' : 'TETAP TERHUBUNG',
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
              if (width < 560) {
                return _EditorialSocialMobileGallery(
                  photos: _photos,
                  cardWidth: math.min(width * .58, 220.0),
                  placeholderColor: colors.muted,
                  en: en,
                );
              }
              final cardWidth = width * .24;
              final cardHeight = cardWidth * 1.35;
              return SizedBox(
                width: width,
                height: cardHeight * 1.28,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    for (final i in [0, 4, 1, 3, 2])
                      Positioned(
                        left: (width - cardWidth) / 2 + (i - 2) * width * .17,
                        top:
                            (i - 2).abs() * cardHeight * .09 + cardHeight * .08,
                        child: Transform.rotate(
                          angle: (i - 2) * .12,
                          child: Container(
                            width: cardWidth,
                            height: cardHeight,
                            decoration: BoxDecoration(
                              border: Border.all(
                                color: colors.darkOlive,
                                width: 3,
                              ),
                            ),
                            child: Image.asset(
                              'assets/redesign/editorial_teal/photos/${_photos[i]}',
                              fit: BoxFit.cover,
                              excludeFromSemantics: true,
                              errorBuilder: (_, _, _) =>
                                  ColoredBox(color: colors.muted),
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              );
            },
          ),
          const SizedBox(height: 36),
          Text(
            en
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
                  onPressed: () => onOpen(Uri.parse(link.$2)),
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
    );
  }
}
