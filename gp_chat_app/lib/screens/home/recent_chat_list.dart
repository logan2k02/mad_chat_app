import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:gp_chat_app/chat_store.dart';
import 'package:gp_chat_app/entities/chat.dart';
import 'package:gp_chat_app/socket.dart';
import 'package:gp_chat_app/utils.dart';
import 'package:provider/provider.dart';

buildChatListItem(BuildContext context, Chat chat) {
  return ListTile(
    title: Text(chat.title),
    trailing: Text(
      Utils.getTime(chat.updatedAt.toLocal()),
    ), // Display date only
    leading: CircleAvatar(
      child: Text(chat.title[0].toUpperCase()), // Display first letter
    ),
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),

    contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
    onTap: () {
      context.push('/chat/${chat.id}', extra: chat.title);
    },
  );
}

class RecentChatList extends StatefulWidget {
  const RecentChatList({super.key});

  @override
  State<RecentChatList> createState() => _RecentChatListState();
}

class _RecentChatListState extends State<RecentChatList> {
  List<Chat> chatList = [];
  bool isLoading = true;
  late SocketService socketService;
  late ChatStore chatStore;

  void _fetchRecentChats() {
    socketService.emit("getChatSessions", {});
  }

  @override
  void initState() {
    super.initState();
    socketService = Provider.of<SocketService>(context, listen: false);
    chatStore = Provider.of<ChatStore>(context, listen: false);

    WidgetsBinding.instance.addPostFrameCallback((_) {
      socketService.on("getChatSessionsResult", (chats) {
        if (!mounted) return;

        setState(() {
          chatList =
              (chats as List).map((chat) => Chat.fromJson(chat)).toList();
          isLoading = false;
        });
      });

      socketService.on("getChatSessionsError", (err) {
        if (!mounted) return;

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error fetching recent chats: $err')),
        );
        setState(() {
          isLoading = false;
        });
      });

      socketService.on("chatSessionDeleted", (chatId) {
        if (!mounted) return;

        setState(() {
          chatList.removeWhere((chat) => chat.id == chatId);
        });

        chatStore.clearChat(chatId);
      });

      _fetchRecentChats();
    });
  }

  @override
  void dispose() {
    socketService.off("getChatSessionsResult");
    socketService.off("getChatSessionsError");
    socketService.off("chatSessionDeleted");
    socketService.off("userJoined");
    socketService.off("userLeft");

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: EdgeInsets.all(10),
            child: Text(
              "Recent Chats".toUpperCase(),
              style: TextStyle(
                color: Theme.of(context).colorScheme.primary,
                letterSpacing: 0.5,
              ),
            ),
          ),
          isLoading
              ? SizedBox(
                height: 100,
                child: Center(child: CircularProgressIndicator()),
              )
              : chatList.isEmpty
              ? SizedBox(
                height: 100,
                child: Padding(
                  padding: EdgeInsets.all(10),
                  child: Text(
                    "No recent chats found",
                    style: TextStyle(color: Colors.grey),
                  ),
                ),
              )
              : Expanded(
                child: ListView.builder(
                  padding: const EdgeInsets.all(8.0),
                  itemCount: chatList.length,
                  itemBuilder: (context, index) {
                    return buildChatListItem(context, chatList[index]);
                  },
                ),
              ),
        ],
      ),
    );
  }
}
