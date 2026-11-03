import 'package:flutter/material.dart';

@immutable
class EditorialStyle extends ThemeExtension<EditorialStyle> {
  const EditorialStyle({
    required this.paper,
    required this.ink,
    required this.accent,
    required this.secondaryAccent,
    required this.darkOlive,
    required this.muted,
  });

  final Color paper;
  final Color ink;
  final Color accent;
  final Color secondaryAccent;
  final Color darkOlive;
  final Color muted;

  /// Acid lime. Kept separate from [accent] so legacy surfaces can keep their
  /// deep green while editorial chapters use the reference lime.
  Color get lime => const Color(0xffd2ff00);
  Color get onLime => const Color(0xff111112);

  @override
  EditorialStyle copyWith({
    Color? paper,
    Color? ink,
    Color? accent,
    Color? secondaryAccent,
    Color? darkOlive,
    Color? muted,
  }) => EditorialStyle(
    paper: paper ?? this.paper,
    ink: ink ?? this.ink,
    accent: accent ?? this.accent,
    secondaryAccent: secondaryAccent ?? this.secondaryAccent,
    darkOlive: darkOlive ?? this.darkOlive,
    muted: muted ?? this.muted,
  );

  @override
  EditorialStyle lerp(covariant EditorialStyle? other, double t) =>
      other == null
      ? this
      : EditorialStyle(
          paper: Color.lerp(paper, other.paper, t)!,
          ink: Color.lerp(ink, other.ink, t)!,
          accent: Color.lerp(accent, other.accent, t)!,
          secondaryAccent: Color.lerp(
            secondaryAccent,
            other.secondaryAccent,
            t,
          )!,
          darkOlive: Color.lerp(darkOlive, other.darkOlive, t)!,
          muted: Color.lerp(muted, other.muted, t)!,
        );
}

abstract final class EditorialTheme {
  static ThemeData build(Brightness brightness) {
    final dark = brightness == Brightness.dark;
    final paper = Color(dark ? 0xff111112 : 0xfff4f4ed);
    final ink = Color(dark ? 0xfff4f4ed : 0xff111112);
    final lime = const Color(0xffd2ff00);
    final darkOlive = const Color(0xff282c20);
    final invertedText = const Color(0xfff4f4ed);
    final muted = Color(dark ? 0xffb4b8a5 : 0xff535450);
    final accent = Color(dark ? 0xffb2c73a : 0xff386b00);
    final line = Color(dark ? 0xff7c8175 : 0xff73766b);
    final scheme = ColorScheme.fromSeed(seedColor: lime, brightness: brightness)
        .copyWith(
          primary: accent,
          onPrimary: dark ? const Color(0xff111112) : invertedText,
          surface: paper,
          onSurface: ink,
          surfaceContainerHighest: darkOlive,
          surfaceContainerHigh: darkOlive,
          secondary: lime,
          onSecondary: const Color(0xff111112),
          primaryContainer: lime,
          onPrimaryContainer: const Color(0xff111112),
          secondaryContainer: darkOlive,
          onSecondaryContainer: invertedText,
          outline: line,
          outlineVariant: line,
        );
    final base = ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: scheme,
      scaffoldBackgroundColor: paper,
      fontFamily: 'Mona Sans',
    );
    final text = base.textTheme.apply(bodyColor: ink, displayColor: ink);
    ButtonStyle buttonStyle({bool filled = false}) => ButtonStyle(
      minimumSize: const WidgetStatePropertyAll(Size(44, 44)),
      padding: const WidgetStatePropertyAll(
        EdgeInsets.symmetric(horizontal: 18, vertical: 14),
      ),
      shape: const WidgetStatePropertyAll(
        RoundedRectangleBorder(
          borderRadius: BorderRadius.all(Radius.circular(3)),
        ),
      ),
      foregroundColor: WidgetStatePropertyAll(
        filled ? const Color(0xff111112) : ink,
      ),
      backgroundColor: WidgetStatePropertyAll(
        filled ? lime : Colors.transparent,
      ),
      overlayColor: WidgetStateProperty.resolveWith(
        (states) => states.contains(WidgetState.focused)
            ? accent.withValues(alpha: .22)
            : accent.withValues(alpha: .08),
      ),
      side: WidgetStateProperty.resolveWith(
        (states) => BorderSide(
          color: states.contains(WidgetState.focused) ? accent : line,
          width: states.contains(WidgetState.focused) ? 3 : 1,
        ),
      ),
      elevation: const WidgetStatePropertyAll(0),
    );
    final displayHeadline = text.displayMedium?.copyWith(
      fontFamily: 'Mona Sans',
      fontVariations: const [FontVariation('opsz', 72)],
      fontWeight: FontWeight.w900,
      letterSpacing: -1.4,
      height: 0.95,
    );
    return base.copyWith(
      extensions: [
        EditorialStyle(
          paper: paper,
          ink: ink,
          accent: accent,
          secondaryAccent: lime,
          darkOlive: darkOlive,
          muted: muted,
        ),
      ],
      textTheme: text.copyWith(
        bodyLarge: text.bodyLarge?.copyWith(
          fontFamily: 'Mona Sans',
          fontVariations: const [FontVariation('opsz', 14)],
          fontSize: 16,
          height: 1.6,
        ),
        bodyMedium: text.bodyMedium?.copyWith(
          fontFamily: 'Mona Sans',
          fontVariations: const [FontVariation('opsz', 14)],
          fontSize: 16,
          height: 1.6,
        ),
        displayLarge: text.displayLarge?.copyWith(
          fontFamily: 'Mona Sans',
          fontWeight: FontWeight.w900,
          fontVariations: const [FontVariation('opsz', 72)],
          letterSpacing: -2.5,
          height: .9,
        ),
        displayMedium: displayHeadline,
        headlineSmall: text.headlineSmall?.copyWith(
          fontFamily: 'Mona Sans',
          fontWeight: FontWeight.w800,
          fontVariations: const [FontVariation('opsz', 72)],
          letterSpacing: -0.8,
        ),
        headlineLarge: text.headlineLarge?.copyWith(
          fontFamily: 'Mona Sans',
          fontWeight: FontWeight.w800,
          fontVariations: const [FontVariation('opsz', 72)],
          letterSpacing: -1.5,
          height: 1.05,
        ),
        headlineMedium: text.headlineMedium?.copyWith(
          fontFamily: 'Mona Sans',
          fontVariations: const [FontVariation('opsz', 72)],
          fontWeight: FontWeight.w800,
          height: 1.08,
        ),
      ),
      textButtonTheme: TextButtonThemeData(style: buttonStyle()),
      outlinedButtonTheme: OutlinedButtonThemeData(style: buttonStyle()),
      filledButtonTheme: FilledButtonThemeData(
        style: buttonStyle(filled: true),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: buttonStyle(filled: true),
      ),
      dividerColor: line,
      focusColor: accent.withValues(alpha: .22),
      inputDecorationTheme: InputDecorationTheme(
        filled: false,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(3),
          borderSide: BorderSide(color: line),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(3),
          borderSide: BorderSide(color: accent, width: 3),
        ),
      ),
    );
  }
}

class EditorialThemeScope extends StatelessWidget {
  const EditorialThemeScope({super.key, required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) => Theme(
    data: EditorialTheme.build(Theme.of(context).brightness),
    child: child,
  );
}
