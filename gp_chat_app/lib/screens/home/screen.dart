import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:gp_chat_app/common/screen.dart';
import 'package:gp_chat_app/screens/home/large_button.dart';
import 'package:gp_chat_app/screens/home/recent_chat_list.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return AppScreen(
      title: 'GP Chat',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: EdgeInsets.all(10),
            child: Row(
              children: [
                buildLargeButton(
                  context: context,
                  text: "New Chat",
                  icon: Icons.chat_outlined,
                  onPressed: () {
                    context.push('/new-chat');
                  },
                ),
                SizedBox(width: 10),
                buildLargeButton(
                  context: context,
                  text: "Join Chat",
                  icon: Icons.qr_code_scanner,
                  onPressed: () {
                    context.push('/join-chat');
                  },
                ),
              ],
            ),
          ),
          SizedBox(height: 10),
          RecentChatList(),
        ],
      ),
    );
  }
}
