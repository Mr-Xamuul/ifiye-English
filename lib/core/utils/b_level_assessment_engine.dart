import 'dart:math';

import '../../models/content/b_level_models.dart';
import '../../models/content/content_models.dart';

class BLevelAssessmentResult {
  const BLevelAssessmentResult({
    required this.score,
    required this.correct,
    required this.incorrect,
    required this.categoryScores,
    required this.weakStageIds,
  });

  final int score;
  final int correct;
  final int incorrect;
  final Map<String, int> categoryScores;
  final List<String> weakStageIds;
  bool get passed => score >= 70;
}

class BLevelAssessmentEngine {
  const BLevelAssessmentEngine();

  List<PracticeExercise> createAttempt(
    BLevelAssessment assessment, {
    Random? random,
  }) {
    final rng = random ?? Random();
    final selected = <PracticeExercise>[];
    for (final entry in assessment.distribution.entries) {
      final candidates =
          assessment.questions
              .where((question) => categoryOf(question) == entry.key)
              .toList()
            ..shuffle(rng);
      if (candidates.length < entry.value) {
        throw StateError('Su’aalaha ${entry.key} kuma filna distribution-ka.');
      }
      selected.addAll(candidates.take(entry.value));
    }
    selected.shuffle(rng);
    return selected;
  }

  BLevelAssessmentResult score(
    List<PracticeExercise> questions,
    Map<String, String> answers,
  ) {
    var correct = 0;
    final totals = <String, int>{};
    final correctByCategory = <String, int>{};
    for (final question in questions) {
      final category = categoryOf(question);
      totals[category] = (totals[category] ?? 0) + 1;
      if (answers[question.id] == question.correctAnswer) {
        correct++;
        correctByCategory[category] = (correctByCategory[category] ?? 0) + 1;
      }
    }
    final categoryScores = {
      for (final entry in totals.entries)
        entry.key: (((correctByCategory[entry.key] ?? 0) / entry.value) * 100)
            .round(),
    };
    final weak = categoryScores.entries
        .where((entry) => entry.value < 70)
        .map((entry) => recommendedStageFor(entry.key))
        .toSet()
        .toList();
    return BLevelAssessmentResult(
      score: questions.isEmpty
          ? 0
          : ((correct / questions.length) * 100).round(),
      correct: correct,
      incorrect: questions.length - correct,
      categoryScores: categoryScores,
      weakStageIds: weak,
    );
  }

  static String categoryOf(PracticeExercise question) {
    final parts = question.id.split('-assessment-');
    if (parts.length != 2) return 'other';
    return parts.last.split('-').first;
  }

  static String recommendedStageFor(String category) => switch (category) {
    'vocabulary' || 'feelings' => 'b1-u01-s04',
    'perfect' => 'b1-u01-s03',
    'continuous' || 'sequencing' => 'b1-u01-s06',
    'pastperfect' => 'b1-u01-s09',
    'problem' => 'b1-u01-s10',
    'document' => 'b1-u01-s13',
    'reading' || 'organisation' => 'b1-u01-s12',
    _ => 'b1-u01-s17',
  };
}
