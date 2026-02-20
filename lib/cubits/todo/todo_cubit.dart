import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hive_todo_app/boxes.dart';
import 'package:hive_todo_app/model/todo.dart';

part 'todo_state.dart';

class TodoCubit extends Cubit<TodoState> {
  var box = Boxes.getToDos();

  TodoCubit() : super(TodoInitial()) {
    fetchTodos();
  }

  void fetchTodos() {
    final todos = box.values.toList().cast<ToDo>();
    emit(TodoLoaded(todos));
  }

  void countProgress(List<bool> checkedList, ToDo toDo) {
    int checkedValues = 0;
    int listSize = checkedList.length;

    checkedList.forEach((element) {
      if (element) checkedValues = checkedValues + 1;
    });

    double progress = (checkedValues / listSize) * 100;
    updateProgress(progress, toDo);
  }

  Future<void> updateProgress(double progress, ToDo toDo) async {
    toDo.progress = progress;
    await toDo.save();
    fetchTodos();
  }

  Future<void> deleteTodo(ToDo toDo) async {
    await toDo.delete();
    fetchTodos();
  }

  Future<void> addTodo(
    String name,
    List<String> listtodo,
    bool reminderset,
    DateTime reminder,
  ) async {
    List<bool> isChecked = List<bool>.filled(listtodo.length, false);
    final ToDo toDoData = ToDo()
      ..setreminder = reminderset
      ..endDate = reminder
      ..name = name
      ..createdDate = DateTime.now()
      ..thingstodo = listtodo
      ..progress = 0
      ..isChecked = isChecked;

    await box.add(toDoData);
    fetchTodos();
  }

  Future<void> editToDo(
    ToDo toDo,
    String name,
    List<String> listtodo,
    List<bool> isChecked,
  ) async {
    var listdiff = listtodo.length - isChecked.length;
    var isCheckedfixed = List<bool>.filled(listdiff, false);
    List<bool> newList = new List.from(isChecked)..addAll(isCheckedfixed);
    int checkedValues = 0;
    newList.forEach(
      (element) {
        if (element) checkedValues = checkedValues + 1;
      },
    );
    toDo.name = name;
    toDo.thingstodo = listtodo;
    toDo.isChecked = newList;
    toDo.progress = (checkedValues / listtodo.length) * 100;
    await toDo.save();
    fetchTodos();
  }
}
