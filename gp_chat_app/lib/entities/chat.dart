class Chat {
  int id;
  String title;
  int membersCount;
  DateTime createdAt;
  DateTime updatedAt;
  String createdBy;

  Chat({
    required this.id,
    required this.title,
    required this.membersCount,
    required this.createdAt,
    required this.updatedAt,
    required this.createdBy,
  });

  factory Chat.fromJson(Map<String, dynamic> json) {
    return Chat(
      id: json['id'] ?? 0,
      title: json['title'] ?? '',
      membersCount: json['membersCount'] ?? 0,
      createdAt: DateTime.parse(json['createdAt'] ?? DateTime.now().toString()),
      updatedAt: DateTime.parse(json['updatedAt'] ?? DateTime.now().toString()),
      createdBy: json['createdBy'] ?? '',
    );
  }
}

// export interface ChatSession {
//   id: number;
//   createdBy: string;
//   createdAt: string;
//   updatedAt: string;
//   membersCount: number;
//   title: string;
// }

// export interface ChatMessage {
//   id: number;
//   chatSessionId: number;
//   sender: string;
//   message: string;
//   timestamp: string;
// }
