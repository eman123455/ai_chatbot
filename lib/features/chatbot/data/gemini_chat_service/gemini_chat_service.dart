import 'package:ai_chatbot/core/constants/constants.dart';
import 'package:ai_chatbot/core/services/api_service.dart';
import 'package:ai_chatbot/features/chatbot/data/models/chat_message_model/chat_message_model.dart';
import 'package:ai_chatbot/features/chatbot/data/models/gemini_response_model/gemini_response_model.dart';
import 'package:dio/dio.dart';

class GeminiChatService {
  final ApiService _apiService;
  final String apiKey;
  GeminiChatService({ApiService? apiService, required this.apiKey})
      : _apiService =
            apiService ?? ApiService(baseUrl: Constants.geminiBaseUrl);

  Future<ChatMessageModel> sendMessage(List<ChatMessageModel> messages) async {
    late Exception exception;
    for (int i = 0; i < 3; i++) {
      try {
        final response = await _apiService.post(
          endpoint: '/v1beta/models/gemini-3.5-flash:generateContent',
          data: {
            'contents': messages.map((message) => message.toJson()).toList(),
          },
          headers: {
            'x-goog-api-key': apiKey,
            'Content-Type': 'application/json',
          },
        );

        final responseModel = GeminiResponseModel.fromJson(response.data);

        return ChatMessageModel(
          role: responseModel.role ?? 'model',
          parts: responseModel.parts,
        );
      } on DioException catch (e) {
        exception = e;
        if (!isRetryableDioException(e)) {
          rethrow; // If it's not a retryable error, rethrow the exception
        }
        if (i < 2) {
          await Future.delayed(
            Duration(seconds: (i + 1)),
          ); //Future delay
        }
      }
    }
    throw exception;
  }

  bool isRetryableDioException(DioException e) {
    // Check for network errors or server errors (5xx)
    return e.type == DioExceptionType.connectionTimeout ||
        e.type == DioExceptionType.receiveTimeout ||
        e.type == DioExceptionType.sendTimeout ||
        e.type == DioExceptionType.connectionError ||
        (e.response?.statusCode != null &&
            (e.response!.statusCode == 408 ||
                e.response!.statusCode == 429 ||
                e.response!.statusCode! >= 500));
  }
}

// case 1 : sucess from the first attempt
// case 2 : fail from the first attempt and success from the second attempt
// case 3 : fail from the first and second attempt and success from the third attempt
// case 4 : fail from the first, second and third attempt and throw exception
// case 5 : fail from the first attempt and throw exception
