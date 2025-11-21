class Note {
  final int id;
  final String title;
  final String content;
  final String userId;
  final DateTime createdAt;

  Note({
    required this.id,
    required this.title,
    required this.content,
    required this.userId,
    required this.createdAt,
  });

  // Convert from database format to Note object
  factory Note.fromMap(Map<String, dynamic> map) {
    return Note(
      id: map['id'],
      title: map['title'] ?? '',
      content: map['content'] ?? '',
      userId: map['user_id'] ?? '',
      createdAt: DateTime.parse(map['created_at']),
    );
  }

  // Convert Note object to database format
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'content': content,
      'user_id': userId,
      'created_at': createdAt,
    };
  }

  // Add the copyWith method directly to the Note class
  Note copyWith({
    int? id,
    String? title,
    String? content,
    String? userId,
    DateTime? createdAt,
  }) {
    return Note(
      id: id ?? this.id,
      title: title ?? this.title,
      content: content ?? this.content,
      userId: userId ?? this.userId,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
