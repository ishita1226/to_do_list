import '../models/task_model.dart';
import '../services/task_service.dart';

class TaskRepository {
  final TaskService _taskService;

  TaskRepository({TaskService? taskService})
      : _taskService = taskService ?? TaskService();

  Future<List<TaskModel>> fetchTasks() => _taskService.fetchTasks();

  Future<TaskModel> addTask(TaskModel task) => _taskService.addTask(task);

  Future<TaskModel> updateTask(TaskModel task) => _taskService.updateTask(task);

  Future<void> deleteTask(String taskId) => _taskService.deleteTask(taskId);

  Future<TaskModel> toggleTaskCompletion(TaskModel task) =>
      _taskService.toggleTaskCompletion(task);
}
