import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wryck_porto/widgets/editorial/editorial_social.dart';
import 'package:wryck_porto/theme/editorial_theme.dart';

void main() {
  testWidgets('mobile gallery grid retains all five compact photo cards', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(320, 700);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(
      MediaQuery(
        data: MediaQueryData(size: const Size(320, 700)),
        child: MaterialApp(
          theme: EditorialTheme.build(Brightness.light),
          home: Scaffold(
            body: SingleChildScrollView(
              child: EditorialSocial(en: false, onOpen: (_) {}),
            ),
          ),
        ),
      ),
    );
    final grid = find.byKey(const ValueKey('editorial-social-photo-grid'));
    expect(grid, findsOneWidget);
    final photos = find.descendant(of: grid, matching: find.byType(Image));
    expect(photos, findsNWidgets(5));
    expect(tester.getSize(photos.first).width, lessThan(160));
    expect(tester.takeException(), isNull);
  });

  testWidgets('social photo grid uses two columns at compact width', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(
      MaterialApp(
        theme: EditorialTheme.build(Brightness.light),
        home: Scaffold(
          body: SingleChildScrollView(
            child: EditorialSocial(en: false, onOpen: (_) {}),
          ),
        ),
      ),
    );

    final grid = find.byKey(const ValueKey('editorial-social-photo-grid'));
    expect(grid, findsOneWidget);
    final tiles = find.byKey(const ValueKey('editorial-social-photo-0'));
    expect(tiles, findsOneWidget);
    final bounds = tester.getRect(tiles);
    expect(bounds.width, lessThan(170));
    expect(
      tester
          .getTopLeft(find.byKey(const ValueKey('editorial-social-photo-1')))
          .dy,
      closeTo(tester.getTopLeft(tiles).dy, 1),
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('social preview appears beside pointer without loading step', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1440, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(
      MaterialApp(
        theme: EditorialTheme.build(Brightness.light),
        home: Scaffold(
          body: SingleChildScrollView(
            child: EditorialSocial(
              en: false,
              onOpen: (_) {},
              hoverPreview: true,
            ),
          ),
        ),
      ),
    );

    final first = find.byKey(const ValueKey('editorial-social-photo-scale-0'));
    final gesture = await tester.createGesture(kind: PointerDeviceKind.mouse);
    await gesture.addPointer(location: Offset.zero);
    await tester.pump();
    final pointer = tester.getRect(first).center;
    await gesture.moveTo(pointer);
    await tester.pump();

    final preview = find.byKey(
      const ValueKey('editorial-social-hover-preview'),
    );
    expect(preview, findsOneWidget);
    var previewBounds = tester.getRect(preview);
    expect(previewBounds.topLeft, pointer + const Offset(20, 20));

    final movedPointer = pointer + const Offset(8, 10);
    await gesture.moveTo(movedPointer);
    await tester.pump();
    previewBounds = tester.getRect(preview);
    expect(previewBounds.topLeft, movedPointer + const Offset(20, 20));
    expect(tester.takeException(), isNull);
    await gesture.removePointer();
  });

  testWidgets('mobile gallery preview follows pointer inside gallery stack', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(320, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(
      MaterialApp(
        theme: EditorialTheme.build(Brightness.light),
        home: Scaffold(
          body: SingleChildScrollView(
            child: EditorialSocial(
              en: false,
              onOpen: (_) {},
              hoverPreview: true,
            ),
          ),
        ),
      ),
    );

    final grid = find.byKey(const ValueKey('editorial-social-photo-grid'));
    final first = find
        .descendant(of: grid, matching: find.byType(AnimatedScale))
        .first;
    await tester.ensureVisible(first);
    final gesture = await tester.createGesture(kind: PointerDeviceKind.mouse);
    await gesture.addPointer(location: Offset.zero);
    await tester.pump();
    final pointer = tester.getRect(first).center;
    await gesture.moveTo(pointer);
    await tester.pump();

    final preview = find.byKey(
      const ValueKey('editorial-social-hover-preview'),
    );
    expect(preview, findsOneWidget);
    var previewBounds = tester.getRect(preview);
    expect(previewBounds.topLeft.dx, closeTo(pointer.dx + 18, 1));
    expect(previewBounds.topLeft.dy, closeTo(pointer.dy + 18, 1));
    final galleryStack = find
        .ancestor(of: preview, matching: find.byType(Stack))
        .first;
    expect(
      find.descendant(of: galleryStack, matching: preview),
      findsOneWidget,
    );

    final movedPointer = pointer + const Offset(8, 10);
    await gesture.moveTo(movedPointer);
    await tester.pump();
    previewBounds = tester.getRect(preview);
    expect(previewBounds.topLeft.dx, closeTo(movedPointer.dx + 18, 1));
    expect(previewBounds.topLeft.dy, closeTo(movedPointer.dy + 18, 1));
    expect(tester.takeException(), isNull);
    await gesture.removePointer();
  });

  testWidgets('social cards show full photos and enlarge on hover', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1440, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(
      MaterialApp(
        theme: EditorialTheme.build(Brightness.light),
        home: Scaffold(
          body: SingleChildScrollView(
            child: EditorialSocial(
              en: false,
              onOpen: (_) {},
              hoverPreview: false,
            ),
          ),
        ),
      ),
    );

    final card = find.byKey(const ValueKey('editorial-social-photo-scale-2'));
    final gesture = await tester.createGesture(kind: PointerDeviceKind.mouse);
    await gesture.addPointer(location: Offset.zero);
    await tester.pump();
    await gesture.moveTo(tester.getRect(card).center);
    await tester.pump(const Duration(milliseconds: 300));
    expect(tester.widget<AnimatedScale>(card).scale, 1.14);
    expect(
      tester.widget<AnimatedScale>(card).duration,
      const Duration(milliseconds: 280),
    );
    final photo = find.byKey(const ValueKey('editorial-social-photo-2')).last;
    expect(tester.getSize(photo).width, greaterThan(160));
    final image = tester.widget<Image>(
      find.descendant(of: photo, matching: find.byType(Image)),
    );
    expect(image.fit, BoxFit.contain);
    expect(
      (image.image as AssetImage).assetName,
      'assets/redesign/editorial_teal/photos/IMG-20250921-WA0010.jpg',
    );
    await gesture.removePointer();
    expect(tester.takeException(), isNull);
  });

  testWidgets('social links expose the requested destinations', (tester) async {
    final opened = <Uri>[];
    await tester.pumpWidget(
      MaterialApp(
        theme: EditorialTheme.build(Brightness.light),
        home: Scaffold(
          body: SingleChildScrollView(
            child: EditorialSocial(en: false, onOpen: opened.add),
          ),
        ),
      ),
    );
    for (final name in ['X', 'Instagram', 'Facebook']) {
      await tester.ensureVisible(find.text(name));
      await tester.tap(find.text(name));
    }
    expect(opened.map((uri) => uri.toString()), [
      'https://x.com/warrieck',
      'https://www.instagram.com/varianrasa__/',
      'https://www.facebook.com/share/1Ly4Cz6RfC/',
    ]);
    expect(find.byType(Image), findsNWidgets(5));
  });

  testWidgets('social mobile gallery honors reduced motion on hover', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(320, 700);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      MediaQuery(
        data: const MediaQueryData(
          size: Size(320, 700),
          disableAnimations: true,
        ),
        child: MaterialApp(
          theme: EditorialTheme.build(Brightness.light),
          home: Scaffold(
            body: SingleChildScrollView(
              child: EditorialSocial(en: false, onOpen: (_) {}),
            ),
          ),
        ),
      ),
    );

    final card = find.byKey(const ValueKey('editorial-social-photo-scale-0'));
    final gesture = await tester.createGesture(kind: PointerDeviceKind.mouse);
    await gesture.addPointer(location: Offset.zero);
    await tester.pump();
    await gesture.moveTo(tester.getRect(card).center);
    await tester.pump();

    final animatedScale = tester.widget<AnimatedScale>(card);
    expect(animatedScale.scale, 1.055);
    expect(animatedScale.duration, Duration.zero);
    expect(tester.takeException(), isNull);
    await gesture.removePointer();
  });
}
