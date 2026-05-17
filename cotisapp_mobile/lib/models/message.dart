import 'user.dart';

class Message {
  final int id;
  final int groupId;
  final int userId;
  final String content;
  final String type;
  final int? parentId;
  final bool isPinned;
  final DateTime createdAt;
  final User? user;
  
  Message({
    required this.id,
    required this.groupId,
    required this.userId,
    required this.content,
    required this.type,
    this.parentId,
    required this.isPinned,
    required this.createdAt,
    this.user,
  });
  
  factory Message.fromJson(Map<String, dynamic> json) {
    return Message(
      id: json['id'] is int ? json['id'] : int.parse(json['id'].toString()),
      groupId: json['group_id'] is int 
          ? json['group_id'] 
          : int.parse(json['group_id'].toString()),
      userId: json['user_id'] is int 
          ? json['user_id'] 
          : int.parse(json['user_id'].toString()),
      content: json['content'],
      type: json['type'],
      parentId: json['parent_id'] != null 
          ? (json['parent_id'] is int 
              ? json['parent_id'] 
              : int.parse(json['parent_id'].toString()))
          : null,
      isPinned: json['is_pinned'] is bool 
          ? json['is_pinned'] 
          : json['is_pinned'] == '1' || json['is_pinned'] == 1 || json['is_pinned'] == true,
      createdAt: DateTime.parse(json['created_at']),
      user: json['user'] != null ? User.fromJson(json['user']) : null,
    );
  }
  
  bool get isMine => userId == currentUserId;
  bool get isSystem => type == 'system';
  bool get isPaymentReminder => type == 'payment_reminder';
}

// Variable globale temporaire (à remplacer par un vrai state management)
int currentUserId = 1;