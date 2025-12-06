import 'package:flutter_lena/core/errors/failures.dart';
import 'package:fpdart/fpdart.dart';
import '../entities/memory.dart';

abstract interface class MemoryRepository {
  Future<Either<Failure, List<Memory>>> getMemories();
  Future<Either<Failure, Memory>> addMemory({
    required String content,
    required MemoryType type,
    int importance = 0,
  });
  Future<Either<Failure, Unit>> deleteMemory(String id);
}
