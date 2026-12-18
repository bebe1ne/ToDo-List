import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../models/todo_item.dart';
import '../screens/home_screen.dart';
import '../screens/todo_details_screen.dart';
import '../screens/todo_form_screen.dart';

final appRouterProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    initialLocation: '/',
    routes: [
      GoRoute(path: '/', builder: (context, state) => const HomeScreen()),
      GoRoute(
        path: '/add',
        builder: (context, state) => const TodoFormScreen(),
      ),
      GoRoute(
        path: '/todos/:id',
        builder: (context, state) =>
            TodoDetailsScreen(todoId: state.pathParameters['id']!),
      ),
      GoRoute(
        path: '/todos/:id/edit',
        builder: (context, state) =>
            TodoFormScreen(todo: state.extra as TodoItem?),
      ),
    ],
  );
});
