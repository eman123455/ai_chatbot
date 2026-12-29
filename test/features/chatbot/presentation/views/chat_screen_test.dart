import 'package:ai_chatbot/core/utils/service_locator.dart';
import 'package:ai_chatbot/features/chatbot/data/gemini_chat_repo/gemini_chat_repo.dart';
import 'package:ai_chatbot/features/chatbot/data/models/chat_message_model/chat_message_model.dart';
import 'package:ai_chatbot/features/chatbot/data/models/chat_message_model/part.dart';
import 'package:ai_chatbot/features/chatbot/presentation/manager/cubit/gemini_chat_cubit.dart';
import 'package:ai_chatbot/features/chatbot/presentation/views/chat_screen.dart';
import 'package:ai_chatbot/features/chatbot/presentation/widgets/bot_message.dart';
import 'package:ai_chatbot/features/chatbot/presentation/widgets/failure_bubble.dart';
import 'package:ai_chatbot/features/chatbot/presentation/widgets/loading_bubble.dart';
import 'package:ai_chatbot/features/chatbot/presentation/widgets/message_bubble.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

// send message and expect sucess
// send message and expect failure then retry and expect success
// send message and expect failure then retry and expect failure
// send message and expect failure then send message  and expect failure removed
// expect loading indicator when sending message
// send message and expect loading
class MockGeminiChatRepo extends Mock implements GeminiChatRepo {}

void main() {
  late MockGeminiChatRepo mockGeminiChatRepo;
  setUp(() async {
    mockGeminiChatRepo = MockGeminiChatRepo();
    await getIt.reset();
    getIt.registerSingleton<GeminiChatRepo>(mockGeminiChatRepo);
    getIt.registerFactory(
      () => GeminiChatCubit(geminiChatRepo: getIt<GeminiChatRepo>()),
    );
  });
  group('send message flow', () {
    testWidgets('loading indicator on send', (tester) async {
      when(() => mockGeminiChatRepo.sendMessage(any())).thenAnswer((_) async {
        return Future.delayed(
          const Duration(seconds: 1),
          () => ChatMessageModel(
            parts: [Part(text: '')],
            role: 'user',
          ),
        );
      });
      // run
      await tester.pumpWidget(MaterialApp(home: Scaffold(body: ChatScreen())));
      await tester.pumpAndSettle();
      var textfield = find.byKey(const Key('chat_input_bar_text_field'));
      await tester.enterText(textfield, 'Hello ');
      await tester.pumpAndSettle(); // to generate frames and input appear
      var iconbutton = find.byIcon(Icons.send_rounded);
      await tester.tap(iconbutton);
      await tester.pump(); // generate one frame
      expect(find.byType(LoadingBubble), findsOneWidget);
      await tester.pumpAndSettle();
    });
    testWidgets('loading indicator on send', (tester) async {
      when(() => mockGeminiChatRepo.sendMessage(any())).thenAnswer((_) async {
        return Future.delayed(
          const Duration(seconds: 1),
          () => ChatMessageModel(
            parts: [Part(text: '')],
            role: 'model',
          ),
        );
      });
      // run
      await tester.pumpWidget(MaterialApp(home: Scaffold(body: ChatScreen())));
      await tester.pumpAndSettle();
      var textfield = find.byKey(const Key('chat_input_bar_text_field'));
      await tester.enterText(textfield, 'Hello ');
      await tester.pumpAndSettle(); // to generate frames and input appear
      var iconbutton = find.byIcon(Icons.send_rounded);
      await tester.tap(iconbutton);
      await tester.pumpAndSettle();
      expect(find.byType(BotMessage), findsOneWidget);
    });
    testWidgets('shows failure bubble when sending fails', (tester) async {
      when(() => mockGeminiChatRepo.sendMessage(any())).thenAnswer((_) async {
        return Future.delayed(
          const Duration(seconds: 1),
          () => throw Exception('Failed to send message'),
        );
      });
      // run
      await tester.pumpWidget(MaterialApp(home: Scaffold(body: ChatScreen())));
      await tester.pumpAndSettle();
      var textfield = find.byKey(const Key('chat_input_bar_text_field'));
      await tester.enterText(textfield, 'Hello');
      await tester.pumpAndSettle(); // to generate frames and input appear
      var iconbutton = find.byIcon(Icons.send_rounded);
      await tester.tap(iconbutton);
      await tester.pumpAndSettle();
      expect(
          find.descendant(
              of: find.byType(FailureBubble),
              matching: find.text('Something went wrong')),
          findsOneWidget);
    });
    testWidgets('retry resends failed message without duplicating it',
        (tester) async {
      int count = 0;
      when(() => mockGeminiChatRepo.sendMessage(any())).thenAnswer((_) async {
        count++;
        if (count == 1) {
          throw Exception('Failed to send message');
        }
        return ChatMessageModel(
          parts: [Part(text: 'Hello')],
          role: 'model',
        );
      });

      await tester.pumpWidget(MaterialApp(home: Scaffold(body: ChatScreen())));
      await tester.pumpAndSettle();
      final textfield = find.byKey(const Key('chat_input_bar_text_field'));
      await tester.enterText(textfield, 'Hello');
      await tester.tap(find.byIcon(Icons.send_rounded));
      await tester.pumpAndSettle();
      final retrybutton = find.descendant(
          of: find.byType(FailureBubble), matching: find.byType(TextButton));
      await tester.tap(retrybutton);
      await tester.pumpAndSettle();
      expect(find.byType(BotMessage), findsOneWidget);
      expect(find.byType(MessageBubble), findsOneWidget);
      expect(find.byType(FailureBubble), findsNothing);
    });
    //fail +retry+ fails again and shows failure bubble
    testWidgets('repeat retry fails again and shows failure bubble',
        (tester) async {
      when(() => mockGeminiChatRepo.sendMessage(any())).thenAnswer((_) async {
        return Future.delayed(
          const Duration(seconds: 1),
          () => throw Exception('Failed to send message'),
        );
      });

      await tester.pumpWidget(MaterialApp(home: Scaffold(body: ChatScreen())));
      await tester.pumpAndSettle();
      final textfield = find.byKey(const Key('chat_input_bar_text_field'));
      await tester.enterText(textfield, 'Hello');
      await tester.tap(find.byIcon(Icons.send_rounded));
      await tester.pumpAndSettle();
      final retrybutton = find.descendant(
          of: find.byType(FailureBubble), matching: find.byType(TextButton));
      await tester.tap(retrybutton);
      await tester.pumpAndSettle();

      expect(find.byType(MessageBubble), findsOneWidget);
      expect(find.byType(FailureBubble), findsOneWidget);
    });
  });
}
