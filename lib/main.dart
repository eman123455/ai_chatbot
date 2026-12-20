import 'package:ai_chatbot/core/utils/service_locator.dart';
import 'package:ai_chatbot/features/chatbot/presentation/views/chat_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';

void main() async{
 await dotenv.load(fileName: ".env");
  serviceLocator();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
       home: const ChatScreen(),
    );
  }
}
