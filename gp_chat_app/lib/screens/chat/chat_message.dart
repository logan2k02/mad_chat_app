import 'package:flutter/material.dart';
import 'package:gp_chat_app/entities/chat_message.dart';
import 'package:gp_chat_app/utils.dart';

class ChatMessage extends StatelessWidget {
  final Message msg;

  const ChatMessage({super.key, required this.msg});

  @override
  Widget build(BuildContext context) {
    final Color bgColor =
        msg.isMe
            ? Theme.of(context).colorScheme.primaryContainer
            : Theme.of(context).colorScheme.secondaryContainer;

    final Color textColor =
        msg.isMe
            ? Theme.of(context).colorScheme.onPrimaryContainer
            : Theme.of(context).colorScheme.onSecondaryContainer;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0, horizontal: 16.0),
      child: Row(
        mainAxisAlignment:
            msg.isMe ? MainAxisAlignment.end : MainAxisAlignment.start,
        children: [
          Flexible(
            child: Container(
              padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 14),
              decoration: BoxDecoration(
                color: bgColor,
                borderRadius: BorderRadius.circular(18),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    msg.message,
                    style: TextStyle(color: textColor, fontSize: 16),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    Utils.getTime(msg.createdAt.toLocal()),
                    style: TextStyle(fontSize: 11, color: textColor),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
