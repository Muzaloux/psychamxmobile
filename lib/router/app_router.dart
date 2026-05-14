import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../screens/auth/login_screen.dart';
import '../screens/auth/forgot_password_screen.dart';
import '../screens/auth/reset_password_screen.dart';
import '../screens/auth/signup_screen.dart';
import '../screens/booking/booking_confirmation_screen.dart';
import '../screens/booking/booking_screen.dart';
import '../screens/chat/ai_chat_screen.dart';
import '../screens/community/community_screen.dart';
import '../screens/dashboard/user_dashboard_screen.dart';
import '../screens/feed/article_detail_screen.dart';
import '../screens/feed/feed_screen.dart';
import '../screens/mood/mood_tracker_screen.dart';
import '../screens/onboarding/onboarding_screen.dart';
import '../screens/role/mobile_access_blocked_screen.dart';
import '../screens/professionals/professional_profile_screen.dart';
import '../screens/professionals/professionals_screen.dart';
import '../screens/role/role_select_screen.dart';
import '../screens/profile/profile_screen.dart';
import '../screens/sessions/my_sessions_screen.dart';
import '../screens/splash/splash_screen.dart';
import '../widgets/bottom_nav_shell.dart';
import '../providers/auth_provider.dart';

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
    GoRoute(
        path: '/onboarding',
        builder: (context, state) => const OnboardingScreen()),
    GoRoute(
      path: '/login',
      redirect: (context, state) => '/auth/user/login',
    ),
    GoRoute(
      path: '/signup',
      redirect: (context, state) => '/auth/user/signup',
    ),
    GoRoute(
      path: '/auth/user/login',
      builder: (context, state) => const LoginScreen(role: UserRole.user),
    ),
    GoRoute(
      path: '/auth/user/signup',
      builder: (context, state) => const SignupScreen(role: UserRole.user),
    ),
    GoRoute(
      path: '/forgot-password',
      builder: (context, state) => const ForgotPasswordScreen(),
    ),
    GoRoute(
      path: '/reset-password',
      builder: (context, state) => const ResetPasswordScreen(),
    ),
    GoRoute(
      path: '/auth/professional/login',
      builder: (context, state) =>
          const MobileAccessBlockedScreen(role: UserRole.professional),
    ),
    GoRoute(
      path: '/auth/professional/signup',
      builder: (context, state) =>
          const MobileAccessBlockedScreen(role: UserRole.professional),
    ),
    GoRoute(
      path: '/mobile-blocked/admin',
      builder: (context, state) =>
          const MobileAccessBlockedScreen(role: UserRole.admin),
    ),
    GoRoute(
        path: '/role', builder: (context, state) => const RoleSelectScreen()),
    StatefulShellRoute.indexedStack(
      builder: (context, state, navigationShell) =>
          BottomNavShell(navigationShell: navigationShell),
      branches: [
        StatefulShellBranch(
          navigatorKey: _shellNavigatorHomeKey,
          routes: [
            GoRoute(
              path: '/home',
              builder: (context, state) => const UserDashboardScreen(),
              routes: [
                GoRoute(
                    path: 'mood',
                    builder: (context, state) => const MoodTrackerScreen()),
                GoRoute(
                    path: 'community',
                    builder: (context, state) => const CommunityScreen()),
              ],
            ),
          ],
        ),
        StatefulShellBranch(
          navigatorKey: _shellNavigatorChatKey,
          routes: [
            GoRoute(
                path: '/community',
                builder: (context, state) => const CommunityScreen())
          ],
        ),
        StatefulShellBranch(
          navigatorKey: _shellNavigatorFeedKey,
          routes: [
            GoRoute(
              path: '/feed',
              builder: (context, state) => const FeedScreen(),
              routes: [
                GoRoute(
                  path: 'articles/:id',
                  pageBuilder: (context, state) => _softPage(
                    state,
                    ArticleDetailScreen(id: state.pathParameters['id']!),
                  ),
                ),
              ],
            ),
          ],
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
                  pageBuilder: (context, state) => _softPage(
                    state,
                    ProfessionalProfileScreen(id: state.pathParameters['id']!),
                  ),
                  routes: [
                    GoRoute(
                      path: 'book',
                      parentNavigatorKey: _rootNavigatorKey,
                      pageBuilder: (context, state) => _softPage(
                        state,
                        BookingScreen(id: state.pathParameters['id']!),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ],
        ),
        StatefulShellBranch(
          navigatorKey: _shellNavigatorSessionsKey,
          routes: [
            GoRoute(
                path: '/sessions',
                builder: (context, state) => const MySessionsScreen())
          ],
        ),
      ],
    ),
    GoRoute(
      path: '/profile',
      parentNavigatorKey: _rootNavigatorKey,
      pageBuilder: (context, state) => _softPage(state, const ProfileScreen()),
    ),
    GoRoute(
      path: '/chat',
      parentNavigatorKey: _rootNavigatorKey,
      pageBuilder: (context, state) => _softPage(state, const AiChatScreen()),
    ),
    GoRoute(
      path: '/booking-confirmation',
      parentNavigatorKey: _rootNavigatorKey,
      pageBuilder: (context, state) =>
          _softPage(state, const BookingConfirmationScreen()),
    ),
    GoRoute(
      path: '/admin/community-moderation',
      parentNavigatorKey: _rootNavigatorKey,
      pageBuilder: (context, state) => _softPage(
        state,
        const MobileAccessBlockedScreen(role: UserRole.admin),
      ),
    ),
  ],
);

CustomTransitionPage<void> _softPage(GoRouterState state, Widget child) {
  return CustomTransitionPage<void>(
    key: state.pageKey,
    transitionDuration: const Duration(milliseconds: 360),
    reverseTransitionDuration: const Duration(milliseconds: 260),
    child: child,
    transitionsBuilder: (context, animation, secondaryAnimation, child) {
      final curved = CurvedAnimation(
        parent: animation,
        curve: Curves.easeOutCubic,
        reverseCurve: Curves.easeInCubic,
      );
      return FadeTransition(
        opacity: curved,
        child: SlideTransition(
          position: Tween<Offset>(
            begin: const Offset(0, 0.035),
            end: Offset.zero,
          ).animate(curved),
          child: ScaleTransition(
            scale: Tween<double>(begin: 0.992, end: 1).animate(curved),
            child: child,
          ),
        ),
      );
    },
  );
}
