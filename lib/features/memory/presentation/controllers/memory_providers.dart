import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/entities/memory.dart';
import 'package:flutter_lena/core/providers/core_providers.dart';
import 'package:flutter_lena/core/utils/logger.dart';
import '../../domain/repository/memory_repository.dart';

// ============================================================================
// FILTER
// ============================================================================

class MemoryFilterState {
  final String query;
  final Set<MemoryType> selectedTypes;
  final int minImportance;

  const MemoryFilterState({
    this.query = '',
    this.selectedTypes = const {},
    this.minImportance = 0,
  });

  MemoryFilterState copyWith({
    String? query,
    Set<MemoryType>? selectedTypes,
    int? minImportance,
  }) {
    return MemoryFilterState(
      query: query ?? this.query,
      selectedTypes: selectedTypes ?? this.selectedTypes,
      minImportance: minImportance ?? this.minImportance,
    );
  }
}

final memoryFilterProvider =
    StateNotifierProvider<MemoryFilterNotifier, MemoryFilterState>((ref) {
      return MemoryFilterNotifier();
    });

class MemoryFilterNotifier extends StateNotifier<MemoryFilterState> {
  MemoryFilterNotifier() : super(const MemoryFilterState());

  void setQuery(String query) {
    state = state.copyWith(query: query);
  }

  void toggleType(MemoryType type) {
    final types = Set<MemoryType>.from(state.selectedTypes);
    if (types.contains(type)) {
      types.remove(type);
    } else {
      types.add(type);
    }
    state = state.copyWith(selectedTypes: types);
  }

  void setMinImportance(int importance) {
    state = state.copyWith(minImportance: importance);
  }
}

// ============================================================================
// MEMORY LIST
// ============================================================================

final memoryListProvider =
    StateNotifierProvider<MemoryListNotifier, AsyncValue<List<Memory>>>((ref) {
      final repository = ref.watch(memoryRepositoryProvider);
      return MemoryListNotifier(repository);
    });

class MemoryListNotifier extends StateNotifier<AsyncValue<List<Memory>>> {
  final MemoryRepository _repository;

  MemoryListNotifier(this._repository) : super(const AsyncValue.loading()) {
    _loadMemories();
  }

  Future<void> _loadMemories() async {
    final result = await _repository.getMemories();
    result.fold(
      (failure) => state = AsyncValue.error(
        failure,
        failure.stackTrace ?? StackTrace.current,
      ),
      (memories) => state = AsyncValue.data(memories),
    );
  }

  Future<void> addMemory(String content, MemoryType type) async {
    final result = await _repository.addMemory(content: content, type: type);

    result.fold(
      (failure) {
        // We could also set state to error if we want to show it in the list
        // or rely on a global toast listener for side-effects
        AppLogger.error('Failed to add memory', failure, null, true);
      },
      (newMemory) {
        state.whenData((currentList) {
          state = AsyncValue.data([newMemory, ...currentList]);
        });
      },
    );
  }

  Future<void> deleteMemory(String id) async {
    final result = await _repository.deleteMemory(id);

    result.fold(
      (failure) =>
          AppLogger.error('Failed to delete memory', failure, null, true),
      (_) {
        state.whenData((currentList) {
          state = AsyncValue.data(
            currentList.where((m) => m.id != id).toList(),
          );
        });
      },
    );
  }
}
