import 'package:ai_chatbot/features/chatbot/data/gemini_chat_repo/gemini_chat_repo_implementation.dart';
import 'package:ai_chatbot/features/chatbot/data/gemini_chat_service/gemini_chat_service.dart';
import 'package:ai_chatbot/features/chatbot/data/models/chat_message_model/chat_message_model.dart';
import 'package:ai_chatbot/features/chatbot/data/models/chat_message_model/part.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
class MockGeminiChatService  extends Mock implements GeminiChatService {

  
}

void main() {
  late GeminiChatRepoImplementation geminiChatRepoImplementation;
  late MockGeminiChatService mockGeminiChatService;
  late ChatMessageModel chatMessageModel;
  setUp(() {
    mockGeminiChatService = MockGeminiChatService();
    chatMessageModel = ChatMessageModel(parts: [Part(text: 'test')], role: 'user');
    geminiChatRepoImplementation = GeminiChatRepoImplementation(
      mockGeminiChatService
    );
  });

  group('Validation logic in sendmessages method', () {
    test('messages length doesnot change if it less than or equal 20', (){
      // mock the sendMessage method of the GeminiChatService to return a ChatMessageModel when called with any argument
    // when(() => mockGeminiChatService.sendMessage(any())).thenAnswer((_) async => chatMessageModel);
  List<ChatMessageModel>  messages = List.generate(20, (index) => chatMessageModel);
    // var result= await  geminiChatRepoImplementation.sendMessage(messages);
  // var expectedMessages = verify(() => mockGeminiChatService.sendMessage(captureAny())).captured.single as List<ChatMessageModel>;
  // expect(expectedMessages.length, equals(messages.length));
    var result= geminiChatRepoImplementation.applyChatMessagesHistoryPolicy(messages);
    expect(result.length, equals(messages.length));
    

    
    }
    );
    test('messages length is reduced to 5 if it greater than 20', (){
    // when(() => mockGeminiChatService.sendMessage(any())).thenAnswer((_) async => chatMessageModel);
  List<ChatMessageModel>  messages = List.generate(5, (index) => chatMessageModel);
  //   var result= await  geminiChatRepoImplementation.sendMessage(messages);
  // var expectedMessages = verify(() => mockGeminiChatService.sendMessage(captureAny())).captured.single as List<ChatMessageModel>;
  //   expect(expectedMessages.length, equals(5));
    var result=   geminiChatRepoImplementation.applyChatMessagesHistoryPolicy(messages);
    expect(result.length, equals(5));

    
    }
    );
  });
}
