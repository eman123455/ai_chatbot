import 'package:ai_chatbot/features/chatbot/data/models/chat_message_model/chat_message_model.dart';
import 'package:ai_chatbot/features/chatbot/data/gemini_chat_repo/gemini_chat_repo.dart';
import 'package:bloc/bloc.dart';
import 'package:meta/meta.dart';

part 'gemini_chat_state.dart';

class GeminiChatCubit extends Cubit<GeminiChatState> {
  GeminiChatCubit({required this.geminiChatRepo})
    : super(GeminiChatInitial());

  final GeminiChatRepo geminiChatRepo;

  final List<ChatMessageModel> messages = [];

  Future<void> sendMessage(String text) async {
    messages.add(ChatMessageModel.user(text));
    await _sendMessages();
  }

  Future<void> retryLastMessage() async {
    if (state is! GeminiChatError ||
        messages.isEmpty ||
        messages.last.role != 'user') {
      return;
    }

    await _sendMessages();
  }

  Future<void> _sendMessages() async {
    emit(GeminiChatLoading());

    try {
      final response = await geminiChatRepo.sendMessage(messages);

      messages.add(response);
      emit(GeminiChatSuccessful(messages: List.unmodifiable(messages)));
    } catch (e) {
      emit(GeminiChatError(e.toString()));
    }
  }
}
