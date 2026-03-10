import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:to_do_list/presentation/blocs/auth/auth_bloc.dart';
import 'package:to_do_list/presentation/blocs/task/task_bloc.dart';
import 'package:to_do_list/presentation/screens/auth/login_screen.dart';
import 'package:to_do_list/presentation/screens/home/home_screen.dart';
import '../../data/repositories/task_repository.dart';

class AppRouter extends StatelessWidget {
  const AppRouter({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AuthBloc, AuthState>(
      builder: (context, state) {
        if (state is AuthAuthenticated) {
          return BlocProvider(
            create: (_) => TaskBloc(taskRepository: TaskRepository()),
            child: const HomeScreen(),
          );
        }

        if (state is AuthLoading || state is AuthInitial) {
          return const Scaffold(
            body: Center(
              child: CircularProgressIndicator(color: Color(0xFF6C63FF)),
            ),
          );
        }

        return const LoginScreen();
      },
    );
  }
}
