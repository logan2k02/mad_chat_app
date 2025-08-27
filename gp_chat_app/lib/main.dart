import 'package:flutter/material.dart';
import 'package:gp_chat_app/chat_store.dart';
import 'package:gp_chat_app/router.dart';
import 'package:gp_chat_app/socket.dart';
import 'package:gp_chat_app/theme.dart';
import 'package:provider/provider.dart';

void main() {
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider<SocketService>(
          create: (_) {
            final socketService = SocketService();
            socketService.initSocket();
            return socketService;
          },
        ),
        ChangeNotifierProvider<ChatStore>(create: (_) => ChatStore()),
      ],
      child: MainApp(),
    ),
  );
}

class MainApp extends StatelessWidget {
  const MainApp({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<SocketService>(
      builder: (context, socketService, child) {
        if (socketService.lastError != null) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(socketService.lastError!),
                backgroundColor: Colors.red,
              ),
            );
          });
        }
        return child ?? const SizedBox.shrink();
      },
      child: MaterialApp.router(routerConfig: router, theme: appTheme),
    );
  }
}
