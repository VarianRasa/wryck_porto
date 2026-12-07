import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wryck_porto/theme/moru_tokens.dart';

void main() {
  test('colorsFor bridges light quiet editorial roles to legacy consumers', () {
    final colors = MoruTokens.colorsFor(Brightness.light);

    expect(colors.canvas, const Color(0xfffdfdfc));
    expect(colors.surface, const Color(0xffffffff));
    expect(colors.subtle, const Color(0xfff3f3f1));
    expect(colors.textPrimary, const Color(0xff111111));
    expect(colors.textSecondary, const Color(0xff5e5e5e));
    expect(colors.border, const Color(0xffebebea));
    expect(colors.controlBorder, const Color(0xff737373));
    expect(colors.brand, const Color(0xff111111));
    expect(colors.onBrand, const Color(0xfffdfdfc));
    expect(colors.brandSoft, const Color(0xfff3f3f1));
    expect(colors.brandHover, const Color(0xff5e5e5e));
    expect(colors.brandPressed, const Color(0xff111111));
    expect(colors.shadowLight, Colors.transparent);
    expect(colors.shadowShade, Colors.transparent);
    _expectStatus(
      colors.success,
      const Color(0xFF216447),
      const Color(0xFFE4F1E9),
      const Color(0xFF6C9C80),
    );
  });

  test('colorsFor bridges dark quiet editorial roles to legacy consumers', () {
    final colors = MoruTokens.colorsFor(Brightness.dark);

    expect(colors.canvas, const Color(0xff151515));
    expect(colors.surface, const Color(0xff202020));
    expect(colors.subtle, const Color(0xff292927));
    expect(colors.textPrimary, const Color(0xfff4f4f2));
    expect(colors.textSecondary, const Color(0xffc6c6c2));
    expect(colors.border, const Color(0xff555550));
    expect(colors.controlBorder, const Color(0xffb1b1ad));
    expect(colors.brand, const Color(0xfff4f4f2));
    expect(colors.onBrand, const Color(0xff151515));
    expect(colors.brandSoft, const Color(0xff292927));
    expect(colors.brandHover, const Color(0xffc6c6c2));
    expect(colors.brandPressed, const Color(0xfff4f4f2));
    expect(colors.shadowLight, Colors.transparent);
    expect(colors.shadowShade, Colors.transparent);
    _expectStatus(
      colors.success,
      const Color(0xFF9BD8B4),
      const Color(0xFF20362B),
      const Color(0xFF5A8E6B),
    );
  });

  test('status roles stay distinct', () {
    final light = MoruTokens.colorsFor(Brightness.light);
    final dark = MoruTokens.colorsFor(Brightness.dark);

    _expectStatus(
      light.success,
      const Color(0xFF216447),
      const Color(0xFFE4F1E9),
      const Color(0xFF6C9C80),
    );
    _expectStatus(
      dark.success,
      const Color(0xFF9BD8B4),
      const Color(0xFF20362B),
      const Color(0xFF5A8E6B),
    );
    _expectStatus(
      light.warning,
      const Color(0xFF795011),
      const Color(0xFFF5ECD9),
      const Color(0xFFAC8A4B),
    );
    _expectStatus(
      dark.warning,
      const Color(0xFFEBCD91),
      const Color(0xFF3B311F),
      const Color(0xFFA58C57),
    );
    _expectStatus(
      light.danger,
      const Color(0xFFAB2F45),
      const Color(0xFFF8E6EB),
      const Color(0xFFC17587),
    );
    _expectStatus(
      dark.danger,
      const Color(0xFFF2A9B7),
      const Color(0xFF3B252E),
      const Color(0xFFA4687B),
    );
    _expectStatus(
      light.info,
      const Color(0xFF245B9B),
      const Color(0xFFE4EDF8),
      const Color(0xFF7093BC),
    );
    _expectStatus(
      dark.info,
      const Color(0xFFA9CAFA),
      const Color(0xFF233248),
      const Color(0xFF607FA8),
    );
  });

  test('geometry and motion constants match Moru', () {
    expect(
      [
        MoruSpacing.xs,
        MoruSpacing.sm,
        MoruSpacing.md,
        MoruSpacing.lg,
        MoruSpacing.xl,
        MoruSpacing.xxl,
        MoruSpacing.xxxl,
        MoruSpacing.xxxxl,
      ],
      [4, 8, 12, 16, 24, 32, 48, 64],
    );
    expect(
      [
        MoruRadius.control,
        MoruRadius.floating,
        MoruRadius.panel,
        MoruRadius.feature,
      ],
      [14, 20, 22, 28],
    );
    expect(
      [
        MoruControlSize.compact,
        MoruControlSize.touch,
        MoruControlSize.choiceRow,
      ],
      [36, 44, 48],
    );
    expect(
      [
        MoruBreakpoint.minimum,
        MoruBreakpoint.medium,
        MoruBreakpoint.expanded,
        MoruBreakpoint.wide,
        MoruBreakpoint.extraLarge,
      ],
      [320, 600, 840, 1200, 1600],
    );
    expect(MoruBreakpoint.containerMax, 1280);
    expect(MoruBreakpoint.readingMax, 980);
    expect(MoruMotion.fast, const Duration(milliseconds: 150));
    expect(MoruMotion.base, const Duration(milliseconds: 220));
    expect(MoruMotion.entrance, const Duration(milliseconds: 280));
    expect(
      MoruMotion.enter,
      isA<Cubic>()
          .having((curve) => curve.a, 'x1', closeTo(0.16, 0.0001))
          .having((curve) => curve.b, 'y1', 1)
          .having((curve) => curve.c, 'x2', closeTo(0.3, 0.0001))
          .having((curve) => curve.d, 'y2', 1),
    );
    expect(
      MoruMotion.exit,
      isA<Cubic>()
          .having((curve) => curve.a, 'x1', closeTo(0.4, 0.0001))
          .having((curve) => curve.b, 'y1', 0)
          .having((curve) => curve.c, 'x2', 1)
          .having((curve) => curve.d, 'y2', 1),
    );
    expect(
      MoruMotion.standard,
      isA<Cubic>()
          .having((curve) => curve.a, 'x1', closeTo(0.2, 0.0001))
          .having((curve) => curve.b, 'y1', 0)
          .having((curve) => curve.c, 'x2', 0)
          .having((curve) => curve.d, 'y2', 1),
    );
  });
}

void _expectStatus(
  MoruStatusTokens status,
  Color text,
  Color surface,
  Color border,
) {
  expect(status.text, text);
  expect(status.surface, surface);
  expect(status.border, border);
}
