import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../rbac/rbac_service.dart';
import '../../core/models/user_model.dart';
import '../../features/auth/providers/user_provider.dart';
import '../../features/auth/presentation/screens/splash_screen.dart';
import '../../features/auth/presentation/screens/welcome_screen.dart';
import '../../features/auth/presentation/screens/login_screen.dart';
import '../../features/auth/presentation/screens/register_screen.dart';
import '../../features/auth/presentation/screens/email_verification_screen.dart';
import '../../features/auth/presentation/screens/role_selection_screen.dart';
import '../../features/blood_requests/presentation/screens/blood_requests_screen.dart';
import '../../features/blood_requests/presentation/screens/blood_request_detail_screen.dart';
import '../../features/blood_requests/presentation/screens/post_blood_request_screen.dart';
import '../../features/dashboard/admin/screens/admin_dashboard_screen.dart';
import '../../features/dashboard/donor/screens/donor_dashboard_screen.dart';
import '../../features/dashboard/receiver/screens/receiver_dashboard_screen.dart';
import '../../features/dashboard/verifier/screens/verifier_dashboard_screen.dart';
import '../../features/notifications/presentation/screens/notifications_screen.dart';
import '../../features/profile/presentation/screens/profile_screen.dart';
import '../../features/profile/presentation/screens/edit_profile_screen.dart';
import '../../features/verification/presentation/screens/verification_upload_screen.dart';
import '../../features/verification/presentation/screens/verification_pending_screen.dart';
import '../../features/verification/presentation/screens/verification_review_screen.dart';
import '../../features/donation_history/presentation/screens/donation_history_screen.dart';
import '../../features/leaderboard/presentation/screens/leaderboard_screen.dart';
import '../../features/help/presentation/screens/help_screen.dart';
import '../../features/analytics/presentation/screens/analytics_dashboard_screen.dart';
import '../../features/map/presentation/screens/nearby_requests_map_screen.dart';
import '../../shared/widgets/main_scaffold.dart';
import 'app_routes.dart';

final GlobalKey<NavigatorState> _rootNavigatorKey = GlobalKey<NavigatorState>();
final GlobalKey<NavigatorState> _shellNavigatorKey = GlobalKey<NavigatorState>();

