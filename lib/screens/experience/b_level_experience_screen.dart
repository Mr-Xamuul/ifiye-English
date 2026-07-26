import 'dart:math';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/services/text_to_speech_service.dart';
import '../../core/utils/b_level_assessment_engine.dart';
import '../../data/repositories/cefr_content_repository.dart';
import '../../models/content/b_level_models.dart';
import '../../models/content/content_models.dart';
import '../../models/models.dart';
import '../../providers/app_provider.dart';
import '../../widgets/common_widgets.dart';
import '../../widgets/english_speech_button.dart';

class BLevelExperienceScreen extends StatefulWidget {
  const BLevelExperienceScreen({required this.level, this.unit, super.key});

  final CourseLevel level;
  final BLevelUnit? unit;

  @override
  State<BLevelExperienceScreen> createState() => _BLevelExperienceScreenState();
}

class _BLevelExperienceScreenState extends State<BLevelExperienceScreen> {
  late final Future<BLevelUnit> _unit = widget.unit != null
      ? Future.value(widget.unit)
      : CefrContentRepository().loadBLevelUnit(widget.level.unitFiles.first);

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Habka Khibradda')),
    body: FutureBuilder<BLevelUnit>(
      future: _unit,
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return const Center(child: CircularProgressIndicator());
        }
        if (snapshot.hasError || !snapshot.hasData) {
          return const EmptyState(
            icon: Icons.error_outline,
            message: 'B1 Experience Mode lama furin. Mar kale isku day.',
          );
        }
        return _ExperienceOverview(unit: snapshot.data!);
      },
    ),
  );
}

class _ExperienceOverview extends StatelessWidget {
  const _ExperienceOverview({required this.unit});

  final BLevelUnit unit;

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppProvider>();
    final levelUnlocked = state.courseProgress.hasPassedFinalExam('A2');
    if (!levelUnlocked) {
      return const EmptyState(
        icon: Icons.lock_outline,
        message: 'Gudub A2 Final Exam si B1 Habka Khibradda uu u furmo.',
      );
    }
    final completed = state.bLevelProgress.completedStageIds;
    final totalWeight = unit.stages.fold<double>(
      0,
      (sum, stage) => sum + stage.progressWeight,
    );
    final completedWeight = unit.stages
        .where((stage) => completed.contains(stage.id))
        .fold<double>(0, (sum, stage) => sum + stage.progressWeight);
    final progress = totalWeight == 0 ? 0.0 : completedWeight / totalWeight;
    final current = unit.stages.firstWhere(
      (stage) => !completed.contains(stage.id),
      orElse: () => unit.stages.last,
    );
    final unitComplete = state.bLevelProgress.isUnitComplete(
      unitId: unit.id,
      requiredStageIds: unit.stages
          .where((stage) => stage.required)
          .map((stage) => stage.id),
      speakingStageId: 'b1-u01-s14',
      writingStageId: 'b1-u01-s15',
    );

