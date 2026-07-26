import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ifiye_english/core/storage/local_storage_service.dart';
import 'package:ifiye_english/data/repositories/cefr_content_repository.dart';
import 'package:ifiye_english/models/content/b_level_models.dart';
import 'package:ifiye_english/models/content/content_models.dart';
import 'package:ifiye_english/models/content/course_progress.dart';
import 'package:ifiye_english/providers/app_provider.dart';
import 'package:ifiye_english/screens/experience/b_level_experience_screen.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late BLevelUnit unit;

  setUpAll(() async {
    unit = await CefrContentRepository().loadBLevelUnit(
      'assets/content/b1/unit_01.json',
    );
  });

  const level = CourseLevel(
    id: 'B1',
    title: 'B1 – Intermediate',
    descriptionSomali: 'Intermediate',
    introductionSomali: 'Habka Khibradda',
    requiredPreviousLevelId: 'A2',
    unitFiles: ['assets/content/b1/unit_01.json'],
    finalExamFile: 'assets/content/b1/final_exam.json',
    learningMode: LearningMode.experience,
  );

  Future<AppProvider> providerWith(CourseProgress progress) async {
    SharedPreferences.setMockInitialValues({});
    final provider = AppProvider(await LocalStorageService.create());
    provider.courseProgress = progress;
    return provider;
  }

  Future<void> loadContent(WidgetTester tester) async {
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
  }

  testWidgets('B1 Experience Mode is temporarily open for development', (
    tester,
  ) async {
    final provider = await providerWith(const CourseProgress());
    await tester.pumpWidget(
      ChangeNotifierProvider.value(
        value: provider,
        child: MaterialApp(
          home: BLevelExperienceScreen(level: level, unit: unit),
        ),
      ),
    );
    await loadContent(tester);
    expect(find.text('Save the Presentation'), findsOneWidget);
    expect(find.text('Bilow hawlgalka'), findsOneWidget);
  });

  testWidgets('B1 uses Experience overview after A2 pass on small screen', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(360, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final provider = await providerWith(
      const CourseProgress(finalExamScores: {'A2': 70}),
    );
    await tester.pumpWidget(
      ChangeNotifierProvider.value(
        value: provider,
        child: MaterialApp(
          home: BLevelExperienceScreen(level: level, unit: unit),
        ),
      ),
    );
    await loadContent(tester);
    expect(find.text('Habka Khibradda'), findsWidgets);
    expect(find.text('Save the Presentation'), findsOneWidget);
    expect(find.text('Bilow hawlgalka'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('learning step next, previous and persistence work', (
    tester,
  ) async {
    final provider = await providerWith(
      const CourseProgress(finalExamScores: {'A2': 70}),
    );
    await tester.pumpWidget(
      ChangeNotifierProvider.value(
        value: provider,
        child: MaterialApp(
          home: BLevelExperienceScreen(level: level, unit: unit),
        ),
      ),
    );
    await loadContent(tester);
    await tester.tap(find.text('Bilow hawlgalka'));
    await tester.pumpAndSettle();
    expect(find.text('Step 1 of 4'), findsOneWidget);
    expect(
      find.byKey(const ValueKey('continue-learning-step')),
      findsOneWidget,
    );
    await tester.tap(find.byKey(const ValueKey('continue-learning-step')));
    await tester.pumpAndSettle();
    expect(find.text('Step 2 of 4'), findsOneWidget);
    expect(
      provider.bLevelProgress.completedStepIds,
      contains('b1-u01-s01-step-01'),
    );
    expect(provider.bLevelProgress.currentStepByStage['b1-u01-s01'], 1);

    await tester.tap(find.text('Previous'));
    await tester.pumpAndSettle();
    expect(find.text('Step 1 of 4'), findsOneWidget);
    expect(
      provider.bLevelProgress.completedStepIds,
      contains('b1-u01-s01-step-01'),
    );
  });
}
