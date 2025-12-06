import '../../domain/entities/conversation.dart';

class ConversationModel {
  final String id;
  final String title;
  final DateTime createdAt;
  final DateTime lastActiveAt;
  final bool isArchived;

  ConversationModel({
    required this.id,
    required this.title,
    required this.createdAt,
    required this.lastActiveAt,
    this.isArchived = false,
  });

  Conversation toEntity() {
    return Conversation(
      id: id,
      title: title,
      createdAt: createdAt,
      updatedAt: lastActiveAt,
      isArchived: isArchived,
    );
  }

  factory ConversationModel.fromEntity(Conversation conversation) {
    return ConversationModel(
      id: conversation.id,
      title: conversation.title,
      createdAt: conversation.createdAt,
      lastActiveAt: conversation.updatedAt,
      isArchived: conversation.isArchived,
    );
  }
}