    return ListView(
      padding: const EdgeInsets.all(18),
      children: [
        AppCard(
          color: Theme.of(context).colorScheme.primaryContainer,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Chip(
                avatar: Icon(Icons.explore_outlined, size: 18),
                label: Text('Experience Mode • Habka Khibradda'),
              ),
              const SizedBox(height: 10),
              Text(
                unit.missionTitleEnglish,
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              Text(
                unit.missionTitleSomali,
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 10),
              Text(unit.missionDescriptionSomali),
              const SizedBox(height: 14),
              LinearProgressIndicator(
                value: progress,
                minHeight: 9,
                borderRadius: BorderRadius.circular(8),
              ),
              const SizedBox(height: 7),
              Text(
                '${(progress * 100).round()}% • ${completed.length}/${unit.stages.length} stages',
              ),
              const SizedBox(height: 12),
              FilledButton.icon(
                onPressed: () => _openStage(context, unit, current),
                icon: const Icon(Icons.play_arrow),
                label: Text(
                  progress == 0 ? 'Bilow hawlgalka' : 'Sii wad khibradda',
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: const [
            Chip(label: Text('Story')),
            Chip(label: Text('Grammar in use')),
            Chip(label: Text('Listening')),
            Chip(label: Text('Speaking')),
            Chip(label: Text('Reading')),
            Chip(label: Text('Writing')),
            Chip(label: Text('Problem solving')),
          ],
        ),
        const SizedBox(height: 18),
        Text(
          'Experience → Understand → Discover → Practise → Solve → Express → Reflect',
          style: Theme.of(
            context,
          ).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 14),
        ...unit.stages.map((stage) {
          final done = completed.contains(stage.id);
          final unlocked = state.isBLevelStageUnlocked(
            stage.previousStageId,
            levelUnlocked: levelUnlocked,
          );
          return Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: AppCard(
              onTap: unlocked
                  ? () => _openStage(context, unit, stage)
                  : () => ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text(
                          'Marka hore dhammaystir stage-ka kaa horreeya.',
                        ),
                      ),
                    ),
              child: Row(
                children: [
                  CircleAvatar(
                    backgroundColor: done
                        ? Colors.green.shade100
                        : unlocked
                        ? Theme.of(context).colorScheme.primaryContainer
                        : Colors.grey.shade200,
                    child: Icon(
                      done
                          ? Icons.check
                          : unlocked
                          ? _iconFor(stage.type)
                          : Icons.lock_outline,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '${stage.order}. ${stage.titleEnglish}',
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                        Text(stage.titleSomali),
                        const SizedBox(height: 5),
                        Wrap(
                          spacing: 6,
                          children: [
                            Text('${stage.estimatedMinutes} daqiiqo'),
                            Text(stage.required ? '• Required' : '• Optional'),
                          ],
                        ),
                        Text(
                          stage.skillTags.join(' • '),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: Theme.of(context).colorScheme.primary,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const Icon(Icons.chevron_right),
                ],
              ),
            ),
          );
        }),
        AppCard(
          color: unitComplete ? Colors.green.shade50 : null,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                unitComplete ? 'Unit 1 waa dhammaatay' : 'Unit 2 — Locked',
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
              Text(
                unitComplete
                    ? 'Assessment-ka waad gudubtay, speaking iyo writing-na waad calaamadisay.'
                    : 'Dhammaystir required stages, Speaking Mission, Writing Mission, kana hel assessment-ka ugu yaraan 70%.',
              ),
            ],
          ),
        ),
      ],
    );
  }

  void _openStage(BuildContext context, BLevelUnit unit, BLevelStage stage) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => _ExperienceStageScreen(unit: unit, stage: stage),
      ),
    );
  }
}

class _ExperienceStageScreen extends StatefulWidget {
  const _ExperienceStageScreen({required this.unit, required this.stage});

  final BLevelUnit unit;
  final BLevelStage stage;

  @override
  State<_ExperienceStageScreen> createState() => _ExperienceStageScreenState();
}

class _ExperienceStageScreenState extends State<_ExperienceStageScreen> {
  final TextToSpeechService _tts = TextToSpeechService();
  bool _transcriptVisible = false;
  final Map<String, String> _answers = {};
  final Map<String, int> _decisionAnswers = {};
  final Map<String, String> _reflectionSelections = {};

