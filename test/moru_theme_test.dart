import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:wryck_porto/theme/moru_theme.dart';
import 'package:wryck_porto/theme/moru_tokens.dart';
import 'package:wryck_porto/theme/quiet_editorial_theme.dart';
import 'package:wryck_porto/widgets/neumorphic_theme_extension.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  GoogleFonts.config.allowRuntimeFetching = false;

  test(
    'MoruTheme delegates to the flat quiet theme and keeps compatibility roles',
    () {
      for (final brightness in Brightness.values) {
        final colors = MoruTokens.colorsFor(brightness);
        final theme = MoruTheme.build(brightness);
        final editorial = theme.extension<QuietEditorialTokens>()!;

        expect(theme.brightness, brightness);
        expect(theme.scaffoldBackgroundColor, colors.canvas);
        expect(theme.colorScheme.primary, colors.brand);
        expect(theme.colorScheme.onPrimary, colors.onBrand);
        expect(theme.colorScheme.surface, colors.surface);
        expect(theme.colorScheme.error, colors.danger.text);
        expect(theme.cardTheme.color, colors.surface);
        expect(theme.cardTheme.elevation, 0);
        expect(theme.cardTheme.shadowColor, Colors.transparent);
        expect(theme.inputDecorationTheme.fillColor, colors.surface);
        expect(editorial.canvas, colors.canvas);
        expect(editorial.textPrimary, colors.textPrimary);

        final neumorphic = theme.extension<NeumorphicThemeExtension>()!;
        expect(neumorphic.surfaceColor, colors.surface);
        expect(neumorphic.insetColor, colors.subtle);
        expect(neumorphic.outlineColor, colors.border);
        expect(neumorphic.style.distance, 0);
        expect(neumorphic.style.blur, 0);
        expect(neumorphic.shadowLightColor, Colors.transparent);
        expect(neumorphic.shadowShadeColor, Colors.transparent);
      }

      final theme = MoruTheme.build(Brightness.light);
      expect(theme.textTheme.bodyMedium?.fontFamily, 'Inter');
      expect(theme.textTheme.bodyMedium?.fontSize, 14);
      expect(theme.textTheme.bodyMedium?.height, 20 / 14);
      expect(theme.textTheme.bodyLarge?.fontFamily, 'Inter');
      expect(theme.textTheme.bodyLarge?.fontSize, 14);
      expect(theme.textTheme.headlineLarge?.fontSize, 24);
      expect(theme.textTheme.titleLarge?.fontSize, 14);
      expect(
        MoruTheme.codeTextStyle(color: const Color(0xFF20232A)).fontFamily,
        startsWith('JetBrainsMono'),
      );
    },
  );

  test('bundled Moru fonts load without runtime fetching', () async {
    MoruTheme.build(Brightness.light);
    MoruTheme.codeTextStyle(color: const Color(0xFF20232A));

    await GoogleFonts.pendingFonts();
  });
}
