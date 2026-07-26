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

enum LearningStepType {
  scene,
  shortReading,
  chatConversation,
  listenFirst,
  languageNotice,
  alternativeExpressions,
  guidedResponse,
  miniPractice,
  decision,
  reflection,
  checkpoint,
}

enum LearningStepCompletionRule {
  view,
  continueStep,
  selectResponse,
  completePractice,
  selfMark,
  assessment,
}

enum ChatAlignment { left, right }

enum GuidedResponseQuality { best, acceptable, unclear, inappropriate }

List<String> _strings(Object? value) =>
    (value as List<dynamic>? ?? const []).cast<String>();

class ChatParticipant {
  const ChatParticipant({
    required this.id,
    required this.name,
    required this.role,
    required this.alignment,
  });

  final String id;
  final String name;
  final String role;
  final ChatAlignment alignment;

  factory ChatParticipant.fromJson(Map<String, dynamic> json) =>
      ChatParticipant(
        id: json['id'] as String,
        name: json['name'] as String,
        role: json['role'] as String? ?? '',
        alignment: ChatAlignment.values.byName(
          json['alignment'] as String? ?? 'left',
        ),
      );
}

class LearningChatMessage {
  const LearningChatMessage({
    required this.id,
    required this.participantId,
    required this.englishText,
    required this.somaliTranslation,
    required this.timestamp,
    required this.tone,
    required this.formality,
    required this.highlightedPhrase,
    this.ttsEnabled = true,
  });

  final String id;
  final String participantId;
  final String englishText;
  final String somaliTranslation;
  final String timestamp;
  final String tone;
  final String formality;
  final String highlightedPhrase;
  final bool ttsEnabled;

  factory LearningChatMessage.fromJson(Map<String, dynamic> json) =>
      LearningChatMessage(
        id: json['id'] as String,
        participantId: json['participantId'] as String,
        englishText: json['englishText'] as String,
        somaliTranslation: json['somaliTranslation'] as String,
        timestamp: json['timestamp'] as String? ?? '',
        tone: json['tone'] as String? ?? 'neutral',
        formality: json['formality'] as String? ?? 'neutral',
        highlightedPhrase: json['highlightedPhrase'] as String? ?? '',
        ttsEnabled: json['ttsEnabled'] as bool? ?? true,
      );
}

class LearningChat {
  const LearningChat({
    required this.id,
    required this.titleEnglish,
    required this.titleSomali,
    required this.contextSomali,
    required this.participants,
    required this.messages,
    required this.comprehensionQuestions,
    required this.rolePlayPrompt,
    this.isSupporting = false,
    this.isGroup = false,
    this.isSimulator = false,
    this.listenFirst = false,
  });

  final String id;
  final String titleEnglish;
  final String titleSomali;
  final String contextSomali;
  final List<ChatParticipant> participants;
  final List<LearningChatMessage> messages;
  final List<String> comprehensionQuestions;
  final String rolePlayPrompt;
  final bool isSupporting;
  final bool isGroup;
  final bool isSimulator;
  final bool listenFirst;

  factory LearningChat.fromJson(Map<String, dynamic> json) => LearningChat(
    id: json['id'] as String,
    titleEnglish: json['titleEnglish'] as String,
    titleSomali: json['titleSomali'] as String,
    contextSomali: json['contextSomali'] as String,
    participants: (json['participants'] as List<dynamic>)
        .map((item) => ChatParticipant.fromJson(item as Map<String, dynamic>))
        .toList(),
    messages: (json['messages'] as List<dynamic>)
        .map(
          (item) => LearningChatMessage.fromJson(item as Map<String, dynamic>),
        )
        .toList(),
    comprehensionQuestions: _strings(json['comprehensionQuestions']),
    rolePlayPrompt: json['rolePlayPrompt'] as String? ?? '',
    isSupporting: json['isSupporting'] as bool? ?? false,
    isGroup: json['isGroup'] as bool? ?? false,
    isSimulator: json['isSimulator'] as bool? ?? false,
    listenFirst: json['listenFirst'] as bool? ?? false,
  );
}

class AlternativeExpression {
  const AlternativeExpression({
    required this.englishText,
    required this.somaliMeaning,
    required this.tone,
    required this.formality,
    required this.naturalReply,
    required this.usageNoteSomali,
  });

  final String englishText;
  final String somaliMeaning;
  final String tone;
  final String formality;
  final String naturalReply;
  final String usageNoteSomali;

  factory AlternativeExpression.fromJson(Map<String, dynamic> json) =>
      AlternativeExpression(
        englishText: json['englishText'] as String,
        somaliMeaning: json['somaliMeaning'] as String,
        tone: json['tone'] as String? ?? 'neutral',
        formality: json['formality'] as String? ?? 'neutral',
        naturalReply: json['naturalReply'] as String? ?? '',
        usageNoteSomali: json['usageNoteSomali'] as String? ?? '',
      );
}

