import '../../domain/entities/message.dart';

class MessageModel {
  final String id;
  final String threadId;
  final String role;
  final String content;
  final DateTime createdAt;
  final Map<String, dynamic>? metadata;

  MessageModel({
    required this.id,
    required this.threadId,
    required this.role,
    required this.content,
    required this.createdAt,
    this.metadata,
  });

  Message toEntity() {
    return Message(
      id: id,
      threadId: threadId,
      role: MessageRole.values.firstWhere(
        (e) => e.name == role,
        orElse: () => MessageRole.user,
      ),
      content: content,
      createdAt: createdAt,
      metadata: metadata,
    );
  }

  factory MessageModel.fromEntity(Message message) {
    return MessageModel(
      id: message.id,
      threadId: message.threadId,
      role: message.role.name,
      content: message.content,
      createdAt: message.createdAt,
      metadata: message.metadata,
    );
  }
}
