import 'supabase_service.dart';

class MessageModel {
  final String id;
  final String senderId;
  final String receiverId;
  final String content;
  final bool isRead;
  final DateTime createdAt;

  MessageModel({
    required this.id,
    required this.senderId,
    required this.receiverId,
    required this.content,
    this.isRead = false,
    required this.createdAt,
  });

  factory MessageModel.fromJson(Map<String, dynamic> json) {
    return MessageModel(
      id: json['id'] as String,
      senderId: json['sender_id'] as String,
      receiverId: json['receiver_id'] as String,
      content: json['content'] as String,
      isRead: json['is_read'] as bool? ?? false,
      createdAt: DateTime.parse(json['created_at'] as String),
    );
  }

  Map<String, dynamic> toJson() => {
        'sender_id': senderId,
        'receiver_id': receiverId,
        'content': content,
        'is_read': isRead,
        'created_at': createdAt.toIso8601String(),
      };
}

class ChatThread {
  final String odierUserId;
  final String otherUserName;
  final String? otherUserAvatar;
  final String lastMessage;
  final DateTime lastMessageTime;
  final int unreadCount;

  ChatThread({
    required this.odierUserId,
    required this.otherUserName,
    this.otherUserAvatar,
    required this.lastMessage,
    required this.lastMessageTime,
    this.unreadCount = 0,
  });
}

class MessageService {
  final _client = SupabaseService.client;

  Future<void> sendMessage({
    required String senderId,
    required String receiverId,
    required String content,
  }) async {
    await _client.from('messages').insert({
      'sender_id': senderId,
      'receiver_id': receiverId,
      'content': content,
      'is_read': false,
      'created_at': DateTime.now().toIso8601String(),
    });
  }

  Future<List<MessageModel>> getMessages(String userId1, String userId2) async {
    try {
      final response = await _client
          .from('messages')
          .select()
          .or('and(sender_id.eq.$userId1,receiver_id.eq.$userId2),and(sender_id.eq.$userId2,receiver_id.eq.$userId1)')
          .order('created_at', ascending: true);
      return (response as List).map((e) => MessageModel.fromJson(e)).toList();
    } catch (e) {
      return [];
    }
  }

  Stream<List<Map<String, dynamic>>> subscribeToMessages(String userId1, String userId2) {
    return _client
        .from('messages')
        .stream(primaryKey: ['id'])
        .order('created_at', ascending: true);
  }

  Future<void> markAsRead(String messageId) async {
    await _client.from('messages').update({'is_read': true}).eq('id', messageId);
  }

  Future<void> markAllAsRead(String senderId, String receiverId) async {
    await _client
        .from('messages')
        .update({'is_read': true})
        .eq('sender_id', senderId)
        .eq('receiver_id', receiverId);
  }
}
