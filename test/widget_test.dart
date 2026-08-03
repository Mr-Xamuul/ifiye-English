import 'package:flutter_test/flutter_test.dart';
import 'package:ifiye_english/core/storage/local_storage_service.dart';
import 'package:ifiye_english/models/content/course_progress.dart';
import 'package:ifiye_english/providers/app_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('course progress and exam defaults are safe', () async {
    SharedPreferences.setMockInitialValues({});
    final storage = await LocalStorageService.create();
    final state = AppProvider(storage);

    expect(state.courseProgress.completedLessonIds, isEmpty);
    expect(state.bestScore, 0);
    expect(state.isCourseLessonUnlocked(null), isTrue);
    expect(state.isCourseLessonUnlocked('lesson-not-completed'), isFalse);
    expect(state.isCourseLessonUnlocked(null, levelId: 'A2'), isFalse);
  });

  test('A2 unlocks only after the learner passes the A1 final exam', () async {
    SharedPreferences.setMockInitialValues({});
    final storage = await LocalStorageService.create();
    final state = AppProvider(storage);

    expect(state.isLevelUnlocked('A1'), isTrue);
    expect(state.isLevelUnlocked('A2'), isFalse);
    expect(state.isLevelUnlocked('B1'), isFalse);
    expect(state.currentLevelId, 'A1');

    await state.finishLevelFinalExam('A1', 75, 74, const {});
    expect(state.isLevelUnlocked('A2'), isFalse);

    await state.finishLevelFinalExam('A1', 75, 75, const {});
    expect(state.isLevelUnlocked('A2'), isTrue);
    expect(state.currentLevelId, 'A2');
    expect(state.isCourseLessonUnlocked(null, levelId: 'A2'), isTrue);
  });

  test('versioned course progress is saved locally', () async {
    SharedPreferences.setMockInitialValues({});
    final storage = await LocalStorageService.create();
    const progress = CourseProgress(
      completedLessonIds: {'a1-u01-l01'},
      lessonQuizScores: {'a1-u01-l01': 80},
      unitQuizScores: {'a1-u01': 75},
      finalExamScores: {'A1': 76},
    );

    await storage.saveCourseProgress(progress);
    final restored = storage.courseProgress;

    expect(restored.completedLessonIds, contains('a1-u01-l01'));
    expect(restored.hasPassedLessonQuiz('a1-u01-l01'), isTrue);
    expect(restored.hasPassedUnitQuiz('a1-u01'), isTrue);
    expect(restored.hasPassedFinalExam('A1'), isTrue);
  });

  test('unit pass is persisted and unlocks the next unit', () async {
    SharedPreferences.setMockInitialValues({});
    final storage = await LocalStorageService.create();
    final state = AppProvider(storage);

    await state.completeCourseLesson('a1-u01-l01');
    await state.recordUnitQuizScore('a1-u01', 73);

    expect(state.courseProgress.completedLessonIds, contains('a1-u01-l01'));
    expect(state.hasPassedUnit('a1-u01'), isTrue);
    expect(storage.courseProgress.hasPassedUnitQuiz('a1-u01'), isTrue);

    await state.recordUnitQuizScore('a1-u02', 69);
    expect(state.hasPassedUnit('a1-u02'), isFalse);
    expect(state.hasPassedUnit('a1-u01'), isTrue);

    await state.recordUnitQuizScore('a1-u02', 70);
    expect(state.hasPassedUnit('a1-u02'), isTrue);
    expect(state.courseProgress.completedLessonIds, contains('a1-u01-l01'));

    await state.recordUnitQuizScore('a1-u03', 69);
    expect(state.hasPassedUnit('a1-u03'), isFalse);
    expect(state.hasPassedUnit('a1-u02'), isTrue);

    await state.recordUnitQuizScore('a1-u03', 70);
    expect(state.hasPassedUnit('a1-u03'), isTrue);
    expect(state.courseProgress.completedLessonIds, contains('a1-u01-l01'));

    await state.recordUnitQuizScore('a1-u04', 69);
    expect(state.hasPassedUnit('a1-u04'), isFalse);
    expect(state.hasPassedUnit('a1-u03'), isTrue);

    await state.recordUnitQuizScore('a1-u04', 70);
    expect(state.hasPassedUnit('a1-u04'), isTrue);
    expect(state.courseProgress.completedLessonIds, contains('a1-u01-l01'));

    await state.recordUnitQuizScore('a1-u05', 69);
    expect(state.hasPassedUnit('a1-u05'), isFalse);
    expect(state.hasPassedUnit('a1-u04'), isTrue);

    await state.recordUnitQuizScore('a1-u05', 70);
    expect(state.hasPassedUnit('a1-u05'), isTrue);
    expect(state.courseProgress.completedLessonIds, contains('a1-u01-l01'));

    await state.recordUnitQuizScore('a1-u06', 69);
    expect(state.hasPassedUnit('a1-u06'), isFalse);
    expect(state.hasPassedUnit('a1-u05'), isTrue);

    await state.recordUnitQuizScore('a1-u06', 70);
    expect(state.hasPassedUnit('a1-u06'), isTrue);
    expect(state.courseProgress.completedLessonIds, contains('a1-u01-l01'));

    await state.recordUnitQuizScore('a1-u07', 69);
    expect(state.hasPassedUnit('a1-u07'), isFalse);
    expect(state.hasPassedUnit('a1-u06'), isTrue);

    await state.recordUnitQuizScore('a1-u07', 70);
    expect(state.hasPassedUnit('a1-u07'), isTrue);
    expect(state.courseProgress.completedLessonIds, contains('a1-u01-l01'));

    await state.recordUnitQuizScore('a1-u08', 69);
    expect(state.hasPassedUnit('a1-u08'), isFalse);
    expect(state.hasPassedUnit('a1-u07'), isTrue);

    await state.recordUnitQuizScore('a1-u08', 70);
    expect(state.hasPassedUnit('a1-u08'), isTrue);
    expect(state.courseProgress.completedLessonIds, contains('a1-u01-l01'));

    await state.recordUnitQuizScore('a1-u09', 69);
    expect(state.hasPassedUnit('a1-u09'), isFalse);
    expect(state.hasPassedUnit('a1-u08'), isTrue);

    await state.recordUnitQuizScore('a1-u09', 70);
    expect(state.hasPassedUnit('a1-u09'), isTrue);
    expect(state.courseProgress.completedLessonIds, contains('a1-u01-l01'));

    await state.recordUnitQuizScore('a1-u10', 69);
    expect(state.hasPassedUnit('a1-u10'), isFalse);
    expect(state.hasPassedUnit('a1-u09'), isTrue);

    await state.recordUnitQuizScore('a1-u10', 70);
    expect(state.hasPassedUnit('a1-u10'), isTrue);
    expect(state.courseProgress.completedLessonIds, contains('a1-u01-l01'));

    await state.completeFinalReview(65);
    expect(state.hasCompletedFinalReview, isTrue);
    expect(state.courseProgress.unitQuizScores['a1-final-review'], 65);
    expect(
      storage.courseProgress.completedLessonIds,
      contains(AppProvider.finalReviewCompletionId),
    );

    await state.saveFinalExamSession(12, {'a1-fe-001': 'Salaan'});
    expect(state.finalExamProgress.started, isTrue);
    expect(state.finalExamProgress.currentQuestion, 12);

    await state.finishFinalExam(74, {'vocabulary': 70});
    expect(state.finalExamProgress.passed, isFalse);
    expect(state.courseProgress.hasPassedFinalExam('A1'), isFalse);
    expect(state.finalExamProgress.attempts, 1);

    await state.finishFinalExam(75, {'vocabulary': 80});
    expect(state.finalExamProgress.passed, isTrue);
    expect(state.courseProgress.hasPassedFinalExam('A1'), isTrue);
    expect(state.finalExamProgress.bestScore, 75);
    expect(state.finalExamProgress.attempts, 2);

    await state.finishFinalExam(100, {'vocabulary': 100});
    expect(state.finalExamProgress.bestScore, 100);
    expect(state.finalExamProgress.attempts, 3);
    expect(storage.finalExamProgress.bestScore, 100);
    expect(storage.finalExamProgress.passed, isTrue);
    expect(storage.finalExamProgress.completionDate, isNotNull);
  });
}
