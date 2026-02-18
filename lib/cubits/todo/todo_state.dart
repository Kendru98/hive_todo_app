part of 'todo_cubit.dart';

abstract class TodoState {}

class TodoInitial extends TodoState {}

class TodoLoaded extends TodoState {
  final List<ToDo> todos;

  TodoLoaded(this.todos);
}
