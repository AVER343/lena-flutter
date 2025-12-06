import 'package:drift/drift.dart';
import 'package:fpdart/fpdart.dart';
import 'package:uuid/uuid.dart';

import 'package:flutter_lena/core/errors/failures.dart';
import 'package:flutter_lena/core/mixins/repository_mixin.dart';
import '../../domain/entities/conversation.dart';
import '../../domain/entities/message.dart' as domain;
import '../../domain/repository/chat_repository.dart';
import 'package:flutter_lena/core/storage/app_database.dart';
import 'package:flutter_lena/core/services/ollama_service.dart';

const _uuid = Uuid();

class ChatRepositoryImpl with RepositoryMixin implements ChatRepository {
  final AppDatabase _db;
  final OllamaService _ollamaService;

  ChatRepositoryImpl(this._db, this._ollamaService);

  @override
  Future<Either<Failure, List<Conversation>>> getConversations() async {
    return safeCall(() async {
      final query = _db.select(_db.conversationThreads)
        ..orderBy([
          (t) =>
              OrderingTerm(expression: t.lastActiveAt, mode: OrderingMode.desc),
        ]);
      final rows = await query.get();

      return rows
          .map(
            (row) => Conversation(
              id: row.id,
              title: row.title ?? 'New Chat',
              createdAt: row.createdAt,
              updatedAt: row.lastActiveAt,
              isArchived: false,
            ),
          )
          .toList();
    }, context: 'Get Conversations');
  }

  @override
  Future<Either<Failure, Conversation>> createConversation({
    String? title,
  }) async {
    return safeCall(() async {
      final id = _uuid.v4();
      final now = DateTime.now();

      final companion = ConversationThreadsCompanion(
        id: Value(id),
        userId: const Value('default-user'),
        title: Value(title),
        createdAt: Value(now),
        lastActiveAt: Value(now),
      );

      await _db.into(_db.conversationThreads).insert(companion);

      return Conversation(
        id: id,
        title: title ?? 'New Chat',
        createdAt: now,
        updatedAt: now,
        isArchived: false,
      );
    }, context: 'Create Conversation');
  }

  @override
  Future<Either<Failure, List<domain.Message>>> getMessages(
    String conversationId,
  ) async {
    return safeCall(() async {
      final query = _db.select(_db.messages)
        ..where((t) => t.threadId.equals(conversationId))
        ..orderBy([(t) => OrderingTerm(expression: t.createdAt)]);

      final rows = await query.get();

      return rows.map((row) {
        return domain.Message(
          id: row.id,
          threadId: row.threadId,
          role: domain.MessageRole.values.firstWhere(
            (e) => e.name == row.role,
            orElse: () => domain.MessageRole.user,
          ),
          content: row.content,
          createdAt: row.createdAt,
        );
      }).toList();
    }, context: 'Get Messages');
  }

  @override
  Future<Either<Failure, domain.Message>> sendMessage({
    required String conversationId,
    required String content,
    required domain.MessageRole role,
  }) async {
    return safeCall(() async {
      final id = _uuid.v4();
      final now = DateTime.now();

      final companion = MessagesCompanion(
        id: Value(id),
        threadId: Value(conversationId),
        role: Value(role.name),
        content: Value(content),
        createdAt: Value(now),
      );

      await _db.into(_db.messages).insert(companion);

      // Update conversation timestamp
      await (_db.update(_db.conversationThreads)
            ..where((t) => t.id.equals(conversationId)))
          .write(ConversationThreadsCompanion(lastActiveAt: Value(now)));

      return domain.Message(
        id: id,
        threadId: conversationId,
        role: role,
        content: content,
        createdAt: now,
      );
    }, context: 'Send Message');
  }

  @override
  Future<Either<Failure, String>> generateResponse(String prompt) async {
    try {
      final result = await _ollamaService.generateResponse(prompt: prompt);
      return result.fold(
        (exception) => Left(ServerFailure(exception.toString())),
        (data) => Right(data),
      );
    } catch (e, stack) {
      return Left(
        UnknownFailure('Unexpected error in generateResponse', e, stack),
      );
    }
  }

  @override
  Future<Either<Failure, Unit>> deleteConversation(
    String conversationId,
  ) async {
    return safeCall(() async {
      await (_db.delete(
        _db.conversationThreads,
      )..where((t) => t.id.equals(conversationId))).go();

      return unit;
    }, context: 'Delete Conversation');
  }
}