  @override
  void dispose() {
    _tts.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final stage = widget.stage;
    final vocabulary = widget.unit.vocabulary
        .where((item) => item.stageId == stage.id)
        .toList();
    final alreadyComplete = context
        .watch<AppProvider>()
        .bLevelProgress
        .isStageCompleted(stage.id);
    return Scaffold(
      appBar: AppBar(
        title: Text('Stage ${stage.order}'),
        actions: [
          if (stage.transcriptEnglish?.isNotEmpty ?? false)
            EnglishSpeechButton(service: _tts, text: stage.transcriptEnglish!),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(18),
        children: [
          Text(
            stage.titleEnglish,
            style: Theme.of(
              context,
            ).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold),
          ),
          Text(
            stage.titleSomali,
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 8),
          Text(stage.explanationSomali),
          const SizedBox(height: 12),
          Wrap(
            spacing: 7,
            runSpacing: 7,
            children: stage.skillTags
                .map((tag) => Chip(label: Text(tag)))
                .toList(),
          ),
          const SizedBox(height: 14),
          if (stage.transcriptEnglish?.isNotEmpty ?? false) ...[
            AppCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Listening first',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  const Text(
                    'Marka hore dhageyso adigoon transcript-ka akhrin. Kadib ka jawaab fikradda guud.',
                  ),
                  const SizedBox(height: 8),
                  FilledButton.tonalIcon(
                    onPressed: () => setState(
                      () => _transcriptVisible = !_transcriptVisible,
                    ),
                    icon: Icon(
                      _transcriptVisible
                          ? Icons.visibility_off
                          : Icons.visibility,
                    ),
                    label: Text(
                      _transcriptVisible
                          ? 'Qari transcript-ka'
                          : 'Muuji transcript-ka',
                    ),
                  ),
                  if (_transcriptVisible) ...[
                    const Divider(height: 24),
                    SelectableText(stage.transcriptEnglish!),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 12),
          ],
          ...stage.contentBlocks.map(
            (block) => Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: AppCard(
                child: SelectableText(
                  block,
                  style: const TextStyle(height: 1.55),
                ),
              ),
            ),
          ),
          if (vocabulary.isNotEmpty) ...[
            Text(
              'Vocabulary Network',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 8),
            ...vocabulary.map(
              (item) => _VocabularyNetworkCard(item: item, tts: _tts),
            ),
          ],
          if (stage.decisions.isNotEmpty) ...[
            Text(
              'Decision Points',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 8),
            ...stage.decisions.map(_decisionCard),
          ],
          if (stage.exercises.isNotEmpty) ...[
            Text('Practice', style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 8),
            ...stage.exercises.map(_exerciseCard),
          ],
          if (stage.modelAnswer != null) ...[
            ExpansionTile(
              title: const Text('Model answer'),
              children: [
                Padding(
                  padding: const EdgeInsets.all(14),
                  child: Text(stage.modelAnswer!),
                ),
              ],
            ),
          ],
          if (stage.checklist.isNotEmpty)
            AppCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Self-assessment checklist',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  ...stage.checklist.map(
                    (item) => Row(
                      children: [
                        const Icon(Icons.check_box_outline_blank, size: 19),
                        const SizedBox(width: 8),
                        Expanded(child: Text(item)),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          if (stage.order == 17) _reflectionCard(),
          const SizedBox(height: 12),
          if (stage.type == BLevelStageType.unitAssessment ||
              stage.completionRule == BLevelCompletionRule.assessment)
            FilledButton.icon(
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => _BLevelAssessmentScreen(
                    unit: widget.unit,
                    assessmentStageId: stage.id,
                  ),
                ),
              ),
              icon: const Icon(Icons.fact_check_outlined),
              label: const Text('Bilow Unit Assessment'),
            )
          else
            FilledButton.icon(
              key: ValueKey('complete-${stage.id}'),
              onPressed: alreadyComplete
                  ? null
                  : () async {
                      final provider = context.read<AppProvider>();
                      await provider.completeBLevelStage(stage.id);
                      if (!context.mounted) return;
                      Navigator.pop(context);
                    },
              icon: Icon(alreadyComplete ? Icons.check_circle : Icons.task_alt),
              label: Text(
                alreadyComplete
                    ? 'Stage-kan waa dhammaatay'
                    : stage.completionRule == BLevelCompletionRule.selfMark
                    ? 'Waxaan dhammeeyay mission-ka'
                    : 'Calaamadee stage-ka inuu dhammaaday',
              ),
            ),
        ],
      ),
    );
  }

  Widget _exerciseCard(PracticeExercise exercise) => AppCard(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          exercise.question,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        ...exercise.options.map(
          (option) => _ChoiceTile(
            text: option,
            selected: _answers[exercise.id] == option,
            onTap: () => setState(() => _answers[exercise.id] = option),
          ),
        ),
        if (_answers.containsKey(exercise.id))
          Text(
            _answers[exercise.id] == exercise.correctAnswer
                ? 'Sax. ${exercise.explanationSomali}'
                : 'Dib u eeg context-ka. ${exercise.explanationSomali}',
            style: TextStyle(
              color: _answers[exercise.id] == exercise.correctAnswer
                  ? Colors.green.shade700
                  : Colors.orange.shade800,
            ),
          ),
      ],
    ),
  );

  Widget _decisionCard(BLevelDecision decision) {
    final selected = _decisionAnswers[decision.id];
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            decision.prompt,
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
          ...List.generate(decision.options.length, (index) {
            final option = decision.options[index];
            return _ChoiceTile(
              text: option.text,
              selected: selected == index,
              onTap: () =>
                  setState(() => _decisionAnswers[decision.id] = index),
            );
          }),
          if (selected != null) Text(decision.options[selected].feedbackSomali),
        ],
      ),
    );
  }

  Widget _reflectionCard() {
    const prompts = [
      'I can describe a past experience.',
      'I can explain what was happening.',
      'I can show which event happened first.',
      'I can describe feelings and reactions.',
      'I can explain a problem and solution.',
      'I can retell a story in order.',
      'I can write a connected personal story.',
    ];
    const options = ['Confident', 'Improving', 'Need more practice'];
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Reflection • Is-qiimayn',
            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 17),
          ),
          const SizedBox(height: 8),
          ...List.generate(prompts.length, (index) {
            final key = '${widget.unit.id}:reflection:$index';
            final selected =
                _reflectionSelections[key] ??
                context.watch<AppProvider>().bLevelProgress.reflections[key];
            return Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(prompts[index]),
                  Wrap(
                    spacing: 6,
                    children: options
                        .map(
                          (option) => ChoiceChip(
                            label: Text(option),
                            selected: selected == option,
                            onSelected: (_) async {
                              setState(
                                () => _reflectionSelections[key] = option,
                              );
                              await context
                                  .read<AppProvider>()
                                  .saveBLevelReflection(key, option);
                            },
                          ),
                        )
                        .toList(),
                  ),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }
}

