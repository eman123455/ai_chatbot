import 'package:ai_chatbot/features/chatbot/data/models/chat_message_model/chat_message_model.dart';
import 'package:ai_chatbot/features/chatbot/presentation/widgets/chat_messages_failure_list.dart';
import 'package:ai_chatbot/features/chatbot/presentation/widgets/chat_messages_list.dart';
import 'package:ai_chatbot/features/chatbot/presentation/widgets/chat_messages_loading_list.dart';
import 'package:flutter/material.dart';

class Conversation extends StatelessWidget {
  const Conversation({
    super.key,
    required this.messages,
    this.isLoading = false,
    this.errorMessage,
    this.onRetry,
  });

  final List<ChatMessageModel> messages;
  final bool isLoading;
  final String? errorMessage;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return ChatMessagesLoadingList(messages: messages);
    }
    if (errorMessage != null) {
      return ChatMessagesFailureList(
        messages: messages,
        onRetry: onRetry,
      );
    }
    return ChatMessagesList(messages: messages);
  }
}
