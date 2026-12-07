import 'package:flutter/material.dart';

@immutable
class QuietEditorialStatusTokens {
  const QuietEditorialStatusTokens({
    required this.text,
    required this.surface,
    required this.border,
  });

  final Color text;
  final Color surface;
  final Color border;

  QuietEditorialStatusTokens copyWith({
    Color? text,
    Color? surface,
    Color? border,
  }) => QuietEditorialStatusTokens(
    text: text ?? this.text,
    surface: surface ?? this.surface,
    border: border ?? this.border,
  );

  QuietEditorialStatusTokens lerp(QuietEditorialStatusTokens other, double t) =>
      QuietEditorialStatusTokens(
        text: Color.lerp(text, other.text, t)!,
        surface: Color.lerp(surface, other.surface, t)!,
        border: Color.lerp(border, other.border, t)!,
      );
}

@immutable
class QuietEditorialTokens extends ThemeExtension<QuietEditorialTokens> {
  const QuietEditorialTokens({
    required this.canvas,
    required this.surface,
    required this.textPrimary,
    required this.textSecondary,
    required this.textMuted,
    required this.borderSubtle,
    required this.borderStrong,
    required this.hover,
    required this.selection,
    required this.focus,
    required this.codeSurface,
    required this.success,
    required this.warning,
    required this.danger,
    required this.info,
  });

  static const light = QuietEditorialTokens(
    canvas: Color(0xfffdfdfc),
    surface: Color(0xffffffff),
    textPrimary: Color(0xff111111),
    textSecondary: Color(0xff5e5e5e),
    textMuted: Color(0xff737373),
    borderSubtle: Color(0xffebebea),
    borderStrong: Color(0xff737373),
    hover: Color(0xfff3f3f1),
    selection: Color(0xffe8e8e4),
    focus: Color(0xff315ddb),
    codeSurface: Color(0xfff4f4f2),
    success: QuietEditorialStatusTokens(
      text: Color(0xff216447),
      surface: Color(0xffe4f1e9),
      border: Color(0xff6c9c80),
    ),
    warning: QuietEditorialStatusTokens(
      text: Color(0xff795011),
      surface: Color(0xfff5ecd9),
      border: Color(0xffac8a4b),
    ),
    danger: QuietEditorialStatusTokens(
      text: Color(0xffab2f45),
      surface: Color(0xfff8e6eb),
      border: Color(0xffc17587),
    ),
    info: QuietEditorialStatusTokens(
      text: Color(0xff245b9b),
      surface: Color(0xffe4edf8),
      border: Color(0xff7093bc),
    ),
  );

  static const dark = QuietEditorialTokens(
    canvas: Color(0xff151515),
    surface: Color(0xff202020),
    textPrimary: Color(0xfff4f4f2),
    textSecondary: Color(0xffc6c6c2),
    textMuted: Color(0xffb1b1ad),
    borderSubtle: Color(0xff555550),
    borderStrong: Color(0xffb1b1ad),
    hover: Color(0xff292927),
    selection: Color(0xff474742),
    focus: Color(0xff9ab8ff),
    codeSurface: Color(0xff242422),
    success: QuietEditorialStatusTokens(
      text: Color(0xff9bd8b4),
      surface: Color(0xff20362b),
      border: Color(0xff5a8e6b),
    ),
    warning: QuietEditorialStatusTokens(
      text: Color(0xffebcd91),
      surface: Color(0xff3b311f),
      border: Color(0xffa58c57),
    ),
    danger: QuietEditorialStatusTokens(
      text: Color(0xfff2a9b7),
      surface: Color(0xff3b252e),
      border: Color(0xffa4687b),
    ),
    info: QuietEditorialStatusTokens(
      text: Color(0xffa9cafa),
      surface: Color(0xff233248),
      border: Color(0xff607fa8),
    ),
  );

  static QuietEditorialTokens forBrightness(Brightness brightness) =>
      brightness == Brightness.dark ? dark : light;

  static QuietEditorialTokens of(BuildContext context) {
    final tokens = Theme.of(context).extension<QuietEditorialTokens>();
    if (tokens == null) {
      throw FlutterError(
        'QuietEditorialTokens.of() called without a QuietEditorialTheme.',
      );
    }
    return tokens;
  }

