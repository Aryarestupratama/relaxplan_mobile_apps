import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:relaxplan/features/events/ui/events_screen.dart';
import 'package:relaxplan/core/router/app_routes.dart';
import 'package:relaxplan/core/router/auth_redirect.dart';
import 'package:relaxplan/core/texts/app_texts.dart';
import 'package:relaxplan/features/attachments/ui/attachment_viewer_screen.dart';
import 'package:relaxplan/features/error/ui/server_error_screen.dart';
import 'package:relaxplan/features/auth/state/session_controller.dart';
import 'package:relaxplan/features/auth/ui/delete_account_screen.dart';
import 'package:relaxplan/features/auth/ui/forgot_password_screen.dart';
import 'package:relaxplan/features/auth/ui/sign_in_screen.dart';
import 'package:relaxplan/features/auth/ui/sign_up_screen.dart';
import 'package:relaxplan/features/auth/ui/splash_screen.dart';
import 'package:relaxplan/features/auth/ui/verify_email_screen.dart';
import 'package:relaxplan/features/categories/ui/categories_screen.dart';
import 'package:relaxplan/features/crisis/ui/crisis_contacts_screen.dart';
import 'package:relaxplan/features/focus/ui/focus_screen.dart';
import 'package:relaxplan/features/home/ui/home_screen.dart';
import 'package:relaxplan/features/inbox/ui/inbox_screen.dart';
import 'package:relaxplan/features/legal/data/legal_kind.dart';
import 'package:relaxplan/features/legal/ui/legal_screen.dart';
import 'package:relaxplan/features/notes/ui/note_detail_screen.dart';
import 'package:relaxplan/features/notes/ui/note_form_screen.dart';
import 'package:relaxplan/features/notes/ui/note_search_screen.dart';
import 'package:relaxplan/features/notes/ui/notes_screen.dart';
import 'package:relaxplan/features/onboarding/state/onboarding_providers.dart';
import 'package:relaxplan/features/onboarding/ui/onboarding_screen.dart';
import 'package:relaxplan/features/planner/state/split_prefill.dart';
import 'package:relaxplan/features/planner/ui/split_screen.dart';
import 'package:relaxplan/features/reminders/state/setup_providers.dart';
import 'package:relaxplan/features/reminders/ui/reminder_screen.dart';
import 'package:relaxplan/features/reminders/ui/reminder_setup_screen.dart';
import 'package:relaxplan/features/schedule/state/schedule_view.dart';
import 'package:relaxplan/features/schedule/ui/schedule_screen.dart';
import 'package:relaxplan/features/search/ui/search_screen.dart';
import 'package:relaxplan/features/search/ui/task_search_screen.dart';
import 'package:relaxplan/features/eisenhower/ui/eisenhower_screen.dart';
import 'package:relaxplan/features/kanban/ui/kanban_screen.dart';
import 'package:relaxplan/features/settings/ui/about_screen.dart';
import 'package:relaxplan/features/settings/ui/change_password_screen.dart';
import 'package:relaxplan/features/settings/ui/feedback_screen.dart';
import 'package:relaxplan/features/settings/ui/help_screen.dart';
import 'package:relaxplan/features/settings/ui/priority_method_screen.dart';
import 'package:relaxplan/features/settings/ui/edit_profile_screen.dart';
import 'package:relaxplan/features/settings/ui/settings_screen.dart';
import 'package:relaxplan/features/settings/ui/sleep_settings_screen.dart';
import 'package:relaxplan/features/settings/ui/theme_screen.dart';
import 'package:relaxplan/features/shell/ui/main_shell.dart';
import 'package:relaxplan/features/stats/ui/focus_time_screen.dart';
import 'package:relaxplan/features/stats/ui/recap_screen.dart';
import 'package:relaxplan/features/stats/ui/share_recap_screen.dart';
import 'package:relaxplan/features/stats/ui/sleep_stats_screen.dart';
import 'package:relaxplan/features/stats/ui/statistics_screen.dart';
import 'package:relaxplan/features/tasks/ui/task_detail_screen.dart';

