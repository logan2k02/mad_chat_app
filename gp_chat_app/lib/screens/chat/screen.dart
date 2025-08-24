import 'package:flutter/material.dart';
import 'package:gp_chat_app/common/screen.dart';
import 'package:gp_chat_app/screens/chat/chat_message.dart';

class ChatScreen extends StatefulWidget {
  final int chatId;
  const ChatScreen({super.key, required this.chatId});

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  @override
  Widget build(BuildContext context) {
    return AppScreen(
      title: 'Chat ${widget.chatId}',
      child: Column(
        children: [
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.all(8.0),
              itemCount: 40, // Replace with actual message count
              itemBuilder: (context, index) {
                // Replace with actual message widget
                return ChatMessage(
                  message: 'Hello!' * (index + 1),
                  isMe: index % 2 == 0,
                  timestamp: '10:00 AM',
                );
              },
            ),
          ),
          Row(
            children: [
              Expanded(
                child: TextField(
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
                onPressed: () {
                  // Add send message logic here
                },
              ),
            ],
          ),
        ],
      ),
    );
  }
}
