import 'package:flutter/material.dart';

import '../core/services/text_to_speech_service.dart';
import '../models/content/b_level_models.dart';
import 'common_widgets.dart';
import 'english_speech_button.dart';

class LearningChatConversation extends StatefulWidget {
  const LearningChatConversation({
    required this.chat,
    required this.tts,
    this.forceListenFirst = false,
    super.key,
  });

  final LearningChat chat;
  final TextToSpeechService tts;
  final bool forceListenFirst;

  @override
  State<LearningChatConversation> createState() =>
      _LearningChatConversationState();
}

class _LearningChatConversationState extends State<LearningChatConversation> {
  final Set<String> _translations = {};
  late bool _messagesVisible =
      !(widget.forceListenFirst || widget.chat.listenFirst);

  @override
  Widget build(BuildContext context) {
    final chat = widget.chat;
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              CircleAvatar(
                child: Text(
                  chat.participants.map((item) => item.name[0]).take(2).join(),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      chat.titleEnglish,
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    Text(
                      chat.contextSomali,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
            ],
          ),
          const Divider(height: 24),
          if (!_messagesVisible) ...[
            const Icon(Icons.graphic_eq, size: 48),
            const Text(
              'Marka hore fariimaha mid-mid u dhegayso. Transcript-ku waa qarsoon yahay.',
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 10),
            Wrap(
              alignment: WrapAlignment.center,
              spacing: 4,
              children: chat.messages
                  .map(
                    (message) => EnglishSpeechButton(
                      service: widget.tts,
                      text: message.englishText,
                      compact: true,
                      playSemanticLabel: 'Play English message',
                      stopSemanticLabel: 'Stop English message',
                    ),
                  )
                  .toList(),
            ),
            OutlinedButton.icon(
              onPressed: () => setState(() => _messagesVisible = true),
              icon: const Icon(Icons.visibility),
              label: const Text('Muuji fariimaha'),
            ),
          ] else
            ConstrainedBox(
              constraints: const BoxConstraints(maxHeight: 480),
              child: ListView.builder(
                shrinkWrap: true,
                itemCount: chat.messages.length,
                itemBuilder: (context, index) {
                  final message = chat.messages[index];
                  final speaker = chat.participants.firstWhere(
                    (item) => item.id == message.participantId,
                  );
                  return _ChatBubble(
                    key: ValueKey(
                      'chat-bubble-${speaker.alignment.name}-${message.id}',
                    ),
                    message: message,
                    speaker: speaker,
                    tts: widget.tts,
                    translationVisible: _translations.contains(message.id),
                    onToggleTranslation: () => setState(() {
                      if (!_translations.add(message.id)) {
                        _translations.remove(message.id);
                      }
                    }),
                  );
                },
              ),
            ),
        ],
      ),
    );
  }
}

class _ChatBubble extends StatelessWidget {
  const _ChatBubble({
    required this.message,
    required this.speaker,
    required this.tts,
    required this.translationVisible,
    required this.onToggleTranslation,
    super.key,
  });

  final LearningChatMessage message;
  final ChatParticipant speaker;
  final TextToSpeechService tts;
  final bool translationVisible;
  final VoidCallback onToggleTranslation;

  @override
  Widget build(BuildContext context) {
    final right = speaker.alignment == ChatAlignment.right;
    return Semantics(
      label: right ? 'Right chat bubble' : 'Left chat bubble',
      child: Align(
        alignment: right ? Alignment.centerRight : Alignment.centerLeft,
        child: Container(
          constraints: BoxConstraints(
            maxWidth: MediaQuery.sizeOf(context).width * .76,
          ),
          margin: const EdgeInsets.only(bottom: 10),
          padding: const EdgeInsets.fromLTRB(12, 9, 8, 7),
          decoration: BoxDecoration(
            color: right
                ? Theme.of(context).colorScheme.primaryContainer
                : Theme.of(context).colorScheme.surfaceContainerHighest,
            borderRadius: BorderRadius.only(
              topLeft: const Radius.circular(16),
              topRight: const Radius.circular(16),
              bottomLeft: Radius.circular(right ? 16 : 3),
              bottomRight: Radius.circular(right ? 3 : 16),
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                speaker.name,
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: Theme.of(context).colorScheme.primary,
                  fontSize: 12,
                ),
              ),
              const SizedBox(height: 3),
              SelectableText(message.englishText),
              if (message.highlightedPhrase.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.only(top: 5),
                  child: Text(
                    'Useful: ${message.highlightedPhrase}',
                    style: const TextStyle(
                      fontWeight: FontWeight.w600,
                      fontSize: 12,
                    ),
                  ),
                ),
              if (translationVisible) ...[
                const Divider(),
                Text(message.somaliTranslation),
              ],
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextButton(
                    onPressed: onToggleTranslation,
                    child: Text(translationVisible ? 'Qari' : 'Macnaha'),
                  ),
                  if (message.ttsEnabled)
                    EnglishSpeechButton(
                      service: tts,
                      text: message.englishText,
                      compact: true,
                      playSemanticLabel: 'Play English message',
                      stopSemanticLabel: 'Stop English message',
                    ),
                  Flexible(
                    child: Text(
                      '${message.tone} • ${message.formality} • ${message.timestamp}',
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.labelSmall,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
