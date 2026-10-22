import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:wryck_porto/theme/moru_theme.dart';
import 'package:wryck_porto/theme/moru_tokens.dart';
import 'package:wryck_porto/widgets/neumorphic_theme_extension.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  GoogleFonts.config.allowRuntimeFetching = false;

  test('MoruTheme uses Moru typography and component roles', () {
    for (final brightness in Brightness.values) {
      final colors = MoruTokens.colorsFor(brightness);
      final theme = MoruTheme.build(brightness);

      expect(theme.brightness, brightness);
      expect(theme.scaffoldBackgroundColor, colors.canvas);
      expect(theme.colorScheme.primary, colors.brand);
      expect(theme.colorScheme.onPrimary, colors.onBrand);
      expect(theme.colorScheme.surface, colors.surface);
      expect(theme.colorScheme.error, colors.danger.text);
      expect(theme.cardTheme.color, colors.surface);
      expect(theme.inputDecorationTheme.fillColor, colors.subtle);

      final neumorphic = theme.extension<NeumorphicThemeExtension>()!;
      expect(neumorphic.surfaceColor, colors.surface);
      expect(neumorphic.insetColor, colors.subtle);
      expect(neumorphic.outlineColor, colors.border);
    }

    final theme = MoruTheme.build(Brightness.light);
    expect(theme.textTheme.bodyLarge?.fontFamily, startsWith('Nunito'));
    _expectTextStyle(
      theme.textTheme.displayLarge,
      fontSize: 48,
      weight: FontWeight.w700,
      height: 1.2,
    );
    _expectTextStyle(
      theme.textTheme.headlineLarge,
      fontSize: 32,
      weight: FontWeight.w700,
      height: 1.3,
    );
    _expectTextStyle(
      theme.textTheme.headlineMedium,
      fontSize: 24,
      weight: FontWeight.w700,
      height: 1.3,
    );
    _expectTextStyle(
      theme.textTheme.titleLarge,
      fontSize: 18,
      weight: FontWeight.w600,
      height: 1.4,
    );
    _expectTextStyle(
      theme.textTheme.bodyLarge,
      fontSize: 16,
      weight: FontWeight.w400,
      height: 1.5,
    );
    _expectTextStyle(
      theme.textTheme.labelLarge,
      fontSize: 13,
      weight: FontWeight.w600,
      height: 1.5,
    );
    _expectTextStyle(
      theme.textTheme.bodySmall,
      fontSize: 12,
      weight: FontWeight.w500,
      height: 1.5,
    );
    expect(
      MoruTheme.codeTextStyle(color: const Color(0xFF20232A)).fontFamily,
      startsWith('JetBrainsMono'),
    );
  });

  test('bundled Moru fonts load without runtime fetching', () async {
    MoruTheme.build(Brightness.light);
    MoruTheme.codeTextStyle(color: const Color(0xFF20232A));

    await GoogleFonts.pendingFonts();
  });
}

void _expectTextStyle(
  TextStyle? style, {
  required double fontSize,
  required FontWeight weight,
  required double height,
}) {
  expect(style, isNotNull);
  expect(style!.fontSize, fontSize);
  expect(style.fontWeight, weight);
  expect(style.height, height);
}
