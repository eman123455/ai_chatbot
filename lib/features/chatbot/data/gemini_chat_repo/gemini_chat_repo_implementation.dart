import 'package:ai_chatbot/features/chatbot/data/gemini_chat_repo/gemini_chat_repo.dart';
import 'package:ai_chatbot/features/chatbot/data/gemini_chat_service/gemini_chat_service.dart';
import 'package:ai_chatbot/features/chatbot/data/models/chat_message_model/chat_message_model.dart';

class GeminiChatRepoImplementation implements GeminiChatRepo {
  final GeminiChatService _geminiChatService;

  GeminiChatRepoImplementation(this._geminiChatService);

  @override
  Future<ChatMessageModel> sendMessage(List<ChatMessageModel> messages) async {
    messages = applyChatMessagesHistoryPolicy(messages);
    return await _geminiChatService.sendMessage(messages);
  }

// single responsibility principle: This method is responsible for applying the chat messages history policy,
// which is to limit the number of messages sent to the service. It does not handle sending messages or any other logic,
// thus adhering to the single responsibility principle.
//  now we shouldn't  mock this method in the test because it is a pure function that does not depend on any external state or services.
  List<ChatMessageModel> applyChatMessagesHistoryPolicy(List<ChatMessageModel> messages) {
    if(messages.length>20){
      messages = messages.sublist(messages.length-5);
    }
    return messages;
  }
  
}