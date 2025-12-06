import 'package:drift/drift.dart';
import 'package:fpdart/fpdart.dart' hide Task;
import 'package:uuid/uuid.dart';
import '../../../../core/storage/app_database.dart';
import '../../domain/entities/task.dart' as domain;
import '../../domain/repositories/task_repository.dart';

const _uuid = Uuid();

class TaskRepositoryImpl implements TaskRepository {
  final AppDatabase _db;

  TaskRepositoryImpl(this._db);

  @override
  Future<Either<Exception, List<domain.Task>>> getTasks() async {
    try {
      final rows =
          await (_db.select(_db.tasks)..orderBy([
                (t) => OrderingTerm(
                  expression: t.createdAt,
                  mode: OrderingMode.desc,
                ),
              ]))
              .get();

      final tasks = rows
          .map(
            (row) => domain.Task(
              id: row.id,
              userId: row.userId,
              title: row.title,
              description: row.description,
              priority: row.priority,
              dueDate: row.dueDate,
              isCompleted: row.completed,
              createdAt: row.createdAt,
              updatedAt: row.createdAt, // Schema limitation
            ),
          )
          .toList();
      return Right(tasks);
    } catch (e) {
      return Left(Exception(e.toString()));
    }
  }

  @override
  Future<Either<Exception, domain.Task>> createTask(domain.Task task) async {
    try {
      final id = _uuid.v4();
      final now = DateTime.now();

      final companion = TasksCompanion(
        id: Value(id),
        userId: const Value('default-user'),
        title: Value(task.title),
        description: Value(task.description),
        priority: Value(task.priority),
        dueDate: Value(task.dueDate),
        completed: Value(task.isCompleted),
        createdAt: Value(now),
      );

      await _db.into(_db.tasks).insert(companion);

      return Right(task.copyWith(id: id, createdAt: now, updatedAt: now));
    } catch (e) {
      return Left(Exception(e.toString()));
    }
  }

  @override
  Future<Either<Exception, domain.Task>> updateTask(domain.Task task) async {
    try {
      final companion = TasksCompanion(
        title: Value(task.title),
        description: Value(task.description),
        priority: Value(task.priority),
        dueDate: Value(task.dueDate),
        completed: Value(task.isCompleted),
      );

      await (_db.update(
        _db.tasks,
      )..where((t) => t.id.equals(task.id))).write(companion);
      return Right(task);
    } catch (e) {
      return Left(Exception(e.toString()));
    }
  }

  @override
  Future<Either<Exception, Unit>> deleteTask(String id) async {
    try {
      await (_db.delete(_db.tasks)..where((t) => t.id.equals(id))).go();
      return const Right(unit);
    } catch (e) {
      return Left(Exception(e.toString()));
    }
  }
}
