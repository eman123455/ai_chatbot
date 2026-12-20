import 'package:ai_chatbot/features/chatbot/data/models/chat_message_model/chat_message_model.dart';
import 'package:ai_chatbot/features/chatbot/presentation/widgets/bot_message.dart';
import 'package:ai_chatbot/features/chatbot/presentation/widgets/message_bubble.dart';
import 'package:flutter/material.dart';

class ChatMessagesLoadingList extends StatelessWidget {
  const ChatMessagesLoadingList({
    super.key,
    required this.messages,
  });

  final List<ChatMessageModel> messages;

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(18, 10, 18, 4),
      itemCount: messages.length + 1,
      itemBuilder: (context, index) {
        if (index == messages.length) {
          return const BotMessage(text: '', isLoading: true);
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