GoRouter createRouter() {
  return GoRouter(
    navigatorKey: _rootNavigatorKey,
    initialLocation: AppRoutes.splash,
    redirect: (context, state) {
      final user = Supabase.instance.client.auth.currentUser;
      final isLoggingIn = state.matchedLocation == AppRoutes.login || 
                          state.matchedLocation == AppRoutes.register ||
                          state.matchedLocation == AppRoutes.welcome ||
                          state.matchedLocation == AppRoutes.splash;

      if (user == null) {
        return isLoggingIn ? null : AppRoutes.welcome;
      }

      final isEmailVerified = user.emailConfirmedAt != null;

      // If user is logged in but not verified
      if (!isEmailVerified && state.matchedLocation != AppRoutes.emailVerification) {
        return AppRoutes.emailVerification;
      }

      // If user is logged in and verified, but on auth screens, send them to splash
      if (isEmailVerified && isLoggingIn && state.matchedLocation != AppRoutes.splash) {
        return AppRoutes.splash;
      }

      return null;
    },
    routes: [
      GoRoute(
        path: AppRoutes.splash,
        builder: (context, state) => const SplashScreen(),
      ),
      GoRoute(
        path: AppRoutes.welcome,
        builder: (context, state) => const WelcomeScreen(),
      ),
      GoRoute(
        path: AppRoutes.login,
        builder: (context, state) => const LoginScreen(),
      ),
      GoRoute(
        path: AppRoutes.register,
        builder: (context, state) => const RegisterScreen(),
      ),
      GoRoute(
        path: AppRoutes.emailVerification,
        builder: (context, state) => const EmailVerificationScreen(),
      ),
      GoRoute(
        path: AppRoutes.roleSelection,
        builder: (context, state) => const RoleSelectionScreen(),
      ),
      GoRoute(
        path: AppRoutes.verificationUpload,
        builder: (context, state) => const VerificationUploadScreen(),
      ),
      GoRoute(
        path: AppRoutes.verificationPending,
        builder: (context, state) => const VerificationPendingScreen(),
      ),
      GoRoute(
        path: '/verification-review/:uid',
        builder: (context, state) {
          final uid = state.pathParameters['uid'] ?? '';
          return VerificationReviewScreen(uid: uid);
        },
      ),
      ShellRoute(
        navigatorKey: _shellNavigatorKey,
        builder: (context, state, child) {
          return _ShellScaffold(child: child);
        },
        routes: [
          GoRoute(
            path: AppRoutes.donorDashboard,
            builder: (context, state) => const DonorDashboardScreen(),
          ),
          GoRoute(
            path: AppRoutes.receiverDashboard,
            builder: (context, state) => const ReceiverDashboardScreen(),
          ),
          GoRoute(
            path: AppRoutes.adminDashboard,
            builder: (context, state) => const AdminDashboardScreen(),
          ),
          GoRoute(
            path: AppRoutes.verifierDashboard,
            builder: (context, state) => const VerifierDashboardScreen(),
          ),
          GoRoute(
            path: AppRoutes.bloodRequests,
            builder: (context, state) => const BloodRequestsScreen(),
          ),
          GoRoute(
            path: '/blood-request/:id',
            builder: (context, state) {
              final id = state.pathParameters['id'] ?? '';
              return BloodRequestDetailScreen(requestId: id);
            },
          ),
          GoRoute(
            path: AppRoutes.postRequest,
            builder: (context, state) => const PostBloodRequestScreen(),
          ),
          GoRoute(
            path: AppRoutes.notifications,
            builder: (context, state) => const NotificationsScreen(),
          ),
          GoRoute(
            path: AppRoutes.profile,
            builder: (context, state) => const ProfileScreen(),
          ),
          GoRoute(
            path: AppRoutes.editProfile,
            builder: (context, state) => const EditProfileScreen(),
          ),
          GoRoute(
            path: AppRoutes.donationHistory,
            builder: (context, state) => const DonationHistoryScreen(),
          ),
          GoRoute(
            path: AppRoutes.leaderboard,
            builder: (context, state) => const LeaderboardScreen(),
          ),
          GoRoute(
            path: AppRoutes.help,
            builder: (context, state) => const HelpScreen(),
          ),
          GoRoute(
            path: AppRoutes.analytics,
            builder: (context, state) => const AnalyticsDashboardScreen(),
          ),
          GoRoute(
            path: AppRoutes.nearbyMap,
            builder: (context, state) => const NearbyRequestsMapScreen(),
          ),
        ],
      ),
    ],
  );
}

class _ShellScaffold extends ConsumerStatefulWidget {
  final Widget child;

  const _ShellScaffold({required this.child});

  @override
  ConsumerState<_ShellScaffold> createState() => _ShellScaffoldState();
}

class _ShellScaffoldState extends ConsumerState<_ShellScaffold> {
  int _currentIndex = 0;

  void _onNavTap(int index) {
    setState(() {
      _currentIndex = index;
    });

    final uid = ref.read(currentUserIdProvider);
    if (uid == null) {
      context.go(AppRoutes.login);
      return;
    }

    final userAsync = ref.read(userNotifierProvider(uid));
    final role = userAsync.valueOrNull?.role ?? AppRole.donor;

    switch (index) {
      case 0:
        context.go(RbacService.getHomeRoute(role));
        break;
      case 1:
        context.go(AppRoutes.bloodRequests);
        break;
      case 2:
        context.go(AppRoutes.notifications);
        break;
      case 3:
        context.go(AppRoutes.profile);
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    return MainScaffold(
      currentIndex: _currentIndex,
      onNavTap: _onNavTap,
      child: widget.child,
    );
  }
}