class _VocabularyNetworkCard extends StatelessWidget {
  const _VocabularyNetworkCard({required this.item, required this.tts});

  final BLevelVocabularyEntry item;
  final TextToSpeechService tts;

  @override
  Widget build(BuildContext context) {
    final savedId = 'word-family:${item.baseWord.toLowerCase()}';
    final state = context.watch<AppProvider>();
    return Padding(
      padding: const EdgeInsets.only(bottom: 9),
      child: AppCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    item.baseWord,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                EnglishSpeechButton(
                  service: tts,
                  text: item.baseWord,
                  compact: true,
                ),
                IconButton(
                  onPressed: () => context.read<AppProvider>().toggleSaved(
                    SavedItem(
                      id: savedId,
                      type: SavedItemType.word,
                      englishText: item.baseWord,
                      somaliText: item.somaliMeaning,
                      lessonId: item.stageId,
                      createdAt: DateTime.now(),
                    ),
                  ),
                  icon: Icon(
                    state.isSaved(savedId)
                        ? Icons.bookmark
                        : Icons.bookmark_border,
                  ),
                ),
              ],
            ),
            Text('${item.somaliMeaning} • ${item.partOfSpeech}'),
            Text('Word family: ${item.wordFamily.join(', ')}'),
            Text('Collocations: ${item.collocations.join(' • ')}'),
            const SizedBox(height: 6),
            Text(item.exampleEnglish),
            Text(
              item.exampleSomali,
              style: const TextStyle(color: Colors.grey),
            ),
            EnglishSpeechButton(
              service: tts,
              text: item.exampleEnglish,
              compact: true,
            ),
          ],
        ),
      ),
    );
  }
}

class _BLevelAssessmentScreen extends StatefulWidget {
  const _BLevelAssessmentScreen({
    required this.unit,
    required this.assessmentStageId,
  });

  final BLevelUnit unit;
  final String assessmentStageId;

  @override
  State<_BLevelAssessmentScreen> createState() =>
      _BLevelAssessmentScreenState();
}

class _BLevelAssessmentScreenState extends State<_BLevelAssessmentScreen> {
  static const _engine = BLevelAssessmentEngine();
  late List<PracticeExercise> _questions;
  final Map<String, String> _answers = {};
  BLevelAssessmentResult? _result;

  @override
  void initState() {
    super.initState();
    _newAttempt();
  }

