import 'package:flutter/material.dart';
import 'package:gp_chat_app/chat_store.dart';
import 'package:gp_chat_app/common/screen.dart';
import 'package:gp_chat_app/entities/chat_message.dart';
import 'package:gp_chat_app/screens/chat/chat_message.dart';
import 'package:gp_chat_app/socket.dart';
import 'package:provider/provider.dart';

class ChatScreen extends StatefulWidget {
  final int chatId;
  final String title;
  const ChatScreen({super.key, required this.chatId, required this.title});

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final msgFieldController = TextEditingController();
  final scrollController = ScrollController();
  late SocketService socketService;
  late ChatStore chatStore;

  List<Message> messages = [];

  void scrollToBottom() {
    scrollController.animateTo(
      scrollController.position.maxScrollExtent + 100,
      duration: const Duration(milliseconds: 500),
      curve: Curves.easeOut,
    );
  }

  @override
  void initState() {
    super.initState();
    socketService = Provider.of<SocketService>(context, listen: false);
    chatStore = Provider.of<ChatStore>(context, listen: false);

    var currentMessages = chatStore.getMessages(widget.chatId);
    messages = currentMessages;

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) scrollToBottom();

      socketService.on("chatMessage", (data) {
        if (!mounted) return;

        var msg = Message.fromJson(data);
        setState(() {
          messages.add(msg);
        });

        scrollToBottom();
      });

      socketService.on("chatDeleted", (chatId) {
        if (!mounted) return;
        chatStore.clearChat(chatId);
        Navigator.of(context).pop();
      });
    });
  }

  @override
  void dispose() {
    msgFieldController.dispose();
    socketService.off("chatMessage");
    socketService.off("chatDeleted");
    super.dispose();
  }

  void _sendMessage() {
    var msgText = msgFieldController.text.trim();
    if (msgText.isEmpty) return;

    socketService.emit('chatMessage', {
      'chatSessionId': widget.chatId,
      'message': msgText,
    });

    var msg = Message(message: msgText, createdAt: DateTime.now(), isMe: true);

    setState(() {
      messages.add(msg);
    });
    msgFieldController.clear();
    scrollToBottom();
  }

  @override
  Widget build(BuildContext context) {
    return AppScreen(
      title: widget.title,
      child: Column(
        children: [
          Expanded(
            child: ListView.builder(
              controller: scrollController,
              padding: const EdgeInsets.all(8.0),
              itemCount: messages.length,
              itemBuilder: (context, index) {
                return ChatMessage(msg: messages[index]);
              },
            ),
          ),
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: msgFieldController,
                  decoration: InputDecoration(
                    hintText: 'Type a message...',
                    border: InputBorder.none,
                    filled: true,
                    fillColor: Theme.of(context).colorScheme.tertiaryContainer,
                    contentPadding: EdgeInsets.symmetric(
                      horizontal: 20.0,
                      vertical: 15.0,
                    ),
                  ),
                ),
              ),
              IconButton(
                icon: const Icon(Icons.send),
                color: Theme.of(context).colorScheme.primary,
                style: IconButton.styleFrom(
                  backgroundColor: Theme.of(context).colorScheme.tertiary,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(
                      0,
                    ), // square-ish with slight round
                  ),
                  fixedSize: const Size(54, 54),
                ),
                onPressed: _sendMessage,
              ),
            ],
          ),
        ],
      ),
    );
  }
}
