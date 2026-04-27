import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../screens/auth/login_screen.dart';
import '../screens/auth/signup_screen.dart';
import '../screens/booking/booking_confirmation_screen.dart';
import '../screens/booking/booking_screen.dart';
import '../screens/chat/ai_chat_screen.dart';
import '../screens/community/admin_moderation_screen.dart';
import '../screens/community/community_screen.dart';
import '../screens/dashboard/user_dashboard_screen.dart';
import '../screens/feed/feed_screen.dart';
import '../screens/mood/mood_tracker_screen.dart';
import '../screens/onboarding/onboarding_screen.dart';
import '../screens/professionals/professional_profile_screen.dart';
import '../screens/professionals/professionals_screen.dart';
import '../screens/role/role_select_screen.dart';
import '../screens/sessions/my_sessions_screen.dart';
import '../screens/splash/splash_screen.dart';
import '../widgets/bottom_nav_shell.dart';

final _rootNavigatorKey = GlobalKey<NavigatorState>();
final _shellNavigatorHomeKey = GlobalKey<NavigatorState>();
final _shellNavigatorChatKey = GlobalKey<NavigatorState>();
final _shellNavigatorFeedKey = GlobalKey<NavigatorState>();
final _shellNavigatorProsKey = GlobalKey<NavigatorState>();
final _shellNavigatorSessionsKey = GlobalKey<NavigatorState>();

final appRouter = GoRouter(
  navigatorKey: _rootNavigatorKey,
  initialLocation: '/splash',
  routes: [
    GoRoute(path: '/splash', builder: (context, state) => const SplashScreen()),
    GoRoute(path: '/onboarding', builder: (context, state) => const OnboardingScreen()),
    GoRoute(path: '/login', builder: (context, state) => const LoginScreen()),
    GoRoute(path: '/signup', builder: (context, state) => const SignupScreen()),
    GoRoute(path: '/role', builder: (context, state) => const RoleSelectScreen()),
    StatefulShellRoute.indexedStack(
      builder: (context, state, navigationShell) => BottomNavShell(navigationShell: navigationShell),
      branches: [
        StatefulShellBranch(
          navigatorKey: _shellNavigatorHomeKey,
          routes: [
            GoRoute(
              path: '/home',
              builder: (context, state) => const UserDashboardScreen(),
              routes: [
                GoRoute(path: 'mood', builder: (context, state) => const MoodTrackerScreen()),
                GoRoute(path: 'community', builder: (context, state) => const CommunityScreen()),
              ],
            ),
          ],
        ),
        StatefulShellBranch(
          navigatorKey: _shellNavigatorChatKey,
          routes: [GoRoute(path: '/chat', builder: (context, state) => const AiChatScreen())],
        ),
        StatefulShellBranch(
          navigatorKey: _shellNavigatorFeedKey,
          routes: [GoRoute(path: '/feed', builder: (context, state) => const FeedScreen())],
        ),
        StatefulShellBranch(
          navigatorKey: _shellNavigatorProsKey,
          routes: [
            GoRoute(
              path: '/professionals',
              builder: (context, state) => const ProfessionalsScreen(),
              routes: [
                GoRoute(
                  path: ':id',
                  builder: (context, state) => ProfessionalProfileScreen(id: state.pathParameters['id']!),
                  routes: [
                    GoRoute(
                      path: 'book',
                      parentNavigatorKey: _rootNavigatorKey,
                      builder: (context, state) => BookingScreen(id: state.pathParameters['id']!),
                    ),
                  ],
                ),
              ],
            ),
          ],
        ),
        StatefulShellBranch(
          navigatorKey: _shellNavigatorSessionsKey,
          routes: [GoRoute(path: '/sessions', builder: (context, state) => const MySessionsScreen())],
        ),
      ],
    ),
    GoRoute(
      path: '/booking-confirmation',
      parentNavigatorKey: _rootNavigatorKey,
      builder: (context, state) => const BookingConfirmationScreen(),
    ),
    GoRoute(
      path: '/admin/community-moderation',
      parentNavigatorKey: _rootNavigatorKey,
      builder: (context, state) => const AdminModerationScreen(),
    ),
  ],
);
