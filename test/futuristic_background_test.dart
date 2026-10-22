import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wryck_porto/theme/moru_theme.dart';
import 'package:wryck_porto/theme/moru_tokens.dart';
import 'package:wryck_porto/widgets/futuristic_background.dart';

void main() {
  testWidgets('background uses Moru light material colors', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: MoruTheme.build(Brightness.light),
        home: const Scaffold(
          body: FuturisticBackground(child: SizedBox.expand()),
        ),
      ),
    );

    final background = tester.widget<DecoratedBox>(
      find.byType(DecoratedBox).first,
    );
    final gradient = (background.decoration as BoxDecoration).gradient!;
    expect((gradient as LinearGradient).colors, [
      MoruTokens.colorsFor(Brightness.light).surface,
      MoruTokens.colorsFor(Brightness.light).canvas,
    ]);
  });
}
