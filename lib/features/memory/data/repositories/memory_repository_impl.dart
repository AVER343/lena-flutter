import 'package:drift/drift.dart';
import 'package:fpdart/fpdart.dart';
import 'package:uuid/uuid.dart';
import 'package:flutter_lena/core/errors/failures.dart';
import 'package:flutter_lena/core/mixins/repository_mixin.dart';
import '../../domain/entities/memory.dart';
import '../../domain/repository/memory_repository.dart';
import 'package:flutter_lena/core/storage/app_database.dart';

const _uuid = Uuid();

class MemoryRepositoryImpl with RepositoryMixin implements MemoryRepository {
  final AppDatabase _db;

  MemoryRepositoryImpl(this._db);

  @override
  Future<Either<Failure, List<Memory>>> getMemories() async {
    return safeCall(() async {
      final query = _db.select(_db.memoryFacts)
        ..orderBy([
          (t) => OrderingTerm(expression: t.createdAt, mode: OrderingMode.desc),
        ]);

      final rows = await query.get();

      return rows.map((row) {
        return Memory(
          id: row.id, // Now String (UUID)
          content: row.content,
          type: MemoryType.values.firstWhere(
            (e) => e.name == (row.title ?? 'fact'), // Map title to type for now
            orElse: () => MemoryType.fact,
          ),
          createdAt: row.createdAt,
          importance: 0, // TODO: Add importance to memoryFacts table
          metadata: null, // TODO: Parse JSON
        );
      }).toList();
    }, context: 'Get Memories');
  }

  @override
  Future<Either<Failure, Memory>> addMemory({
    required String content,
    required MemoryType type,
    int importance = 0,
  }) async {
    return safeCall(() async {
      final id = _uuid.v4();
      final now = DateTime.now();

      final companion = MemoryFactsCompanion(
        id: Value(id),
        userId: const Value('default-user'), // TODO: Multi-user support
        title: Value(type.name),
        content: Value(content),
        createdAt: Value(now),
      );

      await _db.into(_db.memoryFacts).insert(companion);

      return Memory(
        id: id,
        content: content,
        type: type,
        createdAt: now,
        importance: importance,
      );
    }, context: 'Add Memory');
  }

  @override
  Future<Either<Failure, Unit>> deleteMemory(String id) async {
    return safeCall(() async {
      await (_db.delete(_db.memoryFacts)..where((t) => t.id.equals(id))).go();
      return unit;
    }, context: 'Delete Memory');
  }
}
