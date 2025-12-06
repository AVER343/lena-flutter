import 'package:riverpod_annotation/riverpod_annotation.dart';
import '../../domain/entities/message.dart';
import '../../domain/entities/conversation.dart';
import 'package:flutter_lena/core/providers/core_providers.dart';

import 'package:flutter_lena/core/utils/logger.dart';

part 'chat_providers.g.dart';

@riverpod
class ChatMessages extends _$ChatMessages {
  @override
  Future<List<Message>> build(String conversationId) async {
    final repository = ref.watch(chatRepositoryProvider);
    final result = await repository.getMessages(conversationId);

    return result.fold((failure) => throw failure, (messages) => messages);
  }

  Future<void> sendMessage(String content) async {
    final repository = ref.read(chatRepositoryProvider);

    // 1. Save User Message
    final result = await repository.sendMessage(
      conversationId: conversationId,
      content: content,
      role: MessageRole.user,
    );

    result.fold(
      (failure) =>
          AppLogger.error('Failed to save user message', failure, null, true),
      (userMessage) {
        state = AsyncData([...state.value ?? [], userMessage]);
        _generateAIResponse(content);
      },
    );
  }

  Future<void> _generateAIResponse(String userMessage) async {
    final repository = ref.read(chatRepositoryProvider);

    // 2. Generate Response
    final result = await repository.generateResponse(userMessage);

    result.fold(
      (failure) {
        AppLogger.error('Failed to generate AI response', failure, null, true);
        // Optionally add a "system message" saying error occurred
      },
      (aiContent) async {
        // 3. Save AI Message
        final saveResult = await repository.sendMessage(
          conversationId: conversationId,
          content: aiContent,
          role: MessageRole.assistant,
        );

        saveResult.fold(
          (failure) => AppLogger.error(
            'Failed to save assistant message',
            failure,
            null,
            true,
          ),
          (aiMessage) {
            state = AsyncData([...state.value ?? [], aiMessage]);
          },
        );
      },
    );
  }
}

@riverpod
class ChatHistory extends _$ChatHistory {
  @override
  Future<List<Conversation>> build() async {
    final repository = ref.watch(chatRepositoryProvider);
    final result = await repository.getConversations();
    return result.fold(
      (failure) => throw failure,
      (conversations) => conversations,
    );
  }

  Future<void> deleteConversation(String conversationId) async {
    final repository = ref.read(chatRepositoryProvider);
    final result = await repository.deleteConversation(conversationId);

    result.fold(
      (error) => null, // Handle error?
      (_) {
        state = AsyncData(
          state.value?.where((c) => c.id != conversationId).toList() ?? [],
        );
      },
    );
  }
}
