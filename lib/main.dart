import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:hive_todo_app/cubits/theme/theme_cubit.dart';
import 'package:hive_todo_app/cubits/todo/todo_cubit.dart';
import 'package:hive_todo_app/model/todo.dart';
import 'package:hive_todo_app/pages/homepage.dart';
import 'package:hive_todo_app/pages/splash_screen.dart';
import 'package:hive_todo_app/utils/user_preferences.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Hive.initFlutter();
  Hive.registerAdapter(ToDoAdapter());
  await Hive.openBox<ToDo>('todos');

  await UserSimplePreferences.init().then(
    (preferences) {
      bool isDarkTheme = UserSimplePreferences.getDarkTheme() ?? false;
      return runApp(
        BlocProvider<ThemeCubit>(
          create: (BuildContext context) => ThemeCubit(isDarkMode: isDarkTheme),
          child: MyApp(),
        ),
      );
    },
  );
}

class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    bool firstrun = UserSimplePreferences.getFirstRun() ?? false;
    return BlocProvider<TodoCubit>(
      create: (context) => TodoCubit(),
      child: BlocBuilder<ThemeCubit, ThemeState>(
        builder: (context, themeState) {
          return MaterialApp(
            theme: themeState.themeData,
            home: firstrun ? const HomePage() : const SplashScreen(),
          );
        },
      ),
    );
  }
}
