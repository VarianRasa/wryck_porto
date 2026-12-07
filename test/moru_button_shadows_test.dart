import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:wryck_porto/theme/moru_theme.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  GoogleFonts.config.allowRuntimeFetching = false;

  testWidgets('editorial buttons are flat and square in both themes', (
    tester,
  ) async {
    for (final brightness in Brightness.values) {
      final theme = MoruTheme.build(brightness);
      await tester.pumpWidget(
        MaterialApp(
          theme: theme,
          darkTheme: theme,
          themeMode: brightness == Brightness.dark
              ? ThemeMode.dark
              : ThemeMode.light,
          home: Scaffold(
            body: FilledButton(onPressed: () {}, child: const Text('Continue')),
          ),
        ),
      );
      await tester.pumpAndSettle();

      final button = find.byType(FilledButton);
      final style = Theme.of(tester.element(button)).filledButtonTheme.style!;
      final shape =
          style.shape!.resolve(const <WidgetState>{})!
              as RoundedRectangleBorder;

      expect(style.elevation!.resolve(const <WidgetState>{}), 0);
      expect(
        style.shadowColor!.resolve(const <WidgetState>{}),
        Colors.transparent,
      );
      expect(shape.borderRadius, BorderRadius.circular(2));
    }
  });
}
