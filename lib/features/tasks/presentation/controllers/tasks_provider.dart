import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/entities/task.dart';
import '../../domain/repositories/task_repository.dart';
import 'package:flutter_lena/core/providers/core_providers.dart';
import '../../data/repositories/task_repository_impl.dart';

enum TaskFilterType { inbox, today, suggestions, completed, project }

final tasksFilterProvider =
    StateNotifierProvider<TasksFilterNotifier, TaskFilterType>((ref) {
      return TasksFilterNotifier();
    });

class TasksFilterNotifier extends StateNotifier<TaskFilterType> {
  TasksFilterNotifier() : super(TaskFilterType.inbox);
  void setFilter(TaskFilterType filter) => state = filter;
}

final taskRepositoryProvider = Provider<TaskRepository>((ref) {
  final db = ref.watch(appDatabaseProvider);
  return TaskRepositoryImpl(db);
});

final tasksProvider =
    StateNotifierProvider<TasksNotifier, AsyncValue<List<Task>>>((ref) {
      final repository = ref.watch(taskRepositoryProvider);
      return TasksNotifier(repository);
    });

class TasksNotifier extends StateNotifier<AsyncValue<List<Task>>> {
  final TaskRepository _repository;

  TasksNotifier(this._repository) : super(const AsyncValue.loading()) {
    _loadTasks();
  }

  Future<void> _loadTasks() async {
    final result = await _repository.getTasks();
    result.fold(
      (error) => state = AsyncValue.error(error, StackTrace.current),
      (tasks) => state = AsyncValue.data(tasks),
    );
  }

  Future<void> createTask(String title, {String? description}) async {
    final now = DateTime.now();
    final task = Task(
      id: '', // Repo will generate UUID
      userId: 'default-user',
      title: title,
      description: description,
      createdAt: now,
      updatedAt: now,
    );

    final result = await _repository.createTask(task);
    result.fold(
      (error) => null, // Handle error logic if needed
      (newTask) {
        state.whenData((currentTasks) {
          state = AsyncValue.data([newTask, ...currentTasks]);
        });
      },
    );
  }

  Future<void> toggleComplete(Task task) async {
    final updatedTask = task.copyWith(isCompleted: !task.isCompleted);

    final result = await _repository.updateTask(updatedTask);

    result.fold((error) => null, (savedTask) {
      state.whenData((currentTasks) {
        state = AsyncValue.data(
          currentTasks.map((t) => t.id == task.id ? savedTask : t).toList(),
        );
      });
    });
  }

  Future<void> deleteTask(String id) async {
    final result = await _repository.deleteTask(id);

    result.fold((error) => null, (_) {
      state.whenData((currentTasks) {
        state = AsyncValue.data(currentTasks.where((t) => t.id != id).toList());
      });
    });
  }
}
