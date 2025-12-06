import 'package:fpdart/fpdart.dart' hide Task;
import '../entities/task.dart';

abstract interface class TaskRepository {
  Future<Either<Exception, List<Task>>> getTasks();
  Future<Either<Exception, Task>> createTask(Task task);
  Future<Either<Exception, Task>> updateTask(Task task);
  Future<Either<Exception, Unit>> deleteTask(String id);
}
