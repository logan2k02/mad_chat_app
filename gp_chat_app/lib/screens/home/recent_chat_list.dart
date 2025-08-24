import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:gp_chat_app/entities/chat.dart';
import 'package:gp_chat_app/socket.dart';
import 'package:provider/provider.dart';

String getTime(DateTime dateTime) {
  return "${dateTime.hour > 12
      ? dateTime.hour - 12
      : dateTime.hour == 0
      ? 12
      : dateTime.hour}:${dateTime.minute.toString().padLeft(2, '0')} ${dateTime.hour >= 12 ? 'PM' : 'AM'}";
}

buildChatListItem(BuildContext context, Chat chat) {
  return ListTile(
    title: Text(chat.title),
    subtitle: Text(
      "${chat.membersCount > 0 ? chat.membersCount : "No"} member${chat.membersCount != 1 ? 's' : ''}",
    ),
    trailing: Text(getTime(chat.updatedAt.toLocal())), // Display date only
    leading: CircleAvatar(
      child: Text(chat.title[0].toUpperCase()), // Display first letter
    ),
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),

    contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
    onTap: () {
      context.push('/chat/${chat.id}');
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

  void _fetchRecentChats() {
    socketService.emit("getChatSessions", {});
  }

  @override
  void initState() {
    super.initState();
    socketService = Provider.of<SocketService>(context, listen: false);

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
      });

      socketService.on("userJoined", (chatId) {
        if (!mounted) return;

        setState(() {
          chatList =
              chatList.map((c) {
                if (c.id == chatId) {
                  return Chat(
                    id: c.id,
                    title: c.title,
                    membersCount: c.membersCount + 1,
                    createdAt: c.createdAt,
                    updatedAt: c.updatedAt,
                    createdBy: c.createdBy,
                  );
                }
                return c;
              }).toList();
        });
      });

      socketService.on("userLeft", (chatId) {
        if (!mounted) return;
        setState(() {
          chatList =
              chatList.map((c) {
                if (c.id == chatId) {
                  return Chat(
                    id: c.id,
                    title: c.title,
                    membersCount: c.membersCount > 0 ? c.membersCount - 1 : 0,
                    createdAt: c.createdAt,
                    updatedAt: c.updatedAt,
                    createdBy: c.createdBy,
                  );
                }
                return c;
              }).toList();
        });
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
