import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:gp_chat_app/socket.dart';
import 'package:provider/provider.dart';

class AppScreen extends StatelessWidget {
  final String title;
  final Widget? child;
  const AppScreen({super.key, required this.title, this.child});

  @override
  Widget build(BuildContext context) {
    return Consumer<SocketService>(
      builder: (context, socketService, _) {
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
        return Scaffold(
          appBar: AppBar(
            title: Text(title),
            actions: [
              SizedBox(
                width: 40,
                child: Icon(
                  socketService.isConnected
                      ? Icons.network_cell
                      : Icons.network_check,
                  color: socketService.isConnected ? Colors.green : Colors.red,
                ),
              ),
              IconButton(
                icon: const Icon(Icons.info),
                onPressed: () {
                  GoRouter.of(context).push('/about');
                },
              ),
            ],
          ),
          body:
              socketService.isConnected
                  ? child ?? const SizedBox.shrink()
                  : const Center(
                    child: Text(
                      'Failed to connect to the server!',
                      style: TextStyle(color: Colors.red),
                    ),
                  ),
        );
      },
    );
  }
}
