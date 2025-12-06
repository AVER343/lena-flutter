import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:flutter_lena/features/chat/domain/repository/chat_repository.dart';
import 'package:flutter_lena/features/memory/domain/repository/memory_repository.dart';
import 'package:flutter_lena/core/storage/app_database.dart';
import 'package:flutter_lena/core/services/ollama_service.dart';
import 'package:flutter_lena/features/chat/data/repositories/chat_repository_impl.dart';
import 'package:flutter_lena/features/memory/data/repositories/memory_repository_impl.dart';

part 'core_providers.g.dart';

@Riverpod(keepAlive: true)
AppDatabase appDatabase(Ref ref) {
  return AppDatabase();
}

@Riverpod(keepAlive: true)
OllamaService ollamaService(Ref ref) {
  return OllamaService();
}

@Riverpod(keepAlive: true)
ChatRepository chatRepository(Ref ref) {
  final db = ref.watch(appDatabaseProvider);
  final ollama = ref.watch(ollamaServiceProvider);
  return ChatRepositoryImpl(db, ollama);
}

@Riverpod(keepAlive: true)
MemoryRepository memoryRepository(Ref ref) {
  final db = ref.watch(appDatabaseProvider);
  return MemoryRepositoryImpl(db);
}
