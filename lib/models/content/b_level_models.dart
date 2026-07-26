import 'content_models.dart';

enum BLevelStageType {
  missionIntroduction,
  storyEpisode,
  languageDiscovery,
  vocabularyNetwork,
  listeningChallenge,
  grammarInContext,
  conversationLab,
  problemSolving,
  readingInContext,
  realWorldDocument,
  speakingMission,
  writingMission,
  grammarRepair,
  finalScenario,
  reflection,
  unitAssessment,
}

enum BLevelCompletionRule { view, exercises, selfMark, assessment }

List<String> _strings(Object? value) =>
    (value as List<dynamic>? ?? const []).cast<String>();

class BLevelVocabularyEntry {
  const BLevelVocabularyEntry({
    required this.id,
    required this.baseWord,
    required this.somaliMeaning,
    required this.partOfSpeech,
    required this.pronunciation,
    required this.wordFamily,
    required this.collocations,
    required this.exampleEnglish,
    required this.exampleSomali,
    required this.commonMistake,
    required this.stageId,
    required this.skillTag,
    this.formality = 'neutral',
  });

  final String id;
  final String baseWord;
  final String somaliMeaning;
  final String partOfSpeech;
  final String pronunciation;
  final List<String> wordFamily;
  final List<String> collocations;
  final String exampleEnglish;
  final String exampleSomali;
  final String commonMistake;
  final String stageId;
  final String skillTag;
  final String formality;

  factory BLevelVocabularyEntry.fromJson(Map<String, dynamic> json) =>
      BLevelVocabularyEntry(
        id: json['id'] as String,
        baseWord: json['baseWord'] as String,
        somaliMeaning: json['somaliMeaning'] as String,
        partOfSpeech: json['partOfSpeech'] as String,
        pronunciation: json['pronunciation'] as String,
        wordFamily: _strings(json['wordFamily']),
        collocations: _strings(json['collocations']),
        exampleEnglish: json['exampleEnglish'] as String,
        exampleSomali: json['exampleSomali'] as String,
        commonMistake: json['commonMistake'] as String? ?? '',
        stageId: json['stageId'] as String,
        skillTag: json['skillTag'] as String,
        formality: json['formality'] as String? ?? 'neutral',
      );
}

class BLevelDecisionOption {
  const BLevelDecisionOption({
    required this.text,
    required this.feedbackSomali,
    required this.isBest,
  });

  final String text;
  final String feedbackSomali;
  final bool isBest;

  factory BLevelDecisionOption.fromJson(Map<String, dynamic> json) =>
      BLevelDecisionOption(
        text: json['text'] as String,
        feedbackSomali: json['feedbackSomali'] as String,
        isBest: json['isBest'] as bool? ?? false,
      );
}

class BLevelDecision {
  const BLevelDecision({
    required this.id,
    required this.prompt,
    required this.options,
  });

  final String id;
  final String prompt;
  final List<BLevelDecisionOption> options;

  factory BLevelDecision.fromJson(Map<String, dynamic> json) => BLevelDecision(
    id: json['id'] as String,
    prompt: json['prompt'] as String,
    options: (json['options'] as List<dynamic>)
        .map(
          (item) => BLevelDecisionOption.fromJson(item as Map<String, dynamic>),
        )
        .toList(),
  );
}

class BLevelStage {
  const BLevelStage({
    required this.id,
    required this.levelId,
    required this.unitId,
    required this.order,
    required this.type,
    required this.titleEnglish,
    required this.titleSomali,
    required this.descriptionEnglish,
    required this.explanationSomali,
    required this.objectives,
    required this.estimatedMinutes,
    required this.required,
    required this.completionRule,
    required this.contentBlocks,
    required this.exercises,
    required this.skillTags,
    required this.grammarTags,
    required this.vocabularyTags,
    required this.progressWeight,
    this.previousStageId,
    this.transcriptEnglish,
    this.modelAnswer,
    this.checklist = const [],
    this.decisions = const [],
  });

  final String id;
  final String levelId;
  final String unitId;
  final int order;
  final BLevelStageType type;
  final String titleEnglish;
  final String titleSomali;
  final String descriptionEnglish;
  final String explanationSomali;
  final List<String> objectives;
  final int estimatedMinutes;
  final bool required;
  final BLevelCompletionRule completionRule;
  final List<String> contentBlocks;
  final List<PracticeExercise> exercises;
  final List<String> skillTags;
  final List<String> grammarTags;
  final List<String> vocabularyTags;
  final String? previousStageId;
  final double progressWeight;
  final String? transcriptEnglish;
  final String? modelAnswer;
  final List<String> checklist;
  final List<BLevelDecision> decisions;

