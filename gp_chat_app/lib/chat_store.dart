import 'package:flutter/foundation.dart';
import 'package:gp_chat_app/entities/chat_message.dart';

class ChatStore extends ChangeNotifier {
  // Map<chatId, List<Message>>
  final Map<int, List<Message>> _chats = {};

  // Get all messages for a chat
  List<Message> getMessages(int chatId) {
    return _chats[chatId] ?? [];
  }

  // Add message to a chat
  void addMessage(int chatId, Message message) {
    print("ADDING MESSAGE");
    if (!_chats.containsKey(chatId)) {
      _chats[chatId] = [];
    }
    _chats[chatId]!.add(message);
    notifyListeners();
  }

  // Optional: remove or clear messages
  void clearChat(int chatId) {
    _chats.remove(chatId);
    notifyListeners();
  }
}
