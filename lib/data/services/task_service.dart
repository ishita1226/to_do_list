import 'package:dio/dio.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/task_model.dart';
import '../../core/constants/app_constants.dart';

class TaskService {
  late final Dio _dio;

  TaskService() {
    _dio = Dio(
      BaseOptions(
        connectTimeout: const Duration(seconds: 15),
        receiveTimeout: const Duration(seconds: 15),
        headers: {'Content-Type': 'application/json'},
      ),
    );

    // Add logging interceptor in debug mode
    _dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) async {
          // Attach fresh ID token to every request
          final token = await _getIdToken();
          if (token != null) {
            options.queryParameters['auth'] = token;
          }
          handler.next(options);
        },
        onError: (DioException e, handler) {
          handler.next(e);
        },
      ),
    );
  }

  Future<String?> _getIdToken() async {
    try {
      final user = FirebaseAuth.instance.currentUser;
      if (user != null) {
        return await user.getIdToken();
      }
    } catch (_) {}
    return null;
  }

  String _uid() {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) throw Exception('User not authenticated');
    return user.uid;
  }

  // Fetch all tasks for the current user
  Future<List<TaskModel>> fetchTasks() async {
    try {
      final uid = _uid();
      final url = AppConstants.tasksEndpoint(uid);
      final response = await _dio.get(url);

      if (response.data == null) return [];

      final Map<String, dynamic> data =
          Map<String, dynamic>.from(response.data);

      return data.entries
          .map((e) => TaskModel.fromJson(
                Map<String, dynamic>.from(e.value),
                keyId: e.key,
              ))
          .toList()
        ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
    } on DioException catch (e) {
      throw _handleDioError(e);
    }
  }

  // Add a new task (POST returns auto-generated Firebase key)
  Future<TaskModel> addTask(TaskModel task) async {
    try {
      final uid = _uid();
      final url = AppConstants.tasksEndpoint(uid);
      final response = await _dio.post(url, data: task.toJson());

      // Firebase REST POST returns { "name": "<generated_key>" }
      final String generatedKey = response.data['name'];
      return task.copyWith(id: generatedKey);
    } on DioException catch (e) {
      throw _handleDioError(e);
    }
  }

  // Update existing task (PATCH)
  Future<TaskModel> updateTask(TaskModel task) async {
    try {
      final uid = _uid();
      final url = AppConstants.taskEndpoint(uid, task.id);
      await _dio.patch(url, data: task.toJson());
      return task;
    } on DioException catch (e) {
      throw _handleDioError(e);
    }
  }

  // Delete a task (DELETE)
  Future<void> deleteTask(String taskId) async {
    try {
      final uid = _uid();
      final url = AppConstants.taskEndpoint(uid, taskId);
      await _dio.delete(url);
    } on DioException catch (e) {
      throw _handleDioError(e);
    }
  }

  // Toggle task completion
  Future<TaskModel> toggleTaskCompletion(TaskModel task) async {
    final updatedTask = task.copyWith(isCompleted: !task.isCompleted);
    return updateTask(updatedTask);
  }

  Exception _handleDioError(DioException e) {
    switch (e.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.receiveTimeout:
        return Exception('Connection timed out. Check your internet.');
      case DioExceptionType.connectionError:
        return Exception('No internet connection.');
      default:
        final statusCode = e.response?.statusCode;
        if (statusCode == 401) return Exception('Unauthorized. Please login again.');
        if (statusCode == 403) return Exception('Access denied.');
        return Exception(e.message ?? 'Something went wrong.');
    }
  }
}
