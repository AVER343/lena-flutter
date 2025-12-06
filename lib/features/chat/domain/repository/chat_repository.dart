import 'package:flutter_lena/core/errors/failures.dart';
import 'package:fpdart/fpdart.dart';
import '../entities/conversation.dart';
import '../entities/message.dart';

abstract interface class ChatRepository {
  Future<Either<Failure, List<Conversation>>> getConversations();
  Future<Either<Failure, Conversation>> createConversation({String? title});
  Future<Either<Failure, List<Message>>> getMessages(String conversationId);
  Future<Either<Failure, Message>> sendMessage({
    required String conversationId,
    required String content,
    required MessageRole role,
  });
  Future<Either<Failure, String>> generateResponse(String prompt);
  Future<Either<Failure, Unit>> deleteConversation(String conversationId);
}
