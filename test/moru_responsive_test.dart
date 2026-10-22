import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:wryck_porto/theme/moru_theme.dart';
import 'package:wryck_porto/theme/moru_tokens.dart';
import 'package:wryck_porto/widgets/document_shell.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  GoogleFonts.config.allowRuntimeFetching = false;

  testWidgets('active layouts fit Moru breakpoints', (tester) async {
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    for (final width in [390.0, 600.0, 840.0, 1200.0, 1600.0]) {
      tester.view.physicalSize = Size(width, 1000);
      await tester.pumpWidget(
        MaterialApp(
          theme: MoruTheme.build(Brightness.light),
          home: const DocumentShell(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text('Responsive page title'),
                SizedBox(height: 600),
                Text('Responsive page footer'),
              ],
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(
        tester.takeException(),
        isNull,
        reason: 'layout should fit at $width logical pixels',
      );

      final outerContainer = find.byKey(const ValueKey('moru-outer-container'));
      expect(outerContainer, findsOneWidget);
      expect(
        tester.getSize(outerContainer).width,
        math.min(width, MoruBreakpoint.containerMax),
      );
      expect(
        tester
            .getSize(find.byKey(const ValueKey('portfolio-scroll-view')))
            .width,
        math.min(width, MoruBreakpoint.containerMax),
      );
    }
  });
}