class AlternativeExpressionGroup {
  const AlternativeExpressionGroup({
    required this.id,
    required this.titleEnglish,
    required this.titleSomali,
    required this.expressions,
  });

  final String id;
  final String titleEnglish;
  final String titleSomali;
  final List<AlternativeExpression> expressions;

  factory AlternativeExpressionGroup.fromJson(Map<String, dynamic> json) =>
      AlternativeExpressionGroup(
        id: json['id'] as String,
        titleEnglish: json['titleEnglish'] as String,
        titleSomali: json['titleSomali'] as String,
        expressions: (json['expressions'] as List<dynamic>)
            .map(
              (item) =>
                  AlternativeExpression.fromJson(item as Map<String, dynamic>),
            )
            .toList(),
      );
}

class GuidedResponseOption {
  const GuidedResponseOption({
    required this.text,
    required this.quality,
    required this.feedbackSomali,
  });

  final String text;
  final GuidedResponseQuality quality;
  final String feedbackSomali;

  factory GuidedResponseOption.fromJson(Map<String, dynamic> json) =>
      GuidedResponseOption(
        text: json['text'] as String,
        quality: GuidedResponseQuality.values.byName(json['quality'] as String),
        feedbackSomali: json['feedbackSomali'] as String,
      );
}

class LearningStep {
  const LearningStep({
    required this.id,
    required this.stageId,
    required this.order,
    required this.type,
    required this.englishTitle,
    required this.somaliTitle,
    required this.instructionSomali,
    required this.content,
    required this.isRequired,
    required this.estimatedMinutes,
    required this.completionRule,
    required this.ttsEnabled,
    required this.nextStepId,
    this.chatId,
    this.alternativeGroupId,
    this.guidedPrompt,
    this.guidedResponses = const [],
    this.exercises = const [],
  });

  final String id;
  final String stageId;
  final int order;
  final LearningStepType type;
  final String englishTitle;
  final String somaliTitle;
  final String instructionSomali;
  final List<String> content;
  final bool isRequired;
  final int estimatedMinutes;
  final LearningStepCompletionRule completionRule;
  final bool ttsEnabled;
  final String? nextStepId;
  final String? chatId;
  final String? alternativeGroupId;
  final String? guidedPrompt;
  final List<GuidedResponseOption> guidedResponses;
  final List<PracticeExercise> exercises;

  factory LearningStep.fromJson(Map<String, dynamic> json) => LearningStep(
    id: json['id'] as String,
    stageId: json['stageId'] as String,
    order: json['order'] as int,
    type: LearningStepType.values.byName(json['type'] as String),
    englishTitle: json['englishTitle'] as String,
    somaliTitle: json['somaliTitle'] as String,
    instructionSomali: json['instructionSomali'] as String,
    content: _strings(json['content']),
    isRequired: json['isRequired'] as bool? ?? true,
    estimatedMinutes: json['estimatedMinutes'] as int? ?? 2,
    completionRule: LearningStepCompletionRule.values.byName(
      json['completionRule'] as String? ?? 'continueStep',
    ),
    ttsEnabled: json['ttsEnabled'] as bool? ?? false,
    nextStepId: json['nextStepId'] as String?,
    chatId: json['chatId'] as String?,
    alternativeGroupId: json['alternativeGroupId'] as String?,
    guidedPrompt: json['guidedPrompt'] as String?,
    guidedResponses: (json['guidedResponses'] as List<dynamic>? ?? const [])
        .map(
          (item) => GuidedResponseOption.fromJson(item as Map<String, dynamic>),
        )
        .toList(),
    exercises: (json['exercises'] as List<dynamic>? ?? const [])
        .map((item) => PracticeExercise.fromJson(item as Map<String, dynamic>))
        .toList(),
  );
}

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
    this.learningSteps = const [],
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
  final List<LearningStep> learningSteps;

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
    learningSteps: (json['learningSteps'] as List<dynamic>? ?? const [])
        .map((item) => LearningStep.fromJson(item as Map<String, dynamic>))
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
    this.chats = const [],
    this.alternativeExpressionGroups = const [],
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
  final List<LearningChat> chats;
  final List<AlternativeExpressionGroup> alternativeExpressionGroups;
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
    chats: (json['chats'] as List<dynamic>? ?? const [])
        .map((item) => LearningChat.fromJson(item as Map<String, dynamic>))
        .toList(),
    alternativeExpressionGroups:
        (json['alternativeExpressionGroups'] as List<dynamic>? ?? const [])
            .map(
              (item) => AlternativeExpressionGroup.fromJson(
                item as Map<String, dynamic>,
              ),
            )
            .toList(),
    skillWeights: (json['skillWeights'] as Map<String, dynamic>? ?? const {})
        .map((key, value) => MapEntry(key, value as int)),
  );
}