  final Color canvas;
  final Color surface;
  final Color textPrimary;
  final Color textSecondary;
  final Color textMuted;
  final Color borderSubtle;
  final Color borderStrong;
  final Color hover;
  final Color selection;
  final Color focus;
  final Color codeSurface;
  final QuietEditorialStatusTokens success;
  final QuietEditorialStatusTokens warning;
  final QuietEditorialStatusTokens danger;
  final QuietEditorialStatusTokens info;

  @override
  QuietEditorialTokens copyWith({
    Color? canvas,
    Color? surface,
    Color? textPrimary,
    Color? textSecondary,
    Color? textMuted,
    Color? borderSubtle,
    Color? borderStrong,
    Color? hover,
    Color? selection,
    Color? focus,
    Color? codeSurface,
    QuietEditorialStatusTokens? success,
    QuietEditorialStatusTokens? warning,
    QuietEditorialStatusTokens? danger,
    QuietEditorialStatusTokens? info,
  }) => QuietEditorialTokens(
    canvas: canvas ?? this.canvas,
    surface: surface ?? this.surface,
    textPrimary: textPrimary ?? this.textPrimary,
    textSecondary: textSecondary ?? this.textSecondary,
    textMuted: textMuted ?? this.textMuted,
    borderSubtle: borderSubtle ?? this.borderSubtle,
    borderStrong: borderStrong ?? this.borderStrong,
    hover: hover ?? this.hover,
    selection: selection ?? this.selection,
    focus: focus ?? this.focus,
    codeSurface: codeSurface ?? this.codeSurface,
    success: success ?? this.success,
    warning: warning ?? this.warning,
    danger: danger ?? this.danger,
    info: info ?? this.info,
  );

  @override
  QuietEditorialTokens lerp(covariant QuietEditorialTokens? other, double t) {
    if (other == null) return this;
    return QuietEditorialTokens(
      canvas: Color.lerp(canvas, other.canvas, t)!,
      surface: Color.lerp(surface, other.surface, t)!,
      textPrimary: Color.lerp(textPrimary, other.textPrimary, t)!,
      textSecondary: Color.lerp(textSecondary, other.textSecondary, t)!,
      textMuted: Color.lerp(textMuted, other.textMuted, t)!,
      borderSubtle: Color.lerp(borderSubtle, other.borderSubtle, t)!,
      borderStrong: Color.lerp(borderStrong, other.borderStrong, t)!,
      hover: Color.lerp(hover, other.hover, t)!,
      selection: Color.lerp(selection, other.selection, t)!,
      focus: Color.lerp(focus, other.focus, t)!,
      codeSurface: Color.lerp(codeSurface, other.codeSurface, t)!,
      success: success.lerp(other.success, t),
      warning: warning.lerp(other.warning, t),
      danger: danger.lerp(other.danger, t),
      info: info.lerp(other.info, t),
    );
  }
}

abstract final class QuietEditorialTheme {
  static const fontFamily = 'Inter';

  static List<FontVariation> fontVariationsFor(
    double size,
    FontWeight weight,
  ) => [
    FontVariation('opsz', size.clamp(14, 32).toDouble()),
    FontVariation('wght', weight.value.toDouble()),
  ];

  static TextStyle? withWeight(TextStyle? style, FontWeight weight) {
    if (style == null) return null;
    return style.copyWith(
      fontWeight: weight,
      fontVariations: fontVariationsFor(style.fontSize ?? 14, weight),
    );
  }

  static ButtonStyle textLinkStyle(BuildContext context) {
    final tokens = QuietEditorialTokens.of(context);
    final baseTextStyle = Theme.of(context).textTheme.bodySmall;
    return ButtonStyle(
      alignment: Alignment.centerLeft,
      minimumSize: const WidgetStatePropertyAll(Size(44, 44)),
      padding: const WidgetStatePropertyAll(EdgeInsets.zero),
      foregroundColor: WidgetStateProperty.resolveWith((states) {
        return states.contains(WidgetState.hovered) ||
                states.contains(WidgetState.focused) ||
                states.contains(WidgetState.pressed)
            ? tokens.textPrimary
            : tokens.textSecondary;
      }),
      textStyle: WidgetStateProperty.resolveWith((states) {
        final active =
            states.contains(WidgetState.hovered) ||
            states.contains(WidgetState.focused) ||
            states.contains(WidgetState.pressed);
        return baseTextStyle?.copyWith(
          decoration: active ? TextDecoration.underline : TextDecoration.none,
          decorationThickness: 0.55,
          decorationColor: tokens.textPrimary,
        );
      }),
      side: const WidgetStatePropertyAll(BorderSide.none),
      overlayColor: const WidgetStatePropertyAll(Colors.transparent),
      splashFactory: NoSplash.splashFactory,
    );
  }

