import 'package:ai_chatbot/core/services/api_service.dart';
import 'package:ai_chatbot/features/chatbot/data/gemini_chat_service/gemini_chat_service.dart';
import 'package:ai_chatbot/features/chatbot/data/models/chat_message_model/chat_message_model.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockApiService extends Mock implements ApiService {}

void main() {
  late MockApiService mockApiService;
  late GeminiChatService geminiChatService;

  setUp(() {
    mockApiService = MockApiService();
    geminiChatService = GeminiChatService(
      apiService: mockApiService,
      apiKey: 'fake_api_key',
    );
  });

  group('retry logic', () {
    test('success from first attempt', () async {
      when(
        () => mockApiService.post(
          endpoint: any(named: 'endpoint'),
          data: any(named: 'data'),
          headers: any(named: 'headers'),
        ),
      ).thenAnswer(
        (_) async => Response(
          requestOptions: RequestOptions(path: ''),
          data: {
            'candidates': [
              {
                'content': {
                  'role': 'model',
                  'parts': [
                    {'text': 'response text'},
                  ],
                },
              },
            ],
          },
        ),
      );
      var result = await geminiChatService.sendMessage([]);
      // success from first attempt, so the post method should be called only once
      verify(
        () => mockApiService.post(
          endpoint: any(named: 'endpoint'),
          data: any(named: 'data'),
          headers: any(named: 'headers'),
        ),
      ).called(1);
      //same type as ChatMessageModel
      expect(result, isA<ChatMessageModel>());
    });
    test('failed in first attemp then success in second attemp', () async {
      int counter = 0;
      when(
        () => mockApiService.post(
          endpoint: any(named: 'endpoint'),
          data: any(named: 'data'),
          headers: any(named: 'headers'),
        ),
      ).thenAnswer((_) async {
        counter++;
        if (counter == 1) {
          throw DioException(
            requestOptions: RequestOptions(path: ''),
            type: DioExceptionType.connectionError,
          );
        }
        return Response(
          requestOptions: RequestOptions(path: ''),
          data: {
            'candidates': [
              {
                'content': {
                  'role': 'model',
                  'parts': [
                    {'text': 'response text'},
                  ],
                },
              },
            ],
          },
        );
      });
      var result = await geminiChatService.sendMessage([]);
      // success from second attempt, so the post method should be called twice
      verify(
        () => mockApiService.post(
          endpoint: any(named: 'endpoint'),
          data: any(named: 'data'),
          headers: any(named: 'headers'),
        ),
      ).called(2);
      //same type as ChatMessageModel
      expect(result, isA<ChatMessageModel>());
    });
    test('failed in first attemp,failed in second attemp then success in third attemp', () async {
      int counter = 0;
      when(
        () => mockApiService.post(
          endpoint: any(named: 'endpoint'),
          data: any(named: 'data'),
          headers: any(named: 'headers'),
        ),
      ).thenAnswer((_) async {
        counter++;
        if (counter == 3) {
          return Response(
            requestOptions: RequestOptions(path: ''),
            data: {
              'candidates': [
                {
                  'content': {
                    'role': 'model',
                    'parts': [
                      {'text': 'response text'},
                    ],
                  },
                },
              ],
            },
          );
        }
      
          throw DioException(
            requestOptions: RequestOptions(path: ''),
            type: DioExceptionType.connectionError,
          );
        
        
      });
      var result = await geminiChatService.sendMessage([]);
      // success from second attempt, so the post method should be called twice
      verify(
        () => mockApiService.post(
          endpoint: any(named: 'endpoint'),
          data: any(named: 'data'),
          headers: any(named: 'headers'),
        ),
      ).called(3);
      //same type as ChatMessageModel
      expect(result, isA<ChatMessageModel>());
    });
    test('failed in first attemp,throw non retrable exception ', () async {
      when(
        () => mockApiService.post(
          endpoint: any(named: 'endpoint'),
          data: any(named: 'data'),
          headers: any(named: 'headers'),
        ),
      ).thenAnswer((_) async {
        
          throw DioException(
            requestOptions: RequestOptions(path: ''),
            type: DioExceptionType.badResponse,
          );
    
      });
    await   expectLater(geminiChatService.sendMessage([]), throwsA(isA<DioException>()));
      
      // success from second attempt, so the post method should be called twice
      var count =verify(
        () => mockApiService.post(
          endpoint: any(named: 'endpoint'),
          data: any(named: 'data'),
          headers: any(named: 'headers'),
        ),
      ).callCount;
      //same type as ChatMessageModel
      expect(count, equals(1));
    });
    test('failed in third attemp, ', () async {
      when(
        () => mockApiService.post(
          endpoint: any(named: 'endpoint'),
          data: any(named: 'data'),
          headers: any(named: 'headers'),
        ),
      ).thenAnswer((_) async {
        
          throw DioException(
            requestOptions: RequestOptions(path: ''),
            type: DioExceptionType.connectionError,
          );
    
      });
    await   expectLater(geminiChatService.sendMessage([]), throwsA(isA<DioException>()));
      
      // success from second attempt, so the post method should be called twice
      var count =verify(
        () => mockApiService.post(
          endpoint: any(named: 'endpoint'),
          data: any(named: 'data'),
          headers: any(named: 'headers'),
        ),
      ).callCount;
      //same type as ChatMessageModel
      expect(count, equals(3));
    });
  });
}
