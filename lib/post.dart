// models/post.dart
class Post {
  final int id;
  final int userId;
  final String title;
  final String body;
  bool isRead; // Add for the 'mark as read' feature

  Post({
    required this.id,
    required this.userId,
    required this.title,
    required this.body,
    this.isRead = false,
  });

  factory Post.fromJson(Map<String, dynamic> json) {
    return Post(
      id: json['id'],
      userId: json['userId'],
      title: json['title'],
      body: json['body'],
      isRead: json['isRead'] ?? false, // Handle local storage retrieval
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'userId': userId,
      'title': title,
      'body': body,
      'isRead': isRead,
    };
  }
  // models/post.dart
// ... inside Post class
  Post copyWith({
    int? id,
    int? userId,
    String? title,
    String? body,
    bool? isRead,
  }) {
    return Post(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      title: title ?? this.title,
      body: body ?? this.body,
      isRead: isRead ?? this.isRead,
    );
  }
}