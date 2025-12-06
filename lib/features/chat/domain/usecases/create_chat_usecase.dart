import 'package:flutter_lena/core/errors/failures.dart';
import 'package:fpdart/fpdart.dart';
import '../entities/conversation.dart';
import '../repository/chat_repository.dart';

class CreateChatUseCase {
  final ChatRepository _repository;

  CreateChatUseCase(this._repository);

  Future<Either<Failure, Conversation>> call({String? title}) async {
    return _repository.createConversation(title: title);
  }
}
