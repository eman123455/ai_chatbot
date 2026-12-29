import 'package:ai_chatbot/core/services/api_service.dart';
import 'package:ai_chatbot/core/utils/service_locator.dart';
import 'package:ai_chatbot/features/chatbot/presentation/views/chat_screen.dart';
import 'package:ai_chatbot/features/chatbot/presentation/widgets/bot_message.dart';
import 'package:ai_chatbot/features/chatbot/presentation/widgets/failure_bubble.dart';
import 'package:ai_chatbot/features/chatbot/presentation/widgets/loading_bubble.dart';
import 'package:ai_chatbot/features/chatbot/presentation/widgets/message_bubble.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:mocktail/mocktail.dart';

// send message and expect sucess
// send message and expect failure then retry and expect success
// send message and expect failure then retry and expect failure
// send message and expect failure then send message  and expect failure removed
// expect loading indicator when sending message
// send message and expect loading
class MockApiService extends Mock implements ApiService {}

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  late MockApiService mockApiService;
  setUpAll(() async {
    await dotenv.load(fileName: '.env');
  });
  setUp(() async {
    mockApiService = MockApiService();
    await getIt.reset();
    serviceLocator();
    getIt.unregister<ApiService>();
    getIt.registerSingleton<ApiService>(mockApiService);
  });
  group('send message flow', () {
    testWidgets('shows loading indicator while sending', (tester) async {
      when(
        () => mockApiService.post(
          endpoint: any(named: 'endpoint'),
          data: any(named: 'data'),
          headers: any(named: 'headers'),
        ),
      ).thenAnswer((_) async {
        await Future<void>.delayed(const Duration(seconds: 1));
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
    testWidgets('shows bot response after sending', (tester) async {
      when(
        () => mockApiService.post(
          endpoint: any(named: 'endpoint'),
          data: any(named: 'data'),
          headers: any(named: 'headers'),
        ),
      ).thenAnswer((_) async {
        await Future<void>.delayed(const Duration(seconds: 1));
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
      when(
        () => mockApiService.post(
          endpoint: any(named: 'endpoint'),
          data: any(named: 'data'),
          headers: any(named: 'headers'),
        ),
      ).thenAnswer((_) async {
        return throw Exception('Failed to send message');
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
      when(
        () => mockApiService.post(
          endpoint: any(named: 'endpoint'),
          data: any(named: 'data'),
          headers: any(named: 'headers'),
        ),
      ).thenAnswer((_) async {
        await Future<void>.delayed(const Duration(seconds: 1));
        count++;
        if (count == 1) {
          throw Exception('Failed to send message');
        }
        return Response(
          requestOptions: RequestOptions(path: ''),
          data: {
            'candidates': [
              {
                'content': {
                  'role': 'model',
                  'parts': [
                    {'text': 'Hello'},
                  ],
                },
              },
            ],
          },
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
      when(
        () => mockApiService.post(
          endpoint: any(named: 'endpoint'),
          data: any(named: 'data'),
          headers: any(named: 'headers'),
        ),
      ).thenAnswer((_) async {
        return throw Exception('Failed to send message');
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
