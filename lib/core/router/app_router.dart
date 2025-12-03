import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../providers/providers.dart';
import '../../features/auth/presentation/screens/onboarding_screen.dart';
import '../../features/auth/presentation/screens/sign_in_screen.dart';
import '../../features/auth/presentation/screens/sign_up_screen.dart';
import '../../features/auth/presentation/screens/forgot_password_screen.dart';
import '../../features/home/presentation/screens/home_screen.dart';
import '../../features/explore/presentation/screens/explore_screen.dart';
import '../../features/courses/presentation/screens/course_detail_screen.dart';
import '../../features/courses/presentation/screens/course_player_screen.dart';
import '../../features/my_courses/presentation/screens/my_courses_screen.dart';
import '../../features/quiz/presentation/screens/quiz_screen.dart';
import '../../features/quiz/presentation/screens/quiz_result_screen.dart';
import '../../features/profile/presentation/screens/profile_screen.dart';
import '../../features/main/presentation/screens/main_shell.dart';
import '../../features/auth/presentation/screens/non_student_screen.dart';

/// Route paths
class AppRoutes {
  static const String onboarding = '/onboarding';
  static const String signIn = '/auth/sign-in';
  static const String signUp = '/auth/sign-up';
  static const String forgotPassword = '/auth/forgot-password';
  static const String home = '/home';
  static const String explore = '/explore';
  static const String courses = '/courses';
  static const String myCourses = '/my-courses';
  static const String profile = '/profile';
  static const String nonStudent = '/non-student';
  
  // Path templates for GoRouter
  static const String _courseDetail = '/courses/:courseId';
  static const String _coursePlayer = '/courses/:courseId/player';
  static const String _quiz = '/quiz/:quizId';
  static const String _quizResult = '/quiz/:quizId/result';

  // Helper methods for dynamic routes
  static String courseDetail(String courseId) => '/courses/$courseId';
  static String coursePlayer(String courseId, {String? moduleId}) {
    final base = '/courses/$courseId/player';
    if (moduleId != null) {
      return '$base?moduleId=$moduleId';
    }
    return base;
  }
  static String quiz(String quizId) => '/quiz/$quizId';
  static String quizResult(String quizId) => '/quiz/$quizId/result';
}

/// Shell route keys
final _rootNavigatorKey = GlobalKey<NavigatorState>();
final _shellNavigatorKey = GlobalKey<NavigatorState>();

/// Router provider
final routerProvider = Provider<GoRouter>((ref) {
  final authState = ref.watch(authStateProvider);
  final userProfile = ref.watch(userProfileStreamProvider);

  return GoRouter(
    navigatorKey: _rootNavigatorKey,
    initialLocation: AppRoutes.home,
    debugLogDiagnostics: true,
    redirect: (context, state) {
      final isLoggedIn = authState.when(
        data: (user) => user != null,
        loading: () => null,
        error: (_, __) => false,
      );

      // Still loading auth state
      if (isLoggedIn == null) {
        return null;
      }

      final isOnAuthPage = state.matchedLocation.startsWith('/auth') ||
          state.matchedLocation == AppRoutes.onboarding;
      final isOnNonStudentPage = state.matchedLocation == AppRoutes.nonStudent;

      // Not logged in
      if (!isLoggedIn) {
        if (isOnAuthPage || state.matchedLocation == AppRoutes.onboarding) {
          return null;
        }
        return AppRoutes.onboarding;
      }

      // Logged in - check if student
      final isStudent = userProfile.when(
        data: (profile) => profile?.isStudent ?? true,
        loading: () => true, // Assume student while loading
        error: (_, __) => true,
      );

      if (!isStudent && !isOnNonStudentPage) {
        return AppRoutes.nonStudent;
      }

      if (isStudent && isOnNonStudentPage) {
        return AppRoutes.home;
      }

      // Logged in as student, trying to access auth pages
      if (isOnAuthPage || state.matchedLocation == AppRoutes.onboarding) {
        return AppRoutes.home;
      }

      return null;
    },
    routes: [
      // Onboarding
      GoRoute(
        path: AppRoutes.onboarding,
        builder: (context, state) => const OnboardingScreen(),
      ),

      // Auth routes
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

      // Non-student page
      GoRoute(
        path: AppRoutes.nonStudent,
        builder: (context, state) => const NonStudentScreen(),
      ),

      // Main shell with bottom navigation
      ShellRoute(
        navigatorKey: _shellNavigatorKey,
        builder: (context, state, child) => MainShell(child: child),
        routes: [
          GoRoute(
            path: AppRoutes.home,
            pageBuilder: (context, state) => NoTransitionPage(
              key: state.pageKey,
              child: const HomeScreen(),
            ),
          ),
          GoRoute(
            path: AppRoutes.explore,
            pageBuilder: (context, state) => NoTransitionPage(
              key: state.pageKey,
              child: const ExploreScreen(),
            ),
          ),
          GoRoute(
            path: AppRoutes.myCourses,
            pageBuilder: (context, state) => NoTransitionPage(
              key: state.pageKey,
              child: const MyCoursesScreen(),
            ),
          ),
          GoRoute(
            path: AppRoutes.profile,
            pageBuilder: (context, state) => NoTransitionPage(
              key: state.pageKey,
              child: const ProfileScreen(),
            ),
          ),
        ],
      ),

      // Course routes (outside shell)
      GoRoute(
        path: AppRoutes._courseDetail,
        builder: (context, state) {
          final courseId = state.pathParameters['courseId']!;
          return CourseDetailScreen(courseId: courseId);
        },
      ),
      GoRoute(
        path: AppRoutes._coursePlayer,
        builder: (context, state) {
          final courseId = state.pathParameters['courseId']!;
          final moduleId = state.uri.queryParameters['moduleId'];
          return CoursePlayerScreen(courseId: courseId, initialModuleId: moduleId);
        },
      ),

      // Quiz routes
      GoRoute(
        path: AppRoutes._quiz,
        builder: (context, state) {
          final quizId = state.pathParameters['quizId']!;
          return QuizScreen(quizId: quizId);
        },
      ),
      GoRoute(
        path: AppRoutes._quizResult,
        builder: (context, state) {
          final quizId = state.pathParameters['quizId']!;
          return QuizResultScreen(quizId: quizId);
        },
      ),
    ],
    errorBuilder: (context, state) => Scaffold(
      body: Center(
        child: Text('Page not found: ${state.uri.path}'),
      ),
    ),
  );
});
