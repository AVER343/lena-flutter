import 'package:freezed_annotation/freezed_annotation.dart';

part 'message.freezed.dart';
part 'message.g.dart';

enum MessageRole { user, assistant, system }

@freezed
class Message with _$Message {
  const factory Message({
    required String id, // Changed from int to String (UUID)
    required String threadId, // Changed from int to String (UUID)
    required MessageRole role,
    required String content,
    required DateTime createdAt,
    Map<String, dynamic>? metadata,
  }) = _Message;

  factory Message.fromJson(Map<String, dynamic> json) =>
      _$MessageFromJson(json);
}
