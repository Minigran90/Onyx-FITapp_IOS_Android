import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../data/app_repository.dart';
import '../theme/app_colors.dart';
import '../ui/components/gradient_scaffold.dart';
import '../ui/components/main_scaffold_with_tabs.dart';
import '../ui/screens/community_screen.dart';
import '../ui/screens/create_workout_screen.dart';
import '../ui/screens/exercise_list_screen.dart';
import '../ui/screens/exercise_progress_screen.dart';
import '../ui/screens/history_screen.dart';
import '../ui/screens/home_screen.dart';
import '../ui/screens/medals_screen.dart';
import '../ui/screens/profile_screen.dart';
import '../ui/screens/setup_screen.dart';
import '../ui/screens/welcome_screen.dart';
import '../ui/screens/workout_edit_screen.dart';
import '../ui/screens/workout_history_detail_screen.dart';
import '../ui/screens/workout_logic_screen.dart';
import '../ui/screens/workout_preview_screen.dart';
import '../ui/screens/workout_session_screen.dart';
import '../ui/screens/workout_stats_screen.dart';
import '../ui/screens/workout_templates_screen.dart';
import '../ui/screens/workouts_list_screen.dart';
import 'slide_transitions.dart';

GoRouter createAppRouter(AppRepository repo) {
  String start() {
    // Always open Welcome (splash UI) first; it routes onward after a short delay.
    return '/welcome_screen';
  }

  CustomTransitionPage<void> page(GoRouterState state, Widget child) =>
      slideFadePage(key: state.pageKey, child: child);

  return GoRouter(
    initialLocation: start(),
    refreshListenable: repo,
    routes: [
      GoRoute(
        path: '/welcome_screen',
        pageBuilder: (_, state) => page(state, const WelcomeScreen()),
      ),
      GoRoute(
        path: '/setup_screen',
        pageBuilder: (_, state) => page(state, const SetupScreen()),
      ),
      GoRoute(
        path: '/main_tabs',
        pageBuilder: (_, state) => page(state, const MainScaffoldWithTabs()),
      ),
      GoRoute(
        path: '/home_screen',
        pageBuilder: (_, state) => page(state, const HomeScreen()),
      ),
      GoRoute(
        path: '/workouts_screen',
        pageBuilder: (_, state) => page(state, const WorkoutsListScreen()),
      ),
      GoRoute(
        path: '/history_screen',
        pageBuilder: (_, state) {
          final raw = state.uri.queryParameters['month'];
          DateTime? month;
          if (raw != null && raw.contains('-')) {
            final p = raw.split('-');
            if (p.length >= 2) {
              final y = int.tryParse(p[0]);
              final m = int.tryParse(p[1]);
              if (y != null && m != null) month = DateTime(y, m);
            }
          }
          return page(state, HistoryScreen(initialMonth: month));
        },
      ),
      GoRoute(
        path: '/community_screen',
        pageBuilder: (_, state) => page(state, const CommunityScreen()),
      ),
      GoRoute(
        path: '/workout_session/:workoutId',
        pageBuilder: (_, state) => page(
          state,
          WorkoutSessionScreen(
            workoutId: state.pathParameters['workoutId']!,
          ),
        ),
      ),
      GoRoute(
        path: '/workout_stats/:workoutId/:elapsedSeconds',
        pageBuilder: (_, state) => page(
          state,
          WorkoutStatsScreen(
            workoutId: state.pathParameters['workoutId']!,
            elapsedSeconds:
                int.tryParse(state.pathParameters['elapsedSeconds'] ?? '') ?? 0,
          ),
        ),
      ),
      GoRoute(
        path: '/workout_history_stats/:date',
        pageBuilder: (_, state) => page(
          state,
          WorkoutHistoryDetailScreen(
            date: state.pathParameters['date']!,
          ),
        ),
      ),
      GoRoute(
        path: '/workout_history_stats/:date/:workoutId',
        pageBuilder: (_, state) => page(
          state,
          WorkoutHistoryDetailScreen(
            date: state.pathParameters['date']!,
            workoutId: state.pathParameters['workoutId'],
          ),
        ),
      ),
      GoRoute(
        path: '/exercises_list_screen',
        pageBuilder: (_, state) => page(state, const ExerciseListScreen()),
      ),
      GoRoute(
        path: '/exercise_progress/:exerciseId',
        pageBuilder: (_, state) => page(
          state,
          ExerciseProgressScreen(
            exerciseId: state.pathParameters['exerciseId']!,
          ),
        ),
      ),
      GoRoute(
        path: '/create_workout',
        pageBuilder: (_, state) => page(state, const CreateWorkoutScreen()),
      ),
      GoRoute(
        path: '/workout_templates',
        pageBuilder: (_, state) => page(state, const WorkoutTemplatesScreen()),
      ),
      GoRoute(
        path: '/workout_detail/:workoutId',
        pageBuilder: (_, state) => page(
          state,
          WorkoutEditScreen(
            workoutId: state.pathParameters['workoutId']!,
            origin: state.uri.queryParameters['origin'] ?? '',
          ),
        ),
      ),
      GoRoute(
        path: '/workout_preview/:workoutId',
        pageBuilder: (_, state) => page(
          state,
          WorkoutPreviewScreen(
            workoutId: state.pathParameters['workoutId']!,
          ),
        ),
      ),
      GoRoute(
        path: '/profile_screen',
        pageBuilder: (_, state) => page(state, const ProfileScreen()),
      ),
      GoRoute(
        path: '/medals_screen',
        pageBuilder: (_, state) => page(state, const MedalsScreen()),
      ),
      GoRoute(
        path: '/logic_screen',
        pageBuilder: (_, state) => page(state, const WorkoutLogicScreen()),
      ),
    ],
    errorBuilder: (_, state) => GradientScaffold(
      body: Center(
        child: Text(
          'Route error: ${state.error}',
          style: const TextStyle(color: AppColors.red),
        ),
      ),
    ),
  );
}

extension AppRouterX on BuildContext {
  AppRepository get repo => read<AppRepository>();
}
