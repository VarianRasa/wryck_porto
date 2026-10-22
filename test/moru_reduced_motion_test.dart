import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:wryck_porto/theme/moru_theme.dart';
import 'package:wryck_porto/theme/moru_tokens.dart';
import 'package:wryck_porto/widgets/neumorphic_controls.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  GoogleFonts.config.allowRuntimeFetching = false;

  testWidgets('reduced motion disables Moru control surface animations', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: MoruTheme.build(Brightness.light),
        home: Builder(
          builder: (context) => MediaQuery(
            data: MediaQuery.of(context).copyWith(disableAnimations: true),
            child: Scaffold(
              body: SingleChildScrollView(
                child: Column(
                  children: [
                    FilledButton(
                      onPressed: () {},
                      child: const Text('Filled'),
                    ),
                    OutlinedButton(
                      onPressed: () {},
                      child: const Text('Outlined'),
                    ),
                    TextButton(
                      onPressed: () {},
                      child: const Text('Text'),
                    ),
                    IconButton(
                      onPressed: () {},
                      icon: const Icon(Icons.add),
                    ),
                    SegmentedButton<String>(
                      segments: const [
                        ButtonSegment(value: 'one', label: Text('One')),
                      ],
                      selected: const {'one'},
                      onSelectionChanged: (_) {},
                    ),
                    NeumorphicChoice(
                      label: 'Choice',
                      selected: true,
                      onSelected: (_) {},
                    ),
                    NeumorphicAction(label: 'Action', onPressed: () {}),
                    NeumorphicIconButton(
                      icon: Icons.add,
                      tooltip: 'Add',
                      onPressed: () {},
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );

    final fastAnimations = tester
        .widgetList<AnimatedContainer>(find.byType(AnimatedContainer))
        .where((container) => container.duration == MoruMotion.fast);

    expect(fastAnimations, isEmpty);
  });
}