  void _newAttempt() {
    _questions = _engine.createAttempt(
      widget.unit.assessment,
      random: Random(),
    );
    _answers.clear();
    _result = null;
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('B1 Unit 1 Assessment')),
    body: _result == null ? _quiz() : _results(),
  );

  Widget _quiz() => ListView(
    padding: const EdgeInsets.all(18),
    children: [
      Text(
        '60 su’aalood • Passing score 70%',
        style: Theme.of(context).textTheme.titleLarge,
      ),
      const SizedBox(height: 12),
      ...List.generate(_questions.length, (index) {
        final question = _questions[index];
        return Padding(
          padding: const EdgeInsets.only(bottom: 9),
          child: AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${index + 1}. ${question.question}',
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                ...question.options.map(
                  (option) => _ChoiceTile(
                    text: option,
                    selected: _answers[question.id] == option,
                    onTap: () => setState(() => _answers[question.id] = option),
                  ),
                ),
              ],
            ),
          ),
        );
      }),
      FilledButton(
        onPressed: _submit,
        child: Text('Gudbi jawaabaha (${_answers.length}/60)'),
      ),
    ],
  );

  Future<void> _submit() async {
    final result = _engine.score(_questions, _answers);
    await context
        .read<AppProvider>()
        .recordBLevelAssessment(widget.unit.id, result.score, {
          for (final entry in result.categoryScores.entries)
            '${widget.unit.id}:${entry.key}': entry.value,
        });
    if (result.passed && mounted) {
      await context.read<AppProvider>().completeBLevelStage(
        widget.assessmentStageId,
      );
    }
    if (mounted) setState(() => _result = result);
  }

  Widget _results() {
    final result = _result!;
    final orderedAreas = result.categoryScores.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    return ListView(
      padding: const EdgeInsets.all(18),
      children: [
        Icon(
          result.passed ? Icons.verified : Icons.replay_circle_filled,
          size: 72,
          color: result.passed ? Colors.green : Colors.orange,
        ),
        Text(
          '${result.score}%',
          textAlign: TextAlign.center,
          style: Theme.of(
            context,
          ).textTheme.displaySmall?.copyWith(fontWeight: FontWeight.bold),
        ),
        Text(
          result.passed ? 'Waad gudubtay' : 'Weli tababar ayaad u baahan tahay',
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 12),
        Text(
          'Sax: ${result.correct} • Khalad/aan laga jawaabin: ${result.incorrect}',
        ),
        const SizedBox(height: 12),
        ...result.categoryScores.entries.map(
          (entry) => ListTile(
            title: Text(entry.key),
            trailing: Text('${entry.value}%'),
          ),
        ),
        if (orderedAreas.isNotEmpty) ...[
          Text(
            'Meelaha ugu xooggan: ${orderedAreas.take(2).map((entry) => entry.key).join(', ')}',
          ),
          Text(
            'Meelaha tababarka u baahan: ${orderedAreas.reversed.take(2).map((entry) => entry.key).join(', ')}',
          ),
          const SizedBox(height: 12),
        ],
        if (result.weakStageIds.isNotEmpty)
          AppCard(
            child: Text('Dib u eeg stages: ${result.weakStageIds.join(', ')}'),
          ),
        FilledButton.tonalIcon(
          onPressed: () => setState(_newAttempt),
          icon: const Icon(Icons.refresh),
          label: const Text('Mar kale qaado'),
        ),
        const SizedBox(height: 8),
        OutlinedButton(
          onPressed: () =>
              Navigator.popUntil(context, (route) => route.isFirst),
          child: const Text('Ku noqo Levels'),
        ),
      ],
    );
  }
}

IconData _iconFor(BLevelStageType type) => switch (type) {
  BLevelStageType.missionIntroduction => Icons.flag_outlined,
  BLevelStageType.storyEpisode => Icons.auto_stories_outlined,
  BLevelStageType.languageDiscovery => Icons.lightbulb_outline,
  BLevelStageType.vocabularyNetwork => Icons.hub_outlined,
  BLevelStageType.listeningChallenge => Icons.headphones_outlined,
  BLevelStageType.grammarInContext => Icons.schema_outlined,
  BLevelStageType.conversationLab => Icons.forum_outlined,
  BLevelStageType.problemSolving => Icons.psychology_outlined,
  BLevelStageType.readingInContext => Icons.menu_book_outlined,
  BLevelStageType.realWorldDocument => Icons.description_outlined,
  BLevelStageType.speakingMission => Icons.record_voice_over_outlined,
  BLevelStageType.writingMission => Icons.edit_note_outlined,
  BLevelStageType.grammarRepair => Icons.build_outlined,
  BLevelStageType.finalScenario => Icons.fact_check_outlined,
  BLevelStageType.reflection => Icons.self_improvement_outlined,
  BLevelStageType.unitAssessment => Icons.quiz_outlined,
};

class _ChoiceTile extends StatelessWidget {
  const _ChoiceTile({
    required this.text,
    required this.selected,
    required this.onTap,
  });

  final String text;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => ListTile(
    contentPadding: EdgeInsets.zero,
    onTap: onTap,
    leading: Icon(
      selected ? Icons.radio_button_checked : Icons.radio_button_unchecked,
      color: selected ? Theme.of(context).colorScheme.primary : Colors.grey,
    ),
    title: Text(text),
  );
}