/// Router aplikasi. Pengalihan mengikuti keadaan sesi (masuk, keluar,
/// sesi berakhir) lewat [authRedirect]. Rute fitur ditambahkan pada task
/// fiturnya.
final Provider<GoRouter> routerProvider = Provider<GoRouter>((ref) {
  // Router dibangun sekali; perubahan sesi hanya memicu pengalihan ulang.
  final ValueNotifier<int> sessionChanges = ValueNotifier<int>(0);
  ref.listen(sessionControllerProvider, (previous, next) {
    sessionChanges.value++;
  });
  // Penyiapan selesai atau dilewati: arahkan ulang dari layar Penyiapan.
  ref.listen(setupPendingProvider, (previous, next) {
    sessionChanges.value++;
  });
  // Onboarding selesai atau dilewati: arahkan ulang ke layar tamu.
  ref.listen(onboardingPendingProvider, (previous, next) {
    sessionChanges.value++;
  });

  final GoRouter router = GoRouter(
    initialLocation: AppRoutes.home,
    refreshListenable: sessionChanges,
    redirect: (context, state) => authRedirect(
      session: ref.read(sessionControllerProvider),
      location: state.uri.path,
      setupPending: ref.read(setupPendingProvider),
      onboardingPending: ref.read(onboardingPendingProvider),
    ),
    routes: <RouteBase>[
      GoRoute(
        path: AppRoutes.splash,
        builder: (context, state) => const SplashScreen(),
      ),
      GoRoute(
        path: AppRoutes.onboarding,
        builder: (context, state) => const OnboardingScreen(),
      ),
      GoRoute(
        path: AppRoutes.signIn,
        builder: (context, state) => const SignInScreen(),
      ),
      GoRoute(
        path: AppRoutes.signUp,
        builder: (context, state) => const SignUpScreen(),
      ),
      GoRoute(
        path: AppRoutes.forgotPassword,
        builder: (context, state) => const ForgotPasswordScreen(),
      ),
      GoRoute(
        path: AppRoutes.verifyEmail,
        builder: (context, state) => const VerifyEmailScreen(),
      ),
      GoRoute(
        path: AppRoutes.deleteAccount,
        // Dialog di atas layar asal (mockup 42).
        pageBuilder: (context, state) {
          final Duration duration = MediaQuery.disableAnimationsOf(context)
              ? Duration.zero
              : const Duration(milliseconds: 150);
          return CustomTransitionPage<void>(
            key: state.pageKey,
            opaque: false,
            barrierDismissible: true,
            barrierColor: Colors.black54,
            barrierLabel: AppTexts.cancel,
            transitionDuration: duration,
            reverseTransitionDuration: duration,
            transitionsBuilder: (context, animation, _, child) =>
                FadeTransition(opacity: animation, child: child),
            child: const DeleteAccountScreen(),
          );
        },
      ),
      GoRoute(
        path: AppRoutes.terms,
        builder: (context, state) => const LegalScreen(kind: LegalKind.terms),
      ),
      GoRoute(
        path: AppRoutes.privacy,
        builder: (context, state) => const LegalScreen(kind: LegalKind.privacy),
      ),
      GoRoute(
        path: AppRoutes.crisisContacts,
        builder: (context, state) => const CrisisContactsScreen(),
      ),
      GoRoute(
        path: AppRoutes.reminderScreen,
        builder: (context, state) =>
            ReminderScreen(taskId: state.pathParameters['id'] ?? ''),
      ),
      GoRoute(
        path: AppRoutes.setup,
        builder: (context, state) => const ReminderSetupScreen(firstRun: true),
      ),
      GoRoute(
        path: AppRoutes.reminders,
        builder: (context, state) => const ReminderSetupScreen(firstRun: false),
      ),
      GoRoute(
        path: AppRoutes.settings,
        builder: (context, state) => const SettingsScreen(),
      ),
      GoRoute(
        path: AppRoutes.about,
        builder: (context, state) => const AboutScreen(),
      ),
      GoRoute(
        path: AppRoutes.feedback,
        builder: (context, state) => const FeedbackScreen(),
      ),
      GoRoute(
        path: AppRoutes.help,
        builder: (context, state) => const HelpScreen(),
      ),
      GoRoute(
        path: AppRoutes.changePassword,
        builder: (context, state) => const ChangePasswordScreen(),
      ),
      GoRoute(
        path: AppRoutes.editProfile,
        builder: (context, state) => const EditProfileScreen(),
      ),
      GoRoute(
        path: AppRoutes.events,
        builder: (context, state) => const EventsScreen(),
      ),
      GoRoute(
        path: AppRoutes.categorySettings,
        builder: (context, state) => const CategoriesScreen(),
      ),
      GoRoute(
        path: AppRoutes.statistics,
        builder: (context, state) => const StatisticsScreen(),
      ),
      GoRoute(
        path: AppRoutes.statsFocus,
        builder: (context, state) => FocusTimeScreen(
          initialMonth:
              state.uri.queryParameters[AppRoutes.statsMonthQuery] == '1',
          initialOffset:
              int.tryParse(
                state.uri.queryParameters[AppRoutes.statsOffsetQuery] ?? '',
              ) ??
              0,
        ),
      ),
      GoRoute(
        path: AppRoutes.statsSleep,
        builder: (context, state) => SleepStatsScreen(
          initialMonth:
              state.uri.queryParameters[AppRoutes.statsMonthQuery] == '1',
          initialOffset:
              int.tryParse(
                state.uri.queryParameters[AppRoutes.statsOffsetQuery] ?? '',
              ) ??
              0,
        ),
      ),
      GoRoute(
        path: AppRoutes.statsRecap,
        builder: (context, state) => const RecapScreen(),
      ),
      GoRoute(
        path: AppRoutes.statsShare,
        builder: (context, state) => const ShareRecapScreen(),
      ),
      GoRoute(
        path: AppRoutes.kanban,
        builder: (context, state) => const KanbanScreen(),
      ),
      GoRoute(
        path: AppRoutes.eisenhower,
        builder: (context, state) => const EisenhowerScreen(),
      ),
      GoRoute(
        path: AppRoutes.priorityMethod,
        builder: (context, state) => const PriorityMethodScreen(),
      ),
      GoRoute(
        path: AppRoutes.themeSettings,
        builder: (context, state) => const ThemeScreen(),
      ),
      GoRoute(
        path: AppRoutes.sleepSettings,
        builder: (context, state) => const SleepSettingsScreen(),
      ),
      GoRoute(
        path: AppRoutes.notifications,
        builder: (context, state) => const InboxScreen(),
      ),
      GoRoute(
        path: AppRoutes.taskSearch,
        builder: (context, state) => const TaskSearchScreen(),
      ),
      GoRoute(
        path: AppRoutes.noteSearch,
        builder: (context, state) => const NoteSearchScreen(),
      ),
      GoRoute(
        path: AppRoutes.search,
        builder: (context, state) => const SearchScreen(),
      ),
      GoRoute(
        path: AppRoutes.serverError,
        builder: (context, state) => ServerErrorScreen(
          code: state.uri.queryParameters[AppRoutes.errorCodeQuery],
        ),
      ),
      // Rute tab di dalam kerangka navigasi bawah (CMP-P06, OQ-DP2). Rute
      // lain berada di luarnya, jadi dibuka di atas dan menutup bar.
      ShellRoute(
        builder: (context, state, child) =>
            MainShell(location: state.uri.path, child: child),
        routes: <RouteBase>[
          GoRoute(
            path: AppRoutes.home,
            builder: (context, state) => const HomeScreen(),
          ),
          GoRoute(
            path: AppRoutes.tasks,
            builder: (context, state) => ScheduleScreen(
              view: ScheduleView.fromQueryOrNull(
                state.uri.queryParameters[AppRoutes.viewQuery],
              ),
              categoryId: state.uri.queryParameters[AppRoutes.categoryQuery],
            ),
          ),
          GoRoute(
            path: AppRoutes.focus,
            builder: (context, state) => FocusScreen(
              taskId: state.uri.queryParameters[AppRoutes.focusTaskQuery],
            ),
          ),
          GoRoute(
            path: AppRoutes.notes,
            builder: (context, state) => const NotesScreen(),
          ),
        ],
      ),
      GoRoute(
        path: AppRoutes.split,
        builder: (context, state) {
          final Object? extra = state.extra;
          return SplitScreen(
            prefill: extra is SplitPrefill ? extra : const SplitPrefill(),
          );
        },
      ),
      GoRoute(
        path: AppRoutes.noteNew,
        builder: (context, state) =>
            NoteFormScreen(initialTaskId: state.uri.queryParameters['task']),
      ),
      GoRoute(
        path: AppRoutes.noteDetail,
        builder: (context, state) =>
            NoteDetailScreen(noteId: state.pathParameters['id'] ?? ''),
      ),
      GoRoute(
        path: AppRoutes.noteEdit,
        builder: (context, state) =>
            NoteFormScreen(noteId: state.pathParameters['id']),
      ),
      GoRoute(
        path: AppRoutes.attachment,
        builder: (context, state) => AttachmentViewerScreen(
          attachmentId: state.pathParameters['id'] ?? '',
        ),
      ),
      GoRoute(
        path: AppRoutes.taskDetail,
        builder: (context, state) =>
            TaskDetailScreen(taskId: state.pathParameters['id'] ?? ''),
      ),
    ],
  );
  ref.onDispose(() {
    router.dispose();
    sessionChanges.dispose();
  });
  return router;
});