  factory BLevelStage.fromJson(Map<String, dynamic> json) => BLevelStage(
    id: json['id'] as String,
    levelId: json['levelId'] as String,
    unitId: json['unitId'] as String,
    order: json['order'] as int,
    type: BLevelStageType.values.byName(json['type'] as String),
    titleEnglish: json['titleEnglish'] as String,
    titleSomali: json['titleSomali'] as String,
    descriptionEnglish: json['descriptionEnglish'] as String? ?? '',
    explanationSomali: json['explanationSomali'] as String,
    objectives: _strings(json['objectives']),
    estimatedMinutes: json['estimatedMinutes'] as int,
    required: json['required'] as bool? ?? true,
    completionRule: BLevelCompletionRule.values.byName(
      json['completionRule'] as String? ?? 'view',
    ),
    contentBlocks: _strings(json['contentBlocks']),
    exercises: (json['exercises'] as List<dynamic>? ?? const [])
        .map((item) => PracticeExercise.fromJson(item as Map<String, dynamic>))
        .toList(),
    skillTags: _strings(json['skillTags']),
    grammarTags: _strings(json['grammarTags']),
    vocabularyTags: _strings(json['vocabularyTags']),
    previousStageId: json['previousStageId'] as String?,
    progressWeight: (json['progressWeight'] as num?)?.toDouble() ?? 0,
    transcriptEnglish: json['transcriptEnglish'] as String?,
    modelAnswer: json['modelAnswer'] as String?,
    checklist: _strings(json['checklist']),
    decisions: (json['decisions'] as List<dynamic>? ?? const [])
        .map((item) => BLevelDecision.fromJson(item as Map<String, dynamic>))
        .toList(),
  );
}

class BLevelAssessment {
  const BLevelAssessment({
    required this.passingScore,
    required this.attemptQuestionCount,
    required this.distribution,
    required this.questions,
  });

  final int passingScore;
  final int attemptQuestionCount;
  final Map<String, int> distribution;
  final List<PracticeExercise> questions;

  factory BLevelAssessment.fromJson(Map<String, dynamic> json) =>
      BLevelAssessment(
        passingScore: json['passingScore'] as int? ?? 70,
        attemptQuestionCount: json['attemptQuestionCount'] as int? ?? 60,
        distribution: (json['distribution'] as Map<String, dynamic>).map(
          (key, value) => MapEntry(key, value as int),
        ),
        questions: (json['questions'] as List<dynamic>)
            .map(
              (item) => PracticeExercise.fromJson(item as Map<String, dynamic>),
            )
            .toList(),
      );
}

class BLevelUnit {
  const BLevelUnit({
    required this.id,
    required this.levelId,
    required this.unitNumber,
    required this.titleEnglish,
    required this.titleSomali,
    required this.missionTitleEnglish,
    required this.missionTitleSomali,
    required this.missionDescriptionSomali,
    required this.estimatedMinutes,
    required this.requiredPreviousUnitId,
    required this.stages,
    required this.vocabulary,
    required this.assessment,
    this.skillWeights = const {},
  });

  final String id;
  final String levelId;
  final int unitNumber;
  final String titleEnglish;
  final String titleSomali;
  final String missionTitleEnglish;
  final String missionTitleSomali;
  final String missionDescriptionSomali;
  final int estimatedMinutes;
  final String? requiredPreviousUnitId;
  final List<BLevelStage> stages;
  final List<BLevelVocabularyEntry> vocabulary;
  final BLevelAssessment assessment;
  final Map<String, int> skillWeights;

  factory BLevelUnit.fromJson(Map<String, dynamic> json) => BLevelUnit(
    id: json['id'] as String,
    levelId: json['levelId'] as String,
    unitNumber: json['unitNumber'] as int,
    titleEnglish: json['titleEnglish'] as String,
    titleSomali: json['titleSomali'] as String,
    missionTitleEnglish: json['missionTitleEnglish'] as String,
    missionTitleSomali: json['missionTitleSomali'] as String,
    missionDescriptionSomali: json['missionDescriptionSomali'] as String,
    estimatedMinutes: json['estimatedMinutes'] as int,
    requiredPreviousUnitId: json['requiredPreviousUnitId'] as String?,
    stages: (json['stages'] as List<dynamic>)
        .map((item) => BLevelStage.fromJson(item as Map<String, dynamic>))
        .toList(),
    vocabulary: (json['vocabulary'] as List<dynamic>)
        .map(
          (item) =>
              BLevelVocabularyEntry.fromJson(item as Map<String, dynamic>),
        )
        .toList(),
    assessment: BLevelAssessment.fromJson(
      json['assessment'] as Map<String, dynamic>,
    ),
    skillWeights: (json['skillWeights'] as Map<String, dynamic>? ?? const {})
        .map((key, value) => MapEntry(key, value as int)),
  );
}
