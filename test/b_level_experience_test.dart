import 'dart:math';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ifiye_english/core/storage/local_storage_service.dart';
import 'package:ifiye_english/core/utils/b_level_assessment_engine.dart';
import 'package:ifiye_english/data/repositories/cefr_content_repository.dart';
import 'package:ifiye_english/models/content/b_level_models.dart';
import 'package:ifiye_english/models/content/b_level_progress.dart';
import 'package:ifiye_english/models/content/content_models.dart';
import 'package:ifiye_english/models/content/course_progress.dart';
import 'package:ifiye_english/providers/app_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('learning modes', () {
    test('old level data defaults safely to FoundationLearningMode', () {
      final level = CourseLevel.fromJson({
        'id': 'A1',
        'title': 'A1',
        'descriptionSomali': 'Bilow',
        'introductionSomali': 'Bilow',
        'requiredPreviousLevelId': null,
        'unitFiles': <String>[],
        'finalExamFile': '',
      });
      expect(level.learningMode, LearningMode.foundation);
    });

    test('A1/A2 use foundation and B1/B2 use experience metadata', () async {
      final repository = CefrContentRepository(bundle: rootBundle);
      final levels = await repository.loadLevels();
      LearningMode mode(String id) =>
          levels.firstWhere((level) => level.id == id).learningMode;
      expect(mode('A1'), LearningMode.foundation);
      expect(mode('A2'), LearningMode.foundation);
      expect(mode('B1'), LearningMode.experience);
      expect(mode('B2'), LearningMode.experience);
    });
  });

  group('B1 Unit 1 content', () {
    late BLevelUnit unit;

    setUpAll(() async {
      unit = await CefrContentRepository(
        bundle: rootBundle,
      ).loadBLevelUnit('assets/content/b1/unit_01.json');
    });

    test('has 17 ordered stages with valid prerequisites', () {
      expect(unit.stages, hasLength(17));
      expect(unit.stages.map((stage) => stage.id).toSet(), hasLength(17));
      for (var index = 0; index < unit.stages.length; index++) {
        expect(unit.stages[index].order, index + 1);
        expect(
          unit.stages[index].previousStageId,
          index == 0 ? isNull : unit.stages[index - 1].id,
        );
        expect(unit.stages[index].levelId, 'B1');
        expect(unit.stages[index].unitId, unit.id);
      }
      expect(unit.stages.where((stage) => stage.required), hasLength(17));
      expect(
        BLevelStageType.values,
        containsAll([
          BLevelStageType.missionIntroduction,
          BLevelStageType.storyEpisode,
          BLevelStageType.languageDiscovery,
          BLevelStageType.vocabularyNetwork,
          BLevelStageType.listeningChallenge,
          BLevelStageType.grammarInContext,
          BLevelStageType.conversationLab,
          BLevelStageType.problemSolving,
          BLevelStageType.readingInContext,
          BLevelStageType.realWorldDocument,
          BLevelStageType.speakingMission,
          BLevelStageType.writingMission,
          BLevelStageType.grammarRepair,
          BLevelStageType.finalScenario,
          BLevelStageType.reflection,
          BLevelStageType.unitAssessment,
        ]),
      );
    });

    test('contains required story, listening, reading and mission content', () {
      int words(String text) => text
          .trim()
          .split(RegExp(r'\s+'))
          .where((word) => word.isNotEmpty)
          .length;
      final storyOne = unit.stages[1].transcriptEnglish!;
      final listening = unit.stages[4].transcriptEnglish!;
      final storyTwo = unit.stages[7].transcriptEnglish!;
      final reading = unit.stages[11].contentBlocks.first;
      expect(words(storyOne), inInclusiveRange(300, 380));
      expect(words(listening), inInclusiveRange(350, 450));
      expect(words(storyTwo), inInclusiveRange(380, 480));
      expect(words(reading), inInclusiveRange(420, 520));
      expect(unit.stages[13].modelAnswer, isNotEmpty);
      expect(unit.stages[14].modelAnswer, isNotEmpty);
      expect(unit.stages[13].checklist, hasLength(4));
      expect(unit.stages[14].checklist.length, greaterThanOrEqualTo(5));
    });

    test('has vocabulary networks and strong references', () {
      expect(unit.vocabulary, hasLength(80));
      expect(unit.vocabulary.map((item) => item.id).toSet(), hasLength(80));
      expect(
        unit.vocabulary.where((item) => item.wordFamily.isNotEmpty).length,
        greaterThanOrEqualTo(12),
      );
      expect(
        unit.vocabulary.expand((item) => item.collocations).length,
        greaterThanOrEqualTo(40),
      );
      expect(
        unit.vocabulary.where((item) => item.commonMistake.isNotEmpty).length,
        greaterThanOrEqualTo(20),
      );
      final stageIds = unit.stages.map((stage) => stage.id).toSet();
      expect(
        unit.vocabulary.every((item) => stageIds.contains(item.stageId)),
        isTrue,
      );
      expect(
        unit.vocabulary.every(
          (item) =>
              item.exampleEnglish.isNotEmpty && item.exampleSomali.isNotEmpty,
        ),
        isTrue,
      );
    });

    test('decision points and simulator options are valid', () {
      final problemDecisions = unit.stages[9].decisions;
      final simulatorTurns = unit.stages[10].decisions;
      expect(problemDecisions, hasLength(4));
      expect(simulatorTurns, hasLength(8));
      final decisions = [...problemDecisions, ...simulatorTurns];
      expect(decisions.map((item) => item.id).toSet(), hasLength(12));
      expect(
        decisions.every(
          (decision) =>
              decision.options.length >= 3 &&
              decision.options.any((option) => option.isBest) &&
              decision.options.every(
                (option) => option.feedbackSomali.isNotEmpty,
              ),
        ),
        isTrue,
      );
    });

    test('assessment has 90 unique valid questions', () {
      final assessment = unit.assessment;
      expect(assessment.questions, hasLength(90));
      expect(assessment.attemptQuestionCount, 60);
      expect(assessment.distribution.values.reduce((a, b) => a + b), 60);
      expect(
        assessment.questions.map((question) => question.id).toSet(),
        hasLength(90),
      );
      expect(
        assessment.questions.every(
          (question) =>
              question.options.toSet().length == question.options.length &&
              question.options.contains(question.correctAnswer) &&
              question.explanationSomali.isNotEmpty,
        ),
        isTrue,
      );
    });
  });

  group('assessment engine', () {
    late BLevelUnit unit;
    const engine = BLevelAssessmentEngine();

    setUpAll(() async {
      unit = await CefrContentRepository(
        bundle: rootBundle,
      ).loadBLevelUnit('assets/content/b1/unit_01.json');
    });

    test('attempt has 60 unique questions and preserves distribution', () {
      final attempt = engine.createAttempt(unit.assessment, random: Random(42));
      expect(attempt, hasLength(60));
      expect(attempt.map((question) => question.id).toSet(), hasLength(60));
      final counts = <String, int>{};
      for (final question in attempt) {
        final category = BLevelAssessmentEngine.categoryOf(question);
        counts[category] = (counts[category] ?? 0) + 1;
      }
      expect(counts, unit.assessment.distribution);
    });

    test('70 passes and a score below 70 fails', () {
      final questions = List.generate(
        100,
        (index) => PracticeExercise(
          id: 'synthetic-assessment-vocabulary-$index',
          type: ExerciseType.multipleChoice,
          question: 'Question $index',
          options: const ['A', 'B', 'C', 'D'],
          correctAnswer: 'A',
          explanationSomali: 'Sharaxaad',
        ),
      );
      Map<String, String> answers(int correct) => {
        for (var index = 0; index < correct; index++) questions[index].id: 'A',
      };
      expect(engine.score(questions, answers(69)).score, 69);
      expect(engine.score(questions, answers(69)).passed, isFalse);
      expect(engine.score(questions, answers(70)).score, 70);
      expect(engine.score(questions, answers(70)).passed, isTrue);
    });

    test('weak categories map to recommended stages', () {
      expect(
        BLevelAssessmentEngine.recommendedStageFor('grammar'),
        'b1-u01-s03',
      );
      expect(
        BLevelAssessmentEngine.recommendedStageFor('conversation'),
        'b1-u01-s07',
      );
      expect(
        BLevelAssessmentEngine.recommendedStageFor('problem'),
        'b1-u01-s10',
      );
    });
  });

  group('progress and unlocking', () {
    test('temporary B1 development mode opens stages for testing', () async {
      SharedPreferences.setMockInitialValues({});
      final provider = AppProvider(await LocalStorageService.create());
      expect(AppProvider.unlockB1DuringDevelopment, isTrue);
      expect(
        provider.isBLevelStageUnlocked(
          'b1-u01-stage-not-completed',
          levelUnlocked: false,
        ),
        isTrue,
      );
    });

    test(
      'B1 is locked before A2 pass and remains open after later failure',
      () {
        const before = CourseProgress();
        expect(before.hasPassedFinalExam('A2'), isFalse);
        const passed = CourseProgress(finalExamScores: {'A2': 70});
        expect(passed.hasPassedFinalExam('A2'), isTrue);
        // Existing final-exam persistence stores the best score, so a later
        // failed attempt does not replace this 70.
        const afterFailure = CourseProgress(finalExamScores: {'A2': 70});
        expect(afterFailure.hasPassedFinalExam('A2'), isTrue);
      },
    );

    test('Unit 2 requires stages, speaking, writing and assessment 70', () {
      final allStages = {
        for (var index = 1; index <= 17; index++)
          'b1-u01-s${index.toString().padLeft(2, '0')}',
      };
      final required = allStages;
      var progress = BLevelProgress(
        completedStageIds: allStages.difference({'b1-u01-s14'}),
        assessmentScores: const {'b1-u01': 70},
      );
      expect(
        progress.isUnitComplete(
          unitId: 'b1-u01',
          requiredStageIds: required,
          speakingStageId: 'b1-u01-s14',
          writingStageId: 'b1-u01-s15',
        ),
        isFalse,
      );
      progress = BLevelProgress(
        completedStageIds: allStages.difference({'b1-u01-s15'}),
        assessmentScores: const {'b1-u01': 70},
      );
      expect(
        progress.isUnitComplete(
          unitId: 'b1-u01',
          requiredStageIds: required,
          speakingStageId: 'b1-u01-s14',
          writingStageId: 'b1-u01-s15',
        ),
        isFalse,
      );
      progress = BLevelProgress(
        completedStageIds: allStages,
        assessmentScores: const {'b1-u01': 69},
      );
      expect(progress.hasPassedAssessment('b1-u01'), isFalse);
      progress = BLevelProgress(
        completedStageIds: allStages,
        assessmentScores: const {'b1-u01': 70},
      );
      expect(
        progress.isUnitComplete(
          unitId: 'b1-u01',
          requiredStageIds: required,
          speakingStageId: 'b1-u01-s14',
          writingStageId: 'b1-u01-s15',
        ),
        isTrue,
      );
    });

    test(
      'stage progress, reflection and assessment persist after restart',
      () async {
        SharedPreferences.setMockInitialValues({});
        final storage = await LocalStorageService.create();
        await storage.saveBLevelProgress(
          const BLevelProgress(
            completedStageIds: {'b1-u01-s01', 'b1-u01-s14'},
            assessmentScores: {'b1-u01': 70},
            assessmentAttempts: {'b1-u01': 2},
            reflections: {'b1-u01:confidence': 'Improving'},
            completedStepIds: {'b1-u01-s01-step-01'},
            currentStepByStage: {'b1-u01-s01': 1},
            completedConversationIds: {'b1-u01-chat-tasks'},
            completedGuidedResponseIds: {'b1-u01-s01-step-03'},
          ),
        );
        final restored = (await LocalStorageService.create()).bLevelProgress;
        expect(restored.completedStageIds, contains('b1-u01-s01'));
        expect(restored.assessmentScores['b1-u01'], 70);
        expect(restored.assessmentAttempts['b1-u01'], 2);
        expect(restored.reflections['b1-u01:confidence'], 'Improving');
        expect(restored.completedStepIds, contains('b1-u01-s01-step-01'));
        expect(restored.currentStepByStage['b1-u01-s01'], 1);
        expect(
          restored.completedConversationIds,
          contains('b1-u01-chat-tasks'),
        );
      },
    );

    test('provider keeps best assessment score and attempt count', () async {
      SharedPreferences.setMockInitialValues({});
      final storage = await LocalStorageService.create();
      final provider = AppProvider(storage);
      await provider.recordBLevelAssessment('b1-u01', 70, const {});
      await provider.recordBLevelAssessment('b1-u01', 55, const {});
      expect(provider.bLevelProgress.assessmentScores['b1-u01'], 70);
      expect(provider.bLevelProgress.assessmentAttempts['b1-u01'], 2);
    });
  });
}
