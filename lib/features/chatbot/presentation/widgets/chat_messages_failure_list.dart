import 'package:ai_chatbot/features/chatbot/data/models/chat_message_model/chat_message_model.dart';
import 'package:ai_chatbot/features/chatbot/presentation/widgets/bot_message.dart';
import 'package:ai_chatbot/features/chatbot/presentation/widgets/failure_bubble.dart';
import 'package:ai_chatbot/features/chatbot/presentation/widgets/message_bubble.dart';
import 'package:flutter/material.dart';

class ChatMessagesFailureList extends StatelessWidget {
  const ChatMessagesFailureList({
    super.key,
    required this.messages,
    required this.onRetry,
  });

  final List<ChatMessageModel> messages;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(18, 10, 18, 4),
      itemCount: messages.length + 1,
      itemBuilder: (context, index) {
        if (index == messages.length) {
          return FailureBubble(onRetry: onRetry);
        }

        final message = messages[index];
        final text = message.parts
                ?.map((part) => part.text ?? '')
                .where((part) => part.isNotEmpty)
                .join('\n') ??
            '';
        final isUser = message.role == 'user';

        return isUser
            ? MessageBubble(text: text, isUser: true)
            : BotMessage(text: text);
      },
    );
  }
}
