part of 'task_bloc.dart';

abstract class TaskState extends Equatable {
  const TaskState();
  @override
  List<Object?> get props => [];
}

class TaskInitial extends TaskState {}

class TaskLoading extends TaskState {}

class TaskOperationLoading extends TaskState {
  final List<TaskModel> tasks;
  final TaskFilter filter;
  const TaskOperationLoading({required this.tasks, required this.filter});

  @override
  List<Object> get props => [tasks, filter];
}

class TaskLoaded extends TaskState {
  final List<TaskModel> tasks;
  final TaskFilter filter;

  const TaskLoaded({required this.tasks, this.filter = TaskFilter.all});

  List<TaskModel> get filteredTasks {
    switch (filter) {
      case TaskFilter.active:
        return tasks.where((t) => !t.isCompleted).toList();
      case TaskFilter.completed:
        return tasks.where((t) => t.isCompleted).toList();
      case TaskFilter.all:
        return tasks;
    }
  }

  int get totalCount => tasks.length;
  int get completedCount => tasks.where((t) => t.isCompleted).length;
  int get activeCount => tasks.where((t) => !t.isCompleted).length;

  TaskLoaded copyWith({List<TaskModel>? tasks, TaskFilter? filter}) {
    return TaskLoaded(
      tasks: tasks ?? this.tasks,
      filter: filter ?? this.filter,
    );
  }

  @override
  List<Object> get props => [tasks, filter];
}

class TaskError extends TaskState {
  final String message;
  final List<TaskModel> previousTasks;

  const TaskError({required this.message, this.previousTasks = const []});

  @override
  List<Object> get props => [message];
}

class TaskOperationSuccess extends TaskState {
  final String message;
  final List<TaskModel> tasks;
  final TaskFilter filter;

  const TaskOperationSuccess({
    required this.message,
    required this.tasks,
    this.filter = TaskFilter.all,
  });

  @override
  List<Object> get props => [message, tasks, filter];
}
