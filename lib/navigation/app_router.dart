import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../data/app_repository.dart';
import '../theme/app_colors.dart';
import '../ui/components/main_scaffold_with_tabs.dart';
import '../ui/screens/community_screen.dart';
import '../ui/screens/create_workout_screen.dart';
import '../ui/screens/exercise_list_screen.dart';
import '../ui/screens/history_screen.dart';
import '../ui/screens/home_screen.dart';
import '../ui/screens/login_screen.dart';
import '../ui/screens/profile_screen.dart';
import '../ui/screens/setup_screen.dart';
import '../ui/screens/splash_screen.dart';
import '../ui/screens/welcome_screen.dart';
import '../ui/screens/workout_edit_screen.dart';
import '../ui/screens/workout_history_detail_screen.dart';
import '../ui/screens/workout_logic_screen.dart';
import '../ui/screens/workout_preview_screen.dart';
import '../ui/screens/workout_session_screen.dart';
import '../ui/screens/workout_stats_screen.dart';
import '../ui/screens/workouts_list_screen.dart';

GoRouter createAppRouter(AppRepository repo) {
  String start() {
    if (repo.isFirstLaunch) return '/welcome_screen';
    return '/splash_screen';
  }

  return GoRouter(
    initialLocation: start(),
    refreshListenable: repo,
    routes: [
      GoRoute(path: '/welcome_screen', builder: (_, _) => const WelcomeScreen()),
      GoRoute(path: '/splash_screen', builder: (_, _) => const SplashScreen()),
      GoRoute(path: '/login_screen', builder: (_, _) => const LoginScreen()),
      GoRoute(path: '/setup_screen', builder: (_, _) => const SetupScreen()),
      GoRoute(
        path: '/main_tabs',
        builder: (_, _) => const MainScaffoldWithTabs(),
      ),
      GoRoute(
        path: '/home_screen',
        builder: (_, _) => const HomeScreen(),
      ),
      GoRoute(
        path: '/workouts_screen',
        builder: (_, _) => const WorkoutsListScreen(),
      ),
      GoRoute(
        path: '/history_screen',
        builder: (_, _) => const HistoryScreen(),
      ),
      GoRoute(
        path: '/community_screen',
        builder: (_, _) => const CommunityScreen(),
      ),
      GoRoute(
        path: '/workout_session/:workoutId',
        builder: (_, state) => WorkoutSessionScreen(
          workoutId: state.pathParameters['workoutId']!,
        ),
      ),
      GoRoute(
        path: '/workout_stats/:workoutId/:elapsedSeconds',
        builder: (_, state) => WorkoutStatsScreen(
          workoutId: state.pathParameters['workoutId']!,
          elapsedSeconds:
              int.tryParse(state.pathParameters['elapsedSeconds'] ?? '') ?? 0,
        ),
      ),
      GoRoute(
        path: '/workout_history_stats/:date',
        builder: (_, state) => WorkoutHistoryDetailScreen(
          date: state.pathParameters['date']!,
        ),
      ),
      GoRoute(
        path: '/workout_history_stats/:date/:workoutId',
        builder: (_, state) => WorkoutHistoryDetailScreen(
          date: state.pathParameters['date']!,
          workoutId: state.pathParameters['workoutId'],
        ),
      ),
      GoRoute(
        path: '/exercises_list_screen',
        builder: (_, _) => const ExerciseListScreen(),
      ),
      GoRoute(
        path: '/create_workout',
        builder: (_, _) => const CreateWorkoutScreen(),
      ),
      GoRoute(
        path: '/workout_detail/:workoutId',
        builder: (_, state) => WorkoutEditScreen(
          workoutId: state.pathParameters['workoutId']!,
          origin: state.uri.queryParameters['origin'] ?? '',
        ),
      ),
      GoRoute(
        path: '/workout_preview/:workoutId',
        builder: (_, state) => WorkoutPreviewScreen(
          workoutId: state.pathParameters['workoutId']!,
        ),
      ),
      GoRoute(
        path: '/profile_screen',
        builder: (_, _) => const ProfileScreen(),
      ),
      GoRoute(
        path: '/logic_screen',
        builder: (_, _) => const WorkoutLogicScreen(),
      ),
    ],
    errorBuilder: (_, state) => Scaffold(
      backgroundColor: AppColors.black,
      body: Center(
        child: Text('Route error: ${state.error}',
            style: const TextStyle(color: AppColors.red)),
      ),
    ),
  );
}

/// Convenience for reading router from context if needed later.
extension AppRouterX on BuildContext {
  AppRepository get repo => read<AppRepository>();
}
