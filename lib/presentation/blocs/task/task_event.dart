part of 'task_bloc.dart';

abstract class TaskEvent extends Equatable {
  const TaskEvent();
  @override
  List<Object?> get props => [];
}

class TasksFetched extends TaskEvent {
  const TasksFetched();
}

class TaskAdded extends TaskEvent {
  final TaskModel task;
  const TaskAdded(this.task);

  @override
  List<Object> get props => [task];
}

class TaskUpdated extends TaskEvent {
  final TaskModel task;
  const TaskUpdated(this.task);

  @override
  List<Object> get props => [task];
}

class TaskDeleted extends TaskEvent {
  final String taskId;
  const TaskDeleted(this.taskId);

  @override
  List<Object> get props => [taskId];
}

class TaskToggleCompleted extends TaskEvent {
  final TaskModel task;
  const TaskToggleCompleted(this.task);

  @override
  List<Object> get props => [task];
}

class TaskFilterChanged extends TaskEvent {
  final TaskFilter filter;
  const TaskFilterChanged(this.filter);

  @override
  List<Object> get props => [filter];
}

class TasksCleared extends TaskEvent {
  const TasksCleared();
}

enum TaskFilter { all, active, completed }
