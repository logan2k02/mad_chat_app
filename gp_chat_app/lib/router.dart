import 'package:go_router/go_router.dart';
import 'package:gp_chat_app/screens/about/screen.dart';
import 'package:gp_chat_app/screens/chat/screen.dart';
import 'package:gp_chat_app/screens/home/screen.dart';
import 'package:gp_chat_app/screens/join_chat/screen.dart';
import 'package:gp_chat_app/screens/new_chat/screen.dart';

final router = GoRouter(
  routes: [
    GoRoute(path: '/', builder: (context, state) => HomeScreen()),
    GoRoute(
      path: '/new-chat',
      builder: (context, state) => const NewChatScreen(),
    ),
    GoRoute(
      path: '/join-chat',
      builder: (context, state) => const JoinChatScreen(),
    ),
    GoRoute(
      path: '/chat/:chatId',
      builder: (context, state) {
        final chatId = state.pathParameters['chatId'];
        if (chatId == null) {
          throw Exception('Chat ID is required');
        }
        final int? id = int.tryParse(chatId);
        if (id == null) {
          throw Exception('Invalid Chat ID: $chatId');
        }
        return ChatScreen(chatId: id);
      },
    ),
    GoRoute(path: '/about', builder: (context, state) => const AboutScreen()),
  ],
);
