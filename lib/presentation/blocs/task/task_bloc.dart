import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../data/models/task_model.dart';
import '../../../data/repositories/task_repository.dart';

part 'task_event.dart';
part 'task_state.dart';

class TaskBloc extends Bloc<TaskEvent, TaskState> {
  final TaskRepository _taskRepository;

  TaskBloc({required TaskRepository taskRepository})
      : _taskRepository = taskRepository,
        super(TaskInitial()) {
    on<TasksFetched>(_onFetch);
    on<TaskAdded>(_onAdd);
    on<TaskUpdated>(_onUpdate);
    on<TaskDeleted>(_onDelete);
    on<TaskToggleCompleted>(_onToggle);
    on<TaskFilterChanged>(_onFilterChanged);
    on<TasksCleared>(_onCleared);
  }

  List<TaskModel> _getCurrentTasks() {
    final state = this.state;
    if (state is TaskLoaded) return state.tasks;
    if (state is TaskOperationLoading) return state.tasks;
    if (state is TaskError) return state.previousTasks;
    if (state is TaskOperationSuccess) return state.tasks;
    return [];
  }

  TaskFilter _getCurrentFilter() {
    final state = this.state;
    if (state is TaskLoaded) return state.filter;
    if (state is TaskOperationLoading) return state.filter;
    return TaskFilter.all;
  }

  Future<void> _onFetch(TasksFetched event, Emitter<TaskState> emit) async {
    emit(TaskLoading());
    try {
      final tasks = await _taskRepository.fetchTasks();
      emit(TaskLoaded(tasks: tasks, filter: TaskFilter.all));
    } catch (e) {
      emit(TaskError(message: e.toString().replaceAll('Exception: ', '')));
    }
  }

  Future<void> _onAdd(TaskAdded event, Emitter<TaskState> emit) async {
    final currentTasks = _getCurrentTasks();
    final currentFilter = _getCurrentFilter();

    emit(TaskOperationLoading(tasks: currentTasks, filter: currentFilter));
    try {
      final savedTask = await _taskRepository.addTask(event.task);
      final updatedTasks = [savedTask, ...currentTasks];
      emit(TaskLoaded(tasks: updatedTasks, filter: currentFilter));
    } catch (e) {
      emit(TaskError(
        message: e.toString().replaceAll('Exception: ', ''),
        previousTasks: currentTasks,
      ));
    }
  }

  Future<void> _onUpdate(TaskUpdated event, Emitter<TaskState> emit) async {
    final currentTasks = _getCurrentTasks();
    final currentFilter = _getCurrentFilter();

    emit(TaskOperationLoading(tasks: currentTasks, filter: currentFilter));
    try {
      final updatedTask = await _taskRepository.updateTask(event.task);
      final updatedTasks = currentTasks
          .map((t) => t.id == updatedTask.id ? updatedTask : t)
          .toList();
      emit(TaskLoaded(tasks: updatedTasks, filter: currentFilter));
    } catch (e) {
      emit(TaskError(
        message: e.toString().replaceAll('Exception: ', ''),
        previousTasks: currentTasks,
      ));
    }
  }

  Future<void> _onDelete(TaskDeleted event, Emitter<TaskState> emit) async {
    final currentTasks = _getCurrentTasks();
    final currentFilter = _getCurrentFilter();

    emit(TaskOperationLoading(tasks: currentTasks, filter: currentFilter));
    try {
      await _taskRepository.deleteTask(event.taskId);
      final updatedTasks = currentTasks.where((t) => t.id != event.taskId).toList();
      emit(TaskLoaded(tasks: updatedTasks, filter: currentFilter));
    } catch (e) {
      emit(TaskError(
        message: e.toString().replaceAll('Exception: ', ''),
        previousTasks: currentTasks,
      ));
    }
  }

  Future<void> _onToggle(
      TaskToggleCompleted event, Emitter<TaskState> emit) async {
    final currentTasks = _getCurrentTasks();
    final currentFilter = _getCurrentFilter();

    // Optimistic update
    final optimisticTask = event.task.copyWith(isCompleted: !event.task.isCompleted);
    final optimisticTasks = currentTasks
        .map((t) => t.id == optimisticTask.id ? optimisticTask : t)
        .toList();
    emit(TaskLoaded(tasks: optimisticTasks, filter: currentFilter));

    try {
      final updatedTask = await _taskRepository.toggleTaskCompletion(event.task);
      final updatedTasks = optimisticTasks
          .map((t) => t.id == updatedTask.id ? updatedTask : t)
          .toList();
      emit(TaskLoaded(tasks: updatedTasks, filter: currentFilter));
    } catch (e) {
      // Revert on error
      emit(TaskLoaded(tasks: currentTasks, filter: currentFilter));
      emit(TaskError(
        message: e.toString().replaceAll('Exception: ', ''),
        previousTasks: currentTasks,
      ));
    }
  }

  void _onFilterChanged(TaskFilterChanged event, Emitter<TaskState> emit) {
    final currentTasks = _getCurrentTasks();
    emit(TaskLoaded(tasks: currentTasks, filter: event.filter));
  }

  void _onCleared(TasksCleared event, Emitter<TaskState> emit) {
    emit(TaskInitial());
  }
}
