import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wryck_porto/widgets/editorial/editorial_chapters.dart';

void main() {
  const delay = Duration(milliseconds: 300);
  const label = 'Reveal copy';

  Widget app(ScrollController controller, {bool disableAnimations = false}) =>
      MediaQuery(
        data: const MediaQueryData(
          size: Size(400, 600),
        ).copyWith(disableAnimations: disableAnimations),
        child: MaterialApp(
          home: Scaffold(
            body: SingleChildScrollView(
              controller: controller,
              child: Column(
                children: [
                  const SizedBox(height: 900),
                  EditorialReveal(
                    controller: controller,
                    delay: delay,
                    child: const Text(label),
                  ),
                  const SizedBox(height: 1200),
                ],
              ),
            ),
          ),
        ),
      );

  double opacity(WidgetTester tester) =>
      tester.widget<AnimatedOpacity>(find.byType(AnimatedOpacity)).opacity;

  testWidgets('delayed reveal triggers after crossing viewport threshold', (
    tester,
  ) async {
    final controller = ScrollController();
    addTearDown(controller.dispose);
    await tester.pumpWidget(app(controller));
    await tester.pump();

    expect(opacity(tester), 0);
    controller.jumpTo(400);
    await tester.pump();
    expect(opacity(tester), 0);

    await tester.pump(delay);
    expect(opacity(tester), 1);
  });

  testWidgets('reduced motion makes pending reveal visible permanently', (
    tester,
  ) async {
    final controller = ScrollController();
    addTearDown(controller.dispose);
    await tester.pumpWidget(app(controller));
    await tester.pump();
    controller.jumpTo(400);
    await tester.pump();

    await tester.pumpWidget(app(controller, disableAnimations: true));
    expect(find.text(label), findsOneWidget);
    await tester.pumpWidget(app(controller));

    expect(opacity(tester), 1);
  });

  testWidgets('reverse scrolling does not hide revealed copy', (tester) async {
    final controller = ScrollController();
    addTearDown(controller.dispose);
    await tester.pumpWidget(app(controller));
    await tester.pump();
    controller.jumpTo(400);
    await tester.pump(delay);
    expect(opacity(tester), 1);

    controller.jumpTo(0);
    await tester.pump();
    expect(opacity(tester), 1);
  });

  testWidgets('disposing with pending reveal timer is safe', (tester) async {
    final controller = ScrollController();
    addTearDown(controller.dispose);
    await tester.pumpWidget(app(controller));
    await tester.pump();
    controller.jumpTo(400);
    await tester.pump();

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(delay);
    expect(tester.takeException(), isNull);
  });
}
