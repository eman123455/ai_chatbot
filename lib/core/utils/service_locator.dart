import 'package:ai_chatbot/core/constants/constants.dart';
import 'package:ai_chatbot/core/services/api_service.dart';
import 'package:ai_chatbot/features/chatbot/data/gemini_chat_repo/gemini_chat_repo_implementation.dart';
import 'package:ai_chatbot/features/chatbot/data/gemini_chat_service/gemini_chat_service.dart';
import 'package:ai_chatbot/features/chatbot/presentation/manager/cubit/gemini_chat_cubit.dart';
import 'package:get_it/get_it.dart';

final getIt = GetIt.instance;

void serviceLocator() {
  getIt.registerSingleton<ApiService>(ApiService(baseUrl: Constants.geminiBaseUrl));
  getIt.registerLazySingleton<GeminiChatService>(() => GeminiChatService(apiKey: Constants.geminiApiKey, apiService: getIt<ApiService>()));
  getIt.registerLazySingleton<GeminiChatRepoImplementation>(() => GeminiChatRepoImplementation(getIt<GeminiChatService>()));
  getIt.registerFactory(() => GeminiChatCubit(geminiChatRepo: getIt<GeminiChatRepoImplementation>()));
}
