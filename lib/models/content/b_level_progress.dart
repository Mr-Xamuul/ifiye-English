class BLevelProgress {
  const BLevelProgress({
    this.version = 1,
    this.completedStageIds = const {},
    this.assessmentScores = const {},
    this.assessmentAttempts = const {},
    this.skillScores = const {},
    this.reflections = const {},
    this.completedStepIds = const {},
    this.currentStepByStage = const {},
    this.completedConversationIds = const {},
    this.completedGuidedResponseIds = const {},
  });

  final int version;
  final Set<String> completedStageIds;
  final Map<String, int> assessmentScores;
  final Map<String, int> assessmentAttempts;
  final Map<String, int> skillScores;
  final Map<String, String> reflections;
  final Set<String> completedStepIds;
  final Map<String, int> currentStepByStage;
  final Set<String> completedConversationIds;
  final Set<String> completedGuidedResponseIds;

  bool isStageCompleted(String stageId) => completedStageIds.contains(stageId);
  bool hasPassedAssessment(String unitId) =>
      (assessmentScores[unitId] ?? 0) >= 70;
  bool isStepCompleted(String stepId) => completedStepIds.contains(stepId);
  bool areRequiredStepsComplete(Iterable<String> stepIds) =>
      stepIds.every(completedStepIds.contains);

  BLevelProgress copyWith({
    Set<String>? completedStageIds,
    Map<String, int>? assessmentScores,
    Map<String, int>? assessmentAttempts,
    Map<String, int>? skillScores,
    Map<String, String>? reflections,
    Set<String>? completedStepIds,
    Map<String, int>? currentStepByStage,
    Set<String>? completedConversationIds,
    Set<String>? completedGuidedResponseIds,
  }) => BLevelProgress(
    version: version,
    completedStageIds: completedStageIds ?? this.completedStageIds,
    assessmentScores: assessmentScores ?? this.assessmentScores,
    assessmentAttempts: assessmentAttempts ?? this.assessmentAttempts,
    skillScores: skillScores ?? this.skillScores,
    reflections: reflections ?? this.reflections,
    completedStepIds: completedStepIds ?? this.completedStepIds,
    currentStepByStage: currentStepByStage ?? this.currentStepByStage,
    completedConversationIds:
        completedConversationIds ?? this.completedConversationIds,
    completedGuidedResponseIds:
        completedGuidedResponseIds ?? this.completedGuidedResponseIds,
  );

  bool isUnitComplete({
    required String unitId,
    required Iterable<String> requiredStageIds,
    required String speakingStageId,
    required String writingStageId,
  }) =>
      requiredStageIds.every(completedStageIds.contains) &&
      completedStageIds.contains(speakingStageId) &&
      completedStageIds.contains(writingStageId) &&
      hasPassedAssessment(unitId);

  Map<String, dynamic> toJson() => {
    'version': version,
    'completedStageIds': completedStageIds.toList(),
    'assessmentScores': assessmentScores,
    'assessmentAttempts': assessmentAttempts,
    'skillScores': skillScores,
    'reflections': reflections,
    'completedStepIds': completedStepIds.toList(),
    'currentStepByStage': currentStepByStage,
    'completedConversationIds': completedConversationIds.toList(),
    'completedGuidedResponseIds': completedGuidedResponseIds.toList(),
  };

  factory BLevelProgress.fromJson(Map<String, dynamic> json) => BLevelProgress(
    version: json['version'] as int? ?? 1,
    completedStageIds: (json['completedStageIds'] as List<dynamic>? ?? const [])
        .cast<String>()
        .toSet(),
    assessmentScores: _intMap(json['assessmentScores']),
    assessmentAttempts: _intMap(json['assessmentAttempts']),
    skillScores: _intMap(json['skillScores']),
    reflections: (json['reflections'] as Map<String, dynamic>? ?? const {}).map(
      (key, value) => MapEntry(key, value as String),
    ),
    completedStepIds: (json['completedStepIds'] as List<dynamic>? ?? const [])
        .cast<String>()
        .toSet(),
    currentStepByStage: _intMap(json['currentStepByStage']),
    completedConversationIds:
        (json['completedConversationIds'] as List<dynamic>? ?? const [])
            .cast<String>()
            .toSet(),
    completedGuidedResponseIds:
        (json['completedGuidedResponseIds'] as List<dynamic>? ?? const [])
            .cast<String>()
            .toSet(),
  );
}

Map<String, int> _intMap(Object? value) =>
    (value as Map<String, dynamic>? ?? const {}).map(
      (key, score) => MapEntry(key, score as int),
    );
