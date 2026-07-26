import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ifiye_english/core/services/text_to_speech_service.dart';
import 'package:ifiye_english/data/repositories/cefr_content_repository.dart';
import 'package:ifiye_english/models/content/b_level_models.dart';
import 'package:ifiye_english/models/content/b_level_progress.dart';
import 'package:ifiye_english/widgets/learning_chat_conversation.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late BLevelUnit unit;

  setUpAll(() async {
    unit = await CefrContentRepository(
      bundle: rootBundle,
    ).loadBLevelUnit('assets/content/b1/unit_01.json');
  });

  test('all 17 stages use ordered, linked, short learning steps', () {
    expect(unit.stages, hasLength(17));
    final allIds = <String>{};
    for (final stage in unit.stages) {
      expect(stage.learningSteps, isNotEmpty);
      for (var index = 0; index < stage.learningSteps.length; index++) {
        final step = stage.learningSteps[index];
        expect(allIds.add(step.id), isTrue);
        expect(step.stageId, stage.id);
        expect(step.order, index + 1);
        expect(
          step.nextStepId,
          index == stage.learningSteps.length - 1
              ? isNull
              : stage.learningSteps[index + 1].id,
        );
        if (step.type == LearningStepType.shortReading) {
          final words = step.content.join(' ').split(RegExp(r'\s+')).length;
          expect(words, inInclusiveRange(60, 120));
        }
      }
    }
    expect(unit.stages.first.learningSteps, hasLength(4));
    expect(unit.stages[1].learningSteps, hasLength(6));
  });

  test('chat inventory, participants, messages and listening are valid', () {
    final complete = unit.chats.where((chat) => !chat.isSupporting).toList();
    final supporting = unit.chats.where((chat) => chat.isSupporting).toList();
    expect(complete.length, greaterThanOrEqualTo(12));
    expect(supporting.length, greaterThanOrEqualTo(6));
    expect(
      unit.chats.where((chat) => chat.isGroup).length,
      greaterThanOrEqualTo(2),
    );
    expect(
      unit.chats.where((chat) => chat.isSimulator).length,
      greaterThanOrEqualTo(2),
    );
    expect(
      unit.chats.where((chat) => chat.listenFirst).length,
      greaterThanOrEqualTo(2),
    );

    final messageIds = <String>{};
    for (final chat in unit.chats) {
      final participantIds = chat.participants.map((item) => item.id).toSet();
      expect(
        chat.messages.length,
        chat.isSupporting ? greaterThanOrEqualTo(6) : greaterThanOrEqualTo(8),
      );
      for (final message in chat.messages) {
        expect(messageIds.add(message.id), isTrue);
        expect(participantIds, contains(message.participantId));
        expect(message.englishText.trim(), isNotEmpty);
        expect(message.somaliTranslation.trim(), isNotEmpty);
        expect(message.ttsEnabled, isTrue);
        expect(message.tone, isNotEmpty);
        expect(message.formality, isNotEmpty);
      }
    }
  });

  test('alternative expressions and guided-response metadata are complete', () {
    expect(unit.alternativeExpressionGroups.length, greaterThanOrEqualTo(5));
    expect(
      unit.alternativeExpressionGroups.every(
        (group) =>
            group.expressions.length >= 3 &&
            group.expressions.every(
              (item) =>
                  item.englishText.isNotEmpty &&
                  item.somaliMeaning.isNotEmpty &&
                  item.tone.isNotEmpty &&
                  item.formality.isNotEmpty &&
                  item.naturalReply.isNotEmpty,
            ),
      ),
      isTrue,
    );
    final guided = unit.stages
        .expand((stage) => stage.learningSteps)
        .where((step) => step.type == LearningStepType.guidedResponse);
    expect(guided, isNotEmpty);
    for (final step in guided) {
      expect(
        step.guidedResponses.map((item) => item.quality).toSet(),
        containsAll(GuidedResponseQuality.values),
      );
    }
  });

  test('required steps block completion while optional steps do not', () {
    final allSteps = unit.stages.expand((stage) => stage.learningSteps);
    final requiredIds = allSteps
        .where((step) => step.isRequired)
        .map((step) => step.id)
        .toSet();
    final optionalIds = allSteps
        .where((step) => !step.isRequired)
        .map((step) => step.id)
        .toSet();
    expect(optionalIds, isNotEmpty);
    expect(
      BLevelProgress(
        completedStepIds: requiredIds,
      ).areRequiredStepsComplete(requiredIds),
      isTrue,
    );
    expect(
      BLevelProgress(
        completedStepIds: requiredIds.difference({requiredIds.first}),
      ).areRequiredStepsComplete(requiredIds),
      isFalse,
    );
  });

  test('assessment has exact conversation-first 60-question distribution', () {
    expect(unit.assessment.distribution, const {
      'conversation': 12,
      'response': 10,
      'vocabulary': 8,
      'grammar': 12,
      'sequencing': 6,
      'problem': 6,
      'reading': 4,
      'organisation': 2,
    });
    final conversationBased =
        unit.assessment.distribution['conversation']! +
        unit.assessment.distribution['response']! +
        unit.assessment.distribution['sequencing']! +
        unit.assessment.distribution['problem']!;
    expect(conversationBased / 60, greaterThanOrEqualTo(.4));
    expect(
      unit.assessment.distribution['grammar']! / 60,
      lessThanOrEqualTo(.3),
    );
  });

  testWidgets('chat bubbles align, translation toggles and TTS is accessible', (
    tester,
  ) async {
    final service = TextToSpeechService(engine: _FakeEngine());
    addTearDown(service.dispose);
    final chat = unit.chats.firstWhere((item) => !item.listenFirst);
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: LearningChatConversation(chat: chat, tts: service),
        ),
      ),
    );
    expect(
      find.byKey(ValueKey('chat-bubble-left-${chat.messages.first.id}')),
      findsOneWidget,
    );
    expect(
      find.byKey(ValueKey('chat-bubble-right-${chat.messages[1].id}')),
      findsOneWidget,
    );
    expect(find.byType(IconButton), findsWidgets);
    expect(find.text(chat.messages.first.somaliTranslation), findsNothing);
    await tester.tap(find.text('Macnaha').first);
    await tester.pump();
    expect(find.text(chat.messages.first.somaliTranslation), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}

class _FakeEngine implements TextToSpeechEngine {
  @override
  Future<dynamic> awaitSpeakCompletion(bool awaitCompletion) async => 1;
  @override
  Future<dynamic> getLanguages() async => ['en-US'];
  @override
  Future<dynamic> setLanguage(String language) async => 1;
  @override
  Future<dynamic> setPitch(double pitch) async => 1;
  @override
  Future<dynamic> setSpeechRate(double rate) async => 1;
  @override
  Future<dynamic> setVolume(double volume) async => 1;
  @override
  Future<dynamic> speak(String text) async => 1;
  @override
  Future<dynamic> stop() async => 1;
  @override
  void setCancelHandler(VoidCallback handler) {}
  @override
  void setCompletionHandler(VoidCallback handler) {}
  @override
  void setErrorHandler(void Function(dynamic message) handler) {}
  @override
  void setStartHandler(VoidCallback handler) {}
}
