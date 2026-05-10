// lib/models/note.dart
class Note {
  int? id;
  String title;
  String content;
  String createdAt;
  int color; // MÀU SẮC GHI CHÚ

  // Đặt màu mặc định là trắng (0xFFFFFFFF) nếu không truyền vào
  Note({this.id, required this.title, required this.content, required this.createdAt, this.color = 0xFFFFFFFF});

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'content': content,
      'createdAt': createdAt,
      'color': color, // Lưu màu vào database
    };
  }

  factory Note.fromMap(Map<String, dynamic> map) {
    return Note(
      id: map['id'],
      title: map['title'],
      content: map['content'],
      createdAt: map['createdAt'],
      color: map['color'] ?? 0xFFFFFFFF, // Lấy màu từ database
    );
  }
}