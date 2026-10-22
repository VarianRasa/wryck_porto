import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:wryck_porto/theme/moru_theme.dart';
import 'package:wryck_porto/theme/moru_tokens.dart';
import 'package:wryck_porto/widgets/document_shell.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  GoogleFonts.config.allowRuntimeFetching = false;

  testWidgets('reduced motion disables shell transitions', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: MoruTheme.build(Brightness.light),
        home: Builder(
          builder: (context) => MediaQuery(
            data: MediaQuery.of(context).copyWith(disableAnimations: true),
            child: DocumentShell(
              sideNavigation: const Text('Side navigation'),
              onDismissNavigation: () {},
              child: const Text('Page content'),
            ),
          ),
        ),
      ),
    );

    final animatedPadding = tester.widget<AnimatedPadding>(
      find.byKey(const ValueKey('panel-aware-page-padding')),
    );
    final animatedSlide = tester.widget<AnimatedSlide>(
      find.byType(AnimatedSlide),
    );
    final animatedOpacity = tester.widget<AnimatedOpacity>(
      find.byType(AnimatedOpacity),
    );
    final animatedSwitcher = tester.widget<AnimatedSwitcher>(
      find.byType(AnimatedSwitcher),
    );

    expect(animatedPadding.duration, Duration.zero);
    expect(animatedSlide.duration, Duration.zero);
    expect(
      animatedSlide.curve.transform(0.5),
      closeTo(MoruMotion.enter.transform(0.5), 0.0001),
    );
    expect(animatedOpacity.duration, Duration.zero);
    expect(animatedSwitcher.duration, Duration.zero);
    expect(animatedSwitcher.reverseDuration, Duration.zero);
  });
}
