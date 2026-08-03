import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ifiye_english/core/storage/local_storage_service.dart';
import 'package:ifiye_english/models/content/final_exam_models.dart';
import 'package:ifiye_english/providers/app_provider.dart';
import 'package:ifiye_english/screens/exam/exam_screen.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('Final Exam submit opens result without framework errors', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(800, 1400);
    addTearDown(tester.view.reset);
    SharedPreferences.setMockInitialValues({});
    final state = AppProvider(await LocalStorageService.create());
    await state.completeLevelFinalReview('A1', 100);
    const exam = FinalExamContent(
      titleEnglish: 'A1 Final Exam',
      titleSomali: 'Imtixaanka kama dambaysta ah',
      passingScore: 70,
      questions: [
        FinalExamQuestion(
          id: 'completion-q1',
          sectionId: 'vocabulary',
          topic: 'words',
          unitSource: 'a1-u01',
          type: 'multipleChoice',
          difficulty: 'easy',
          question: 'Choose the correct answer.',
          options: ['Correct', 'Wrong', 'Other', 'None'],
          correctAnswer: 'Correct',
          explanationSomali: 'Correct waa jawaabta saxda ah.',
          scoreValue: 1,
          recommendationUnit: 'a1-u01',
        ),
      ],
    );

    await tester.pumpWidget(
      ChangeNotifierProvider.value(
        value: state,
        child: const MaterialApp(
          home: ExamScreen(standalone: true, levelId: 'A1', examContent: exam),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Bilow imtixaanka'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(OutlinedButton, 'Correct'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Submit'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Gudbi'));
    await tester.pumpAndSettle();

    expect(find.text('100%'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
