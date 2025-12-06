import 'package:freezed_annotation/freezed_annotation.dart';

part 'memory.freezed.dart';
part 'memory.g.dart';

enum MemoryType { fact, preference, goal, habit }

@freezed
class Memory with _$Memory {
  const factory Memory({
    required String id, // Changed to String (UUID)
    required String content,
    required MemoryType type,
    required DateTime createdAt,
    @Default(0) int importance, // 0 to 5
    Map<String, dynamic>? metadata,
  }) = _Memory;

  factory Memory.fromJson(Map<String, dynamic> json) => _$MemoryFromJson(json);
}
