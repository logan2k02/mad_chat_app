import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:gp_chat_app/common/screen.dart';
import 'package:gp_chat_app/socket.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:provider/provider.dart';

class JoinChatScreen extends StatefulWidget {
  const JoinChatScreen({super.key});

  @override
  State<JoinChatScreen> createState() => _JoinChatScreenState();
}

class _JoinChatScreenState extends State<JoinChatScreen> {
  bool isProcessing = false;
  late SocketService socketService;

  @override
  void initState() {
    super.initState();
    socketService = Provider.of<SocketService>(context, listen: false);

    WidgetsBinding.instance.addPostFrameCallback((_) {
      socketService.on("joinChatSessionResult", (session) {
        if (!mounted) return;

        socketService.emit("getChatSessions", {});
        context.pop(); // Close the scanner screen
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Joined chat session: ${session['title']}'),
            backgroundColor: Colors.green,
          ),
        );
        context.push('/chat/${session['id']}', extra: session['title']);
        setState(() {
          isProcessing = false;
        });
      });

      socketService.on("joinChatSessionError", (error) {
        if (!mounted) return;

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error joining chat: $error'),
            backgroundColor: Colors.red,
          ),
        );
        setState(() {
          isProcessing = false;
        });
      });
    });
  }

  @override
  void dispose() {
    socketService.off("joinChatSessionResult");
    socketService.off("joinChatSessionError");
    super.dispose();
  }

  void _onDetect(BarcodeCapture barcodeCapture) async {
    if (isProcessing) return;
    setState(() {
      isProcessing = true;
    });

    final String? rawValue = barcodeCapture.barcodes.first.rawValue;
    if (rawValue == null) {
      setState(() {
        isProcessing = false;
      });
      return;
    }

    // Example expected format: gp_chat_app://join/<id>
    if (rawValue.startsWith("gp_chat_app://join/")) {
      // Extract the session ID from the QR code
      final sessionId = rawValue.replaceFirst("gp_chat_app://join/", "");
      if (sessionId.isNotEmpty) {
        socketService.emit("joinChatSession", sessionId);
        return;
      }
    }

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Invalid QR code format: $rawValue'),
        backgroundColor: Colors.red,
      ),
    );

    setState(() {
      isProcessing = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return AppScreen(
      title: 'Join Chat',
      child: SingleChildScrollView(
        child: Padding(
          padding: EdgeInsets.symmetric(vertical: 40, horizontal: 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                "Scan a QR code to join a chat session",
                style: Theme.of(context).textTheme.titleLarge,
                textAlign: TextAlign.center,
              ),
              SizedBox(height: 20),
              SizedBox(
                height: 400,
                child:
                    isProcessing
                        ? Center(child: CircularProgressIndicator())
                        : MobileScanner(onDetect: _onDetect),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
