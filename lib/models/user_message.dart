class UserMessage {
  const UserMessage({
    required this.id,
    required this.content,
    required this.createdAt,
  });

  final int id;
  final String content;
  final DateTime? createdAt;

  factory UserMessage.fromJson(Map<String, dynamic> json) {
    return UserMessage(
      id: (json['id'] as num).toInt(),
      content: json['content'] as String? ?? '',
      createdAt: DateTime.tryParse(json['created_at'] as String? ?? ''),
    );
  }
}
