import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_neumorphic_studio/components/neumorphic/core/core.dart';
import 'package:google_fonts/google_fonts.dart';

import '../widgets/motion.dart';
import '../widgets/neumorphic_surface.dart';
import '../widgets/neumorphic_theme_extension.dart';
import 'moru_tokens.dart';

abstract final class MoruTheme {
  static TextStyle codeTextStyle({required Color color}) =>
      GoogleFonts.jetBrainsMono(color: color);

  static ThemeData build(Brightness brightness) {
    final colors = MoruTokens.colorsFor(brightness);
    final isDark = brightness == Brightness.dark;
    final neumorphicStyle = isDark
        ? NeumorphicStyle.dark(
            distance: 6,
            blur: 14,
            borderRadius: MoruRadius.panel,
          )
        : NeumorphicStyle.light(
            distance: 6,
            blur: 14,
            borderRadius: MoruRadius.panel,
          );
    final baseTextTheme = GoogleFonts.nunitoTextTheme(
      isDark ? ThemeData.dark().textTheme : ThemeData.light().textTheme,
    );
    final textTheme = baseTextTheme.copyWith(
      displayLarge: baseTextTheme.displayLarge?.copyWith(
        fontWeight: FontWeight.w700,
        fontSize: 48,
        height: 1.2,
        color: colors.textPrimary,
      ),
      displayMedium: baseTextTheme.displayMedium?.copyWith(
        fontWeight: FontWeight.w700,
        fontSize: 40,
        height: 1.2,
        color: colors.textPrimary,
      ),
      headlineLarge: baseTextTheme.headlineLarge?.copyWith(
        fontWeight: FontWeight.w700,
        fontSize: 32,
        height: 1.3,
        color: colors.textPrimary,
      ),
      headlineMedium: baseTextTheme.headlineMedium?.copyWith(
        fontWeight: FontWeight.w700,
        fontSize: 24,
        height: 1.3,
        color: colors.textPrimary,
      ),
      headlineSmall: baseTextTheme.headlineSmall?.copyWith(
        fontWeight: FontWeight.w700,
        fontSize: 24,
        height: 1.3,
        color: colors.textPrimary,
      ),
      titleLarge: baseTextTheme.titleLarge?.copyWith(
        fontWeight: FontWeight.w600,
        fontSize: 18,
        height: 1.4,
        color: colors.textPrimary,
      ),
      titleMedium: baseTextTheme.titleMedium?.copyWith(
        fontWeight: FontWeight.w600,
        fontSize: 16,
        height: 1.5,
        color: colors.textPrimary,
      ),
      titleSmall: baseTextTheme.titleSmall?.copyWith(
        fontWeight: FontWeight.w600,
        fontSize: 13,
        height: 1.5,
        color: colors.textPrimary,
      ),
      bodyLarge: baseTextTheme.bodyLarge?.copyWith(
        fontWeight: FontWeight.w400,
        fontSize: 16,
        height: 1.5,
        color: colors.textPrimary,
      ),
      bodyMedium: baseTextTheme.bodyMedium?.copyWith(
        fontWeight: FontWeight.w400,
        fontSize: 16,
        height: 1.5,
        color: colors.textPrimary,
      ),
      bodySmall: baseTextTheme.bodySmall?.copyWith(
        fontWeight: FontWeight.w500,
        fontSize: 12,
        height: 1.5,
        color: colors.textSecondary,
      ),
      labelLarge: baseTextTheme.labelLarge?.copyWith(
        fontWeight: FontWeight.w600,
        fontSize: 13,
        height: 1.5,
        color: colors.textPrimary,
      ),
      labelMedium: baseTextTheme.labelMedium?.copyWith(
        fontWeight: FontWeight.w600,
        fontSize: 13,
        height: 1.5,
        color: colors.textPrimary,
      ),
      labelSmall: baseTextTheme.labelSmall?.copyWith(
        fontWeight: FontWeight.w500,
        fontSize: 12,
        height: 1.5,
        color: colors.textSecondary,
      ),
    );
    final raisedButtonStyle = NeumorphicStyle(
      distance: 3,
      blur: 6,
      lightIntensity: neumorphicStyle.lightIntensity,
      darkIntensity: neumorphicStyle.darkIntensity,
      borderRadius: MoruRadius.control,
    );
    final insetButtonStyle = raisedButtonStyle.copyWith(distance: 2, blur: 5);

    ButtonStyle neumorphicButtonStyle({required bool primary}) {
      final baseColor = primary ? colors.brand : colors.surface;
      final foregroundColor = primary ? colors.onBrand : colors.textPrimary;
      return ButtonStyle(
        backgroundColor: WidgetStatePropertyAll(baseColor),
        foregroundColor: WidgetStatePropertyAll(foregroundColor),
        elevation: const WidgetStatePropertyAll(0),
        shadowColor: const WidgetStatePropertyAll(Colors.transparent),
        surfaceTintColor: const WidgetStatePropertyAll(Colors.transparent),
        padding: const WidgetStatePropertyAll(
          EdgeInsets.symmetric(horizontal: 18, vertical: 14),
        ),
        shape: const WidgetStatePropertyAll(
          RoundedRectangleBorder(
            borderRadius: BorderRadius.all(Radius.circular(MoruRadius.control)),
          ),
        ),
        side: WidgetStatePropertyAll(BorderSide(color: colors.controlBorder)),
        overlayColor: WidgetStatePropertyAll(
          colors.brand.withValues(alpha: isDark ? 0.12 : 0.08),
        ),
        backgroundBuilder: (context, states, child) {
          final pressed =
              states.contains(WidgetState.pressed) ||
              states.contains(WidgetState.selected);
          final disabled = states.contains(WidgetState.disabled);
          final style = pressed ? insetButtonStyle : raisedButtonStyle;
          return AnimatedContainer(
            duration: motionDuration(context, MoruMotion.fast),
            decoration: BoxDecoration(
              color: disabled ? baseColor.withValues(alpha: 0.62) : baseColor,
              borderRadius: BorderRadius.circular(MoruRadius.control),
              border: Border.all(color: colors.rim),
              boxShadow: pressed
                  ? NeumorphicShadowBuilder.buildInset(
                      distance: style.distance,
                      blur: style.blur,
                      lightIntensity: style.lightIntensity,
                      darkIntensity: style.darkIntensity,
                      lightColor: colors.insetLight,
                      darkColor: colors.insetShade,
                    ).cast<BoxShadow>()
                  : <BoxShadow>[
                      BoxShadow(
                        color: colors.shadowLight,
                        offset: Offset(-style.distance, -style.distance),
                        blurRadius: style.blur,
                      ),
                      BoxShadow(
                        color: colors.shadowShade,
                        offset: Offset(style.distance, style.distance),
                        blurRadius: style.blur,
                      ),
                    ],
            ),
            child: child,
          );
        },
      );
    }

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      scaffoldBackgroundColor: colors.canvas,
      colorScheme: ColorScheme(
        brightness: brightness,
        primary: colors.brand,
        onPrimary: colors.onBrand,
        secondary: colors.brandHover,
        onSecondary: colors.onBrand,
        error: colors.danger.text,
        onError: colors.danger.surface,
        surface: colors.surface,
        onSurface: colors.textPrimary,
        surfaceContainerHighest: colors.subtle,
        surfaceContainerLow: colors.surface,
        surfaceContainerLowest: colors.canvas,
        primaryContainer: colors.brandSoft,
        onPrimaryContainer: colors.brand,
        errorContainer: colors.danger.surface,
        onErrorContainer: colors.danger.text,
        onSurfaceVariant: colors.textSecondary,
        outline: colors.controlBorder,
        outlineVariant: colors.border,
      ),
      textTheme: textTheme,
      dividerColor: colors.border,
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: colors.subtle,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(MoruRadius.control),
          borderSide: BorderSide(color: colors.controlBorder),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(MoruRadius.control),
          borderSide: BorderSide(color: colors.controlBorder),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(MoruRadius.control),
          borderSide: BorderSide(color: colors.brand, width: 1.5),
        ),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 14,
          vertical: 13,
        ),
        isDense: true,
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: neumorphicButtonStyle(
          primary: true,
        ).copyWith(textStyle: WidgetStatePropertyAll(textTheme.labelLarge)),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: neumorphicButtonStyle(
          primary: false,
        ).copyWith(textStyle: WidgetStatePropertyAll(textTheme.labelLarge)),
      ),
      textButtonTheme: TextButtonThemeData(
        style: ButtonStyle(
          foregroundColor: WidgetStatePropertyAll(colors.textPrimary),
          shape: const WidgetStatePropertyAll(
            RoundedRectangleBorder(
              borderRadius: BorderRadius.all(
                Radius.circular(MoruRadius.control),
              ),
            ),
          ),
          backgroundBuilder: (context, states, child) {
            final pressed = states.contains(WidgetState.pressed);
            return AnimatedContainer(
              duration: motionDuration(context, MoruMotion.fast),
              decoration: NeumorphicTokens.decoration(
                context,
                radius: MoruRadius.control,
                depth: pressed ? 1 : 2,
                inset: pressed,
              ),
              child: child,
            );
          },
        ),
      ),
      iconButtonTheme: IconButtonThemeData(
        style: ButtonStyle(
          foregroundColor: WidgetStatePropertyAll(colors.textPrimary),
          backgroundColor: WidgetStatePropertyAll(colors.surface),
          minimumSize: const WidgetStatePropertyAll(
            Size(MoruControlSize.touch, MoruControlSize.touch),
          ),
          shape: const WidgetStatePropertyAll(
            RoundedRectangleBorder(
              borderRadius: BorderRadius.all(
                Radius.circular(MoruRadius.control),
              ),
            ),
          ),
          backgroundBuilder: (context, states, child) {
            final pressed = states.contains(WidgetState.pressed);
            return AnimatedContainer(
              duration: motionDuration(context, MoruMotion.fast),
              decoration: NeumorphicTokens.decoration(
                context,
                radius: MoruRadius.control,
                depth: pressed ? 1 : 3,
                inset: pressed,
              ),
              child: child,
            );
          },
        ),
      ),
      segmentedButtonTheme: SegmentedButtonThemeData(
        style: ButtonStyle(
          shape: const WidgetStatePropertyAll(
            RoundedRectangleBorder(
              borderRadius: BorderRadius.all(
                Radius.circular(MoruRadius.control),
              ),
            ),
          ),
          textStyle: WidgetStatePropertyAll(textTheme.bodySmall),
          backgroundBuilder: (context, states, child) {
            final selected = states.contains(WidgetState.selected);
            return AnimatedContainer(
              duration: motionDuration(context, MoruMotion.fast),
              decoration: NeumorphicTokens.decoration(
                context,
                radius: MoruRadius.control,
                depth: selected ? 1.5 : 3,
                inset: selected,
                color: selected ? colors.brandSoft : null,
              ),
              child: child,
            );
          },
        ),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: colors.surface,
        selectedColor: colors.brandSoft,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(MoruRadius.control),
        ),
        side: BorderSide(color: colors.controlBorder),
        labelStyle: textTheme.bodySmall?.copyWith(
          fontWeight: FontWeight.w600,
          color: colors.textPrimary,
        ),
      ),
      cardTheme: CardThemeData(
        elevation: 0,
        color: colors.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(MoruRadius.panel),
        ),
        shadowColor: Colors.transparent,
      ),
      extensions: <ThemeExtension<dynamic>>[
        NeumorphicThemeExtension(
          surfaceColor: colors.surface,
          insetColor: colors.subtle,
          outlineColor: colors.border,
          shadowLightColor: colors.shadowLight,
          shadowShadeColor: colors.shadowShade,
          insetLightColor: colors.insetLight,
          insetShadeColor: colors.insetShade,
          rimColor: colors.rim,
          style: neumorphicStyle,
        ),
      ],
      scrollbarTheme: ScrollbarThemeData(
        thumbVisibility: const WidgetStatePropertyAll(false),
        thickness: const WidgetStatePropertyAll(5),
        radius: const Radius.circular(MoruRadius.control),
        thumbColor: WidgetStatePropertyAll(
          colors.textSecondary.withValues(alpha: 0.5),
        ),
        trackColor: const WidgetStatePropertyAll(Colors.transparent),
        trackBorderColor: const WidgetStatePropertyAll(Colors.transparent),
      ),
      pageTransitionsTheme: const PageTransitionsTheme(
        builders: {
          TargetPlatform.windows: FadeUpwardsPageTransitionsBuilder(),
          TargetPlatform.linux: FadeUpwardsPageTransitionsBuilder(),
          TargetPlatform.macOS: CupertinoPageTransitionsBuilder(),
          TargetPlatform.iOS: CupertinoPageTransitionsBuilder(),
          TargetPlatform.android: FadeUpwardsPageTransitionsBuilder(),
        },
      ),
    );
  }
}
