import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:gp_chat_app/common/screen.dart';
import 'package:gp_chat_app/entities/chat.dart';
import 'package:gp_chat_app/socket.dart';
import 'package:provider/provider.dart';
import 'package:qr_flutter/qr_flutter.dart';

class NewChatScreen extends StatefulWidget {
  const NewChatScreen({super.key});

  @override
  State<NewChatScreen> createState() => _NewChatScreenState();
}

class _NewChatScreenState extends State<NewChatScreen> {
  final _formKey = GlobalKey<FormState>();
  final _chatTitleController = TextEditingController();
  late SocketService socketService;

  bool isLoading = false;

  @override
  void initState() {
    super.initState();
    socketService = Provider.of<SocketService>(context, listen: false);

    WidgetsBinding.instance.addPostFrameCallback((_) {
      socketService.on("newChatSessionResult", (chat) {
        if (!mounted) return;

        final session = Chat.fromJson(chat);
        showDialog(
          context: context,
          builder: (context) {
            return AlertDialog(
              title: Text(
                'Chat Created Successfully!',
                style: TextStyle(color: Colors.green),
                textAlign: TextAlign.center,
              ),
              content: SizedBox(
                width: 300,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      padding: EdgeInsets.all(10),
                      child: QrImageView(
                        data: 'gp_chat_app://join/${session.id}',
                        size: 200,
                        version: QrVersions.auto,
                      ),
                    ),
                    SizedBox(height: 10),
                    Text(
                      'Share this QR code with others to join the chat.',
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () {
                    Navigator.of(context).pop();
                    context.pop();
                  },
                  child: Text('OK'),
                ),
              ],
            );
          },
        );

        setState(() {
          isLoading = false;
        });

        socketService.emit("getChatSessions", {});
      });
      socketService.on("newChatSessionError", (err) {
        if (!mounted) return;

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error creating chat: $err'),
            backgroundColor: Colors.red,
          ),
        );
        setState(() {
          isLoading = false;
        });
      });
    });
  }

  @override
  void dispose() {
    socketService.off("newChatSessionResult");
    socketService.off("newChatSessionError");
    _chatTitleController.dispose();

    super.dispose();
  }

  void _createChat() {
    if (isLoading) return;
    debugPrint("Creating chat with title: ${_chatTitleController.text.trim()}");

    setState(() {
      isLoading = true;
    });

    socketService.emit("newChatSession", _chatTitleController.text.trim());
  }

  @override
  Widget build(BuildContext context) {
    return AppScreen(
      title: "New Chat",
      child: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Form(
          key: _formKey,
          autovalidateMode: AutovalidateMode.onUserInteraction,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'Create a New Chat',
                style: Theme.of(context).textTheme.titleLarge,
              ),
              SizedBox(height: 30),
              TextFormField(
                controller: _chatTitleController,
                decoration: InputDecoration(
                  labelText: 'Chat Title',
                  border: OutlineInputBorder(),
                ),
                autofocus: true,
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Please enter a chat title';
                  }
                  return null;
                },
              ),
              SizedBox(height: 10),
              TextButton(
                style: TextButton.styleFrom(
                  backgroundColor: Theme.of(context).colorScheme.primary,
                  foregroundColor: Theme.of(context).colorScheme.onPrimary,
                  textStyle: TextStyle(fontSize: 16),
                ),
                onPressed:
                    isLoading
                        ? null
                        : () {
                          if (_formKey.currentState?.validate() ?? false) {
                            _createChat();
                          }
                        },
                child: Text(isLoading ? "Creating Chat..." : "Create Chat"),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
