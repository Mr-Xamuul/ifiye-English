class BLevelProgress {
  const BLevelProgress({
    this.version = 1,
    this.completedStageIds = const {},
    this.assessmentScores = const {},
    this.assessmentAttempts = const {},
    this.skillScores = const {},
    this.reflections = const {},
  });

  final int version;
  final Set<String> completedStageIds;
  final Map<String, int> assessmentScores;
  final Map<String, int> assessmentAttempts;
  final Map<String, int> skillScores;
  final Map<String, String> reflections;

  bool isStageCompleted(String stageId) => completedStageIds.contains(stageId);
  bool hasPassedAssessment(String unitId) =>
      (assessmentScores[unitId] ?? 0) >= 70;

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
  );
}

Map<String, int> _intMap(Object? value) =>
    (value as Map<String, dynamic>? ?? const {}).map(
      (key, score) => MapEntry(key, score as int),
    );
