import 'package:flutter_lena/core/errors/failures.dart';
import 'package:fpdart/fpdart.dart';
import '../entities/message.dart';
import '../repository/chat_repository.dart';

class SendMessageUseCase {
  final ChatRepository _repository;

  SendMessageUseCase(this._repository);

  Future<Either<Failure, Message>> call({
    required String conversationId,
    required String content,
  }) async {
    // 1. Save User Message
    final userMessageResult = await _repository.sendMessage(
      conversationId: conversationId,
      content: content,
      role: MessageRole.user,
    );

    return userMessageResult.fold((error) => Left(error), (userMessage) async {
      // 2. Generate AI Response
      final aiResponseResult = await _repository.generateResponse(content);

      return aiResponseResult.fold((error) => Left(error), (aiContent) async {
        // 3. Save AI Message
        await _repository.sendMessage(
          conversationId: conversationId,
          content: aiContent,
          role: MessageRole.assistant,
        );
        return Right(userMessage);
      });
    });
  }
}
