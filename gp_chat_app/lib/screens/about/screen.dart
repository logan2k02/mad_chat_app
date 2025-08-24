import 'package:flutter/material.dart';

class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('About This App')),
      body: const Center(
        child: Text('This is a chat application built with Flutter.'),
      ),
    );
  }
}
