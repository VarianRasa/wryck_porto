import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:wryck_porto/theme/moru_theme.dart';
import 'package:wryck_porto/theme/moru_tokens.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  GoogleFonts.config.allowRuntimeFetching = false;

  testWidgets('Moru raised buttons use Moru shadow tokens', (tester) async {
    for (final brightness in Brightness.values) {
      final colors = MoruTokens.colorsFor(brightness);
      await tester.pumpWidget(
        MaterialApp(
          theme: MoruTheme.build(brightness),
          home: Scaffold(
            body: FilledButton(
              onPressed: () {},
              child: const Text('Continue'),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      final background = tester.widget<AnimatedContainer>(
        find
            .descendant(
              of: find.byType(FilledButton),
              matching: find.byType(AnimatedContainer),
            )
            .first,
      );
      final shadowColors = (background.decoration as BoxDecoration).boxShadow!
          .map((shadow) => shadow.color)
          .toList();

      expect(shadowColors, [colors.shadowLight, colors.shadowShade]);
    }
  });
}