  static ThemeData build(Brightness brightness) {
    final tokens = QuietEditorialTokens.forBrightness(brightness);
    final colorScheme = brightness == Brightness.dark
        ? ColorScheme.dark(
            primary: tokens.textPrimary,
            onPrimary: tokens.canvas,
            primaryContainer: tokens.hover,
            onPrimaryContainer: tokens.textPrimary,
            secondary: tokens.textSecondary,
            onSecondary: tokens.canvas,
            secondaryContainer: tokens.selection,
            onSecondaryContainer: tokens.textPrimary,
            tertiary: tokens.focus,
            onTertiary: tokens.canvas,
            tertiaryContainer: tokens.hover,
            onTertiaryContainer: tokens.textPrimary,
            error: tokens.danger.text,
            onError: tokens.danger.surface,
            errorContainer: tokens.danger.surface,
            onErrorContainer: tokens.danger.text,
            surface: tokens.surface,
            onSurface: tokens.textPrimary,
            surfaceContainerHighest: tokens.hover,
            surfaceContainerHigh: tokens.surface,
            surfaceContainer: tokens.surface,
            surfaceContainerLow: tokens.canvas,
            surfaceContainerLowest: tokens.canvas,
            onSurfaceVariant: tokens.textSecondary,
            outline: tokens.borderStrong,
            outlineVariant: tokens.borderSubtle,
            inverseSurface: tokens.textPrimary,
            onInverseSurface: tokens.canvas,
            inversePrimary: tokens.focus,
            surfaceTint: Colors.transparent,
            shadow: Colors.transparent,
          )
        : ColorScheme.light(
            primary: tokens.textPrimary,
            onPrimary: tokens.canvas,
            primaryContainer: tokens.hover,
            onPrimaryContainer: tokens.textPrimary,
            secondary: tokens.textSecondary,
            onSecondary: tokens.canvas,
            secondaryContainer: tokens.selection,
            onSecondaryContainer: tokens.textPrimary,
            tertiary: tokens.focus,
            onTertiary: tokens.canvas,
            tertiaryContainer: tokens.hover,
            onTertiaryContainer: tokens.textPrimary,
            error: tokens.danger.text,
            onError: tokens.danger.surface,
            errorContainer: tokens.danger.surface,
            onErrorContainer: tokens.danger.text,
            surface: tokens.surface,
            onSurface: tokens.textPrimary,
            surfaceContainerHighest: tokens.hover,
            surfaceContainerHigh: tokens.surface,
            surfaceContainer: tokens.surface,
            surfaceContainerLow: tokens.canvas,
            surfaceContainerLowest: tokens.canvas,
            onSurfaceVariant: tokens.textSecondary,
            outline: tokens.borderStrong,
            outlineVariant: tokens.borderSubtle,
            inverseSurface: tokens.textPrimary,
            onInverseSurface: tokens.canvas,
            inversePrimary: tokens.focus,
            surfaceTint: Colors.transparent,
            shadow: Colors.transparent,
          );

    final baseTextTheme =
        ThemeData(
          useMaterial3: true,
          brightness: brightness,
          colorScheme: colorScheme,
          fontFamily: fontFamily,
        ).textTheme.apply(
          fontFamily: fontFamily,
          bodyColor: tokens.textPrimary,
          displayColor: tokens.textPrimary,
        );

    TextStyle? style(
      TextStyle? base, {
      required double size,
      required double height,
      required FontWeight weight,
      Color? color,
      double? letterSpacing,
    }) => base?.copyWith(
      fontFamily: fontFamily,
      fontSize: size,
      height: height,
      fontWeight: weight,
      fontVariations: fontVariationsFor(size, weight),
      color: color,
      letterSpacing: letterSpacing,
    );

    final textTheme = baseTextTheme.copyWith(
      displayLarge: style(
        baseTextTheme.displayLarge,
        size: 30,
        height: 1.2,
        weight: FontWeight.w600,
        letterSpacing: -0.8,
      ),
      displayMedium: style(
        baseTextTheme.displayMedium,
        size: 24,
        height: 1.25,
        weight: FontWeight.w600,
        letterSpacing: -0.5,
      ),
      displaySmall: style(
        baseTextTheme.displaySmall,
        size: 18,
        height: 1.35,
        weight: FontWeight.w600,
        letterSpacing: -0.3,
      ),
      headlineLarge: style(
        baseTextTheme.headlineLarge,
        size: 24,
        height: 1.3,
        weight: FontWeight.w600,
        letterSpacing: -0.5,
      ),
      headlineMedium: style(
        baseTextTheme.headlineMedium,
        size: 20,
        height: 1.35,
        weight: FontWeight.w600,
      ),
      headlineSmall: style(
        baseTextTheme.headlineSmall,
        size: 16,
        height: 1.45,
        weight: FontWeight.w600,
      ),
      titleLarge: style(
        baseTextTheme.titleLarge,
        size: 14,
        height: 20 / 14,
        weight: FontWeight.w500,
        letterSpacing: -0.09,
      ),
      titleMedium: style(
        baseTextTheme.titleMedium,
        size: 14,
        height: 20 / 14,
        weight: FontWeight.w500,
        letterSpacing: -0.09,
      ),
      titleSmall: style(
        baseTextTheme.titleSmall,
        size: 13,
        height: 18 / 13,
        weight: FontWeight.w500,
      ),
      bodyLarge: style(
        baseTextTheme.bodyLarge,
        size: 14,
        height: 20 / 14,
        weight: FontWeight.w400,
      ),
      bodyMedium: style(
        baseTextTheme.bodyMedium,
        size: 14,
        height: 20 / 14,
        weight: FontWeight.w400,
      ),
      bodySmall: style(
        baseTextTheme.bodySmall,
        size: 12,
        height: 18 / 12,
        weight: FontWeight.w400,
        color: tokens.textSecondary,
      ),
      labelLarge: style(
        baseTextTheme.labelLarge,
        size: 13,
        height: 18 / 13,
        weight: FontWeight.w500,
      ),
      labelMedium: style(
        baseTextTheme.labelMedium,
        size: 12,
        height: 17 / 12,
        weight: FontWeight.w500,
      ),
      labelSmall: style(
        baseTextTheme.labelSmall,
        size: 12,
        height: 17 / 12,
        weight: FontWeight.w400,
        color: tokens.textMuted,
      ),
    );

    ButtonStyle buttonStyle({bool filled = false}) => ButtonStyle(
      minimumSize: const WidgetStatePropertyAll(Size(44, 44)),
      padding: const WidgetStatePropertyAll(
        EdgeInsets.symmetric(horizontal: 4, vertical: 4),
      ),
      textStyle: WidgetStatePropertyAll(
        withWeight(
          textTheme.labelLarge,
          filled ? FontWeight.w600 : FontWeight.w500,
        ),
      ),
      foregroundColor: WidgetStateProperty.resolveWith<Color?>((states) {
        if (states.contains(WidgetState.disabled)) return tokens.textMuted;
        if (filled) return tokens.canvas;
        if (states.contains(WidgetState.hovered) ||
            states.contains(WidgetState.focused) ||
            states.contains(WidgetState.pressed)) {
          return tokens.textPrimary;
        }
        return tokens.textSecondary;
      }),
      backgroundColor: WidgetStateProperty.resolveWith<Color?>((states) {
        if (!filled) return Colors.transparent;
        return states.contains(WidgetState.disabled)
            ? tokens.borderSubtle
            : tokens.textPrimary;
      }),
      side: WidgetStateProperty.resolveWith<BorderSide?>((states) {
        if (states.contains(WidgetState.focused)) {
          return BorderSide(color: tokens.focus, width: 1.5);
        }
        return BorderSide.none;
      }),
      shape: const WidgetStatePropertyAll(
        RoundedRectangleBorder(
          borderRadius: BorderRadius.all(Radius.circular(2)),
        ),
      ),
      overlayColor: const WidgetStatePropertyAll(Colors.transparent),
      elevation: const WidgetStatePropertyAll(0),
      shadowColor: const WidgetStatePropertyAll(Colors.transparent),
      surfaceTintColor: const WidgetStatePropertyAll(Colors.transparent),
      animationDuration: Duration.zero,
    );

    final fieldBorder = UnderlineInputBorder(
      borderSide: BorderSide(color: tokens.borderStrong),
    );
    final focusedFieldBorder = UnderlineInputBorder(
      borderSide: BorderSide(color: tokens.focus, width: 2),
    );

    const platforms = <TargetPlatform>{
      TargetPlatform.android,
      TargetPlatform.fuchsia,
      TargetPlatform.iOS,
      TargetPlatform.linux,
      TargetPlatform.macOS,
      TargetPlatform.windows,
    };

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: tokens.canvas,
      canvasColor: tokens.canvas,
      fontFamily: fontFamily,
      textTheme: textTheme,
      extensions: <ThemeExtension<dynamic>>[tokens],
      pageTransitionsTheme: PageTransitionsTheme(
        builders: {
          for (final platform in platforms)
            platform: const QuietEditorialPageTransitionsBuilder(),
        },
      ),
      splashFactory: NoSplash.splashFactory,
      focusColor: Colors.transparent,
      hoverColor: Colors.transparent,
      dividerColor: tokens.borderSubtle,
      textSelectionTheme: TextSelectionThemeData(
        cursorColor: tokens.textPrimary,
        selectionColor: tokens.selection,
        selectionHandleColor: tokens.focus,
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: tokens.canvas,
        foregroundColor: tokens.textPrimary,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        titleTextStyle: textTheme.titleLarge,
      ),
      dividerTheme: DividerThemeData(
        color: tokens.borderSubtle,
        thickness: 1,
        space: 1,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: false,
        fillColor: tokens.surface,
        border: fieldBorder,
        enabledBorder: fieldBorder,
        focusedBorder: focusedFieldBorder,
        errorBorder: UnderlineInputBorder(
          borderSide: BorderSide(color: tokens.danger.text),
        ),
        focusedErrorBorder: UnderlineInputBorder(
          borderSide: BorderSide(color: tokens.danger.text, width: 2),
        ),
        contentPadding: const EdgeInsets.symmetric(horizontal: 0, vertical: 10),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: buttonStyle(filled: true),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: buttonStyle(filled: true),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(style: buttonStyle()),
      textButtonTheme: TextButtonThemeData(style: buttonStyle()),
      iconButtonTheme: IconButtonThemeData(
        style: ButtonStyle(
          minimumSize: const WidgetStatePropertyAll(Size(44, 44)),
          foregroundColor: WidgetStateProperty.resolveWith<Color?>((states) {
            if (states.contains(WidgetState.disabled)) return tokens.textMuted;
            if (states.contains(WidgetState.hovered) ||
                states.contains(WidgetState.focused) ||
                states.contains(WidgetState.pressed)) {
              return tokens.textPrimary;
            }
            return tokens.textSecondary;
          }),
          shape: const WidgetStatePropertyAll(
        RoundedRectangleBorder(
          borderRadius: BorderRadius.all(Radius.circular(2)),
        ),
      ),
          side: WidgetStateProperty.resolveWith<BorderSide?>((states) {
            if (states.contains(WidgetState.focused)) {
              return BorderSide(color: tokens.focus, width: 2);
            }
            return BorderSide.none;
          }),
          overlayColor: const WidgetStatePropertyAll(Colors.transparent),
          animationDuration: Duration.zero,
        ),
      ),
      popupMenuTheme: PopupMenuThemeData(
        color: tokens.canvas,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        shadowColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.zero,
          side: BorderSide(color: tokens.borderSubtle),
        ),
        textStyle: textTheme.bodySmall,
      ),
      cardTheme: CardThemeData(
        elevation: 0,
        color: tokens.surface,
        shadowColor: Colors.transparent,
        surfaceTintColor: Colors.transparent,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.all(Radius.circular(2)),
        ),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: tokens.surface,
        selectedColor: tokens.selection,
        side: BorderSide(color: tokens.borderSubtle),
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.all(Radius.circular(2)),
        ),
        labelStyle: textTheme.bodySmall?.copyWith(color: tokens.textPrimary),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: tokens.surface,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.all(Radius.circular(2)),
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: tokens.textPrimary,
        contentTextStyle: textTheme.bodyMedium?.copyWith(color: tokens.canvas),
        behavior: SnackBarBehavior.floating,
        elevation: 0,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.all(Radius.circular(2)),
        ),
      ),
      tooltipTheme: TooltipThemeData(
        decoration: BoxDecoration(
          color: tokens.textPrimary,
          borderRadius: BorderRadius.circular(2),
        ),
        textStyle: textTheme.bodySmall?.copyWith(color: tokens.canvas),
      ),
    );
  }
}

class QuietEditorialPageTransitionsBuilder extends PageTransitionsBuilder {
  const QuietEditorialPageTransitionsBuilder();

  @override
  Widget buildTransitions<T>(
    Route<T> route,
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    if (MediaQuery.of(context).disableAnimations) return child;
    return FadeTransition(opacity: animation, child: child);
  }
}
