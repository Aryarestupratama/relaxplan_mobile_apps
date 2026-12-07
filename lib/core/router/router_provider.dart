import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:relaxplan/core/router/app_routes.dart';
import 'package:relaxplan/features/home/ui/home_screen.dart';
import 'package:relaxplan/features/tasks/ui/task_detail_screen.dart';
import 'package:relaxplan/features/tasks/ui/tasks_screen.dart';

/// Router aplikasi. Rute fitur ditambahkan pada task fiturnya.
final Provider<GoRouter> routerProvider = Provider<GoRouter>((ref) {
  final GoRouter router = GoRouter(
    initialLocation: AppRoutes.home,
    routes: <RouteBase>[
      GoRoute(
        path: AppRoutes.home,
        builder: (context, state) => const HomeScreen(),
      ),
      GoRoute(
        path: AppRoutes.tasks,
        builder: (context, state) => TasksScreen(
          categoryId: state.uri.queryParameters[AppRoutes.categoryQuery],
        ),
      ),
      GoRoute(
        path: AppRoutes.taskDetail,
        builder: (context, state) =>
            TaskDetailScreen(taskId: state.pathParameters['id'] ?? ''),
      ),
    ],
  );
  ref.onDispose(router.dispose);
  return router;
});
