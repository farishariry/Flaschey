import 'package:go_router/go_router.dart';
import '../screens/auth/splash_screen.dart';
import '../screens/auth/onboarding_screen.dart';
import '../screens/auth/login_screen.dart';
import '../screens/auth/register_screen.dart';
import '../screens/home/home_screen.dart';
import '../screens/trink/trink_camera_screen.dart';
import '../screens/profile/profile_screen.dart';
import '../screens/leaderboard/leaderboard_screen.dart';
import '../screens/memories/memories_screen.dart';
import '../screens/notifications/notifications_screen.dart';
import '../screens/dm/inbox_screen.dart';
import '../screens/dm/chat_screen.dart';
import '../widgets/main_shell.dart';

class AppRoutes {
  static const splash = '/';
  static const onboarding = '/onboarding';
  static const login = '/login';
  static const register = '/register';
  static const home = '/home';
  static const leaderboard = '/leaderboard';
  static const trinkCamera = '/trink';
  static const memories = '/memories';
  static const profile = '/profile';
  static const notifications = '/notifications';
  static const inbox = '/inbox';
  static const chat = '/chat';
}

final GoRouter appRouter = GoRouter(
  initialLocation: AppRoutes.splash,
  routes: [
    GoRoute(path: AppRoutes.splash, builder: (_, __) => const SplashScreen()),
    GoRoute(path: AppRoutes.onboarding, builder: (_, __) => const OnboardingScreen()),
    GoRoute(path: AppRoutes.login, builder: (_, __) => const LoginScreen()),
    GoRoute(path: AppRoutes.register, builder: (_, __) => const RegisterScreen()),

    GoRoute(path: AppRoutes.trinkCamera, builder: (_, __) => const TrinkCameraScreen()),

    ShellRoute(
      builder: (context, state, child) => MainShell(child: child),
      routes: [
        GoRoute(path: AppRoutes.home, builder: (_, __) => const HomeScreen()),
        GoRoute(path: AppRoutes.leaderboard, builder: (_, __) => const LeaderboardScreen()),
        GoRoute(path: AppRoutes.memories, builder: (_, __) => const MemoriesScreen()),
        GoRoute(path: AppRoutes.profile, builder: (_, __) => const ProfileScreen()),
        GoRoute(path: AppRoutes.notifications, builder: (_, __) => const NotificationsScreen()),
        GoRoute(path: AppRoutes.inbox, builder: (_, __) => const InboxScreen()),
        GoRoute(
          path: AppRoutes.chat,
          builder: (context, state) {
            final extra = state.extra as Map<String, dynamic>? ?? {};
            return ChatScreen(
              conversationId: extra['conversationId'] as int? ?? 0,
              name: extra['name'] as String? ?? 'User',
              username: extra['username'] as String? ?? '',
              avatarUrl: extra['avatarUrl'] as String?,
            );
          },
        ),
      ],
    ),
  ],
);
