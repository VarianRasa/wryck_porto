import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wryck_porto/data/portfolio_content.dart';
import 'package:wryck_porto/models/portfolio_models.dart';
import 'package:wryck_porto/theme/editorial_theme.dart';
import 'package:wryck_porto/widgets/portfolio_section_view.dart';

Widget _testApp({
  required double width,
  required List<PortfolioEntry> entries,
  Brightness brightness = Brightness.light,
}) {
  final section = portfolioSections.firstWhere(
    (section) => section.id == 'projects',
  );
  return MaterialApp(
    theme: EditorialTheme.build(brightness),
    onGenerateRoute: (settings) => MaterialPageRoute<void>(
      settings: settings,
      builder: (_) => Scaffold(body: Text('Opened ${settings.name}')),
    ),
    home: Scaffold(
      body: Center(
        child: SizedBox(
          width: width,
          child: SingleChildScrollView(
            child: PortfolioSectionView.withEntries(
              section: section,
              language: PortfolioLanguage.id,
              entriesOverride: entries,
            ),
          ),
        ),
      ),
    ),
  );
}

double _contrastRatio(Color foreground, Color background) {
  final luminances = [
    foreground.computeLuminance(),
    background.computeLuminance(),
  ]..sort();
  return (luminances[1] + .05) / (luminances[0] + .05);
}

void main() {
  final project = portfolioEntries.firstWhere(
    (entry) => entry.slug == 'smart-employee-jsc-redesign',
  );
  final experience = portfolioEntries.firstWhere(
    (entry) => entry.slug == 'jakarta-smart-city-internship',
  );

  testWidgets('project and experience rows show adjacent previews on hover', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1440, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      _testApp(width: 1200, entries: [project, experience]),
    );
    await tester.pumpAndSettle();

    final projectRow = find.byKey(ValueKey('portfolio-entry-${project.slug}'));
    final projectPreview = find.byKey(
      ValueKey('portfolio-entry-preview-${project.slug}'),
    );
    final gesture = await tester.createGesture(kind: PointerDeviceKind.mouse);
    await gesture.addPointer(location: Offset.zero);
    await tester.pump();
    await gesture.moveTo(tester.getRect(projectRow).center);
    await tester.pumpAndSettle();

    expect(projectPreview, findsOneWidget);
    expect(
      tester.getRect(projectPreview).left,
      greaterThanOrEqualTo(tester.getRect(projectRow).right),
    );

    final experienceRow = find.byKey(
      ValueKey('portfolio-entry-${experience.slug}'),
    );
    await gesture.moveTo(tester.getRect(experienceRow).center);
    await tester.pumpAndSettle();
    expect(projectPreview, findsNothing);
    expect(
      find.byKey(ValueKey('portfolio-entry-preview-${experience.slug}')),
      findsOneWidget,
    );
    expect(tester.takeException(), isNull);
    await gesture.removePointer();
  });

  testWidgets('touch previews first, then opens the detail route', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(_testApp(width: 390, entries: [project]));
    await tester.pumpAndSettle();

    final row = find.byKey(ValueKey('portfolio-entry-${project.slug}'));
    await tester.tap(row);
    await tester.pumpAndSettle();
    expect(
      find.byKey(ValueKey('portfolio-entry-preview-${project.slug}')),
      findsOneWidget,
    );
    expect(find.textContaining('Opened /projects/'), findsNothing);

    await tester.tap(row);
    await tester.pumpAndSettle();
    expect(find.text('Opened /projects/${project.slug}'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('preview text meets AA contrast in both editorial themes', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1440, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    for (final brightness in Brightness.values) {
      await tester.pumpWidget(
        _testApp(width: 1200, entries: [project], brightness: brightness),
      );
      await tester.pumpAndSettle();

      final row = find.byKey(ValueKey('portfolio-entry-${project.slug}'));
      final gesture = await tester.createGesture(kind: PointerDeviceKind.mouse);
      await gesture.addPointer(location: Offset.zero);
      await tester.pump();
      await gesture.moveTo(tester.getRect(row).center);
      await tester.pumpAndSettle();

      final preview = find.byKey(
        ValueKey('portfolio-entry-preview-${project.slug}'),
      );
      final decoration =
          tester.widget<Container>(preview).decoration! as BoxDecoration;
      final background = decoration.color!;
      final foregrounds = <String, Color>{
        project.titleFor(PortfolioLanguage.id): tester
            .widget<Text>(
              find.descendant(
                of: preview,
                matching: find.text(project.titleFor(PortfolioLanguage.id)),
              ),
            )
            .style!
            .color!,
        project.period!: tester
            .widget<Text>(
              find.descendant(
                of: preview,
                matching: find.text(project.period!),
              ),
            )
            .style!
            .color!,
        project.summaryFor(PortfolioLanguage.id): tester
            .widget<Text>(
              find.descendant(
                of: preview,
                matching: find.text(project.summaryFor(PortfolioLanguage.id)),
              ),
            )
            .style!
            .color!,
        project.tags.first: tester
            .widget<Text>(
              find.descendant(
                of: preview,
                matching: find.text(project.tags.first),
              ),
            )
            .style!
            .color!,
      };

      for (final entry in foregrounds.entries) {
        expect(
          _contrastRatio(entry.value, background),
          greaterThanOrEqualTo(4.5),
          reason:
              '${entry.key} must remain readable in ${brightness.name} theme',
        );
      }
      await gesture.removePointer();
    }
  });
}
