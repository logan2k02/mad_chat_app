class Message {
  String message;
  DateTime createdAt;
  bool isMe;

  Message({required this.message, required this.createdAt, required this.isMe});

  factory Message.fromJson(Map<String, dynamic> json) {
    return Message(
      message: json['message'] ?? '',
      createdAt: DateTime.parse(json['createdAt'] ?? DateTime.now().toString()),
      isMe: json['isMe'] ?? false,
    );
  }
}
