// lib/presentation/router/app_router.dart

import 'package:doctor_app/core/widgets/skeleton_loader.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/constants/bottom_nav_bar.dart';
import '../features/auth/model/auth_model.dart';
import '../features/auth/screens/forgot_password_screen.dart';
import '../features/auth/screens/login_screen.dart';
import '../features/auth/screens/signup_screen.dart';
import '../features/auth/screens/signup_verification_screen.dart';
import '../features/patients/screens/patient_list_screen.dart';
import '../features/profile/screens/document_verification_screen.dart';
import '../features/profile/screens/edit_profile_screen.dart';
import '../features/profile/provider/profile_notifier.dart';
import '../features/splash/screens/splash_screen.dart';
import '../features/support/screens/support_screen.dart';
import '../features/auth/service/auth_provider.dart';

class AppRoutes {
  static const splash = '/';
  static const login = '/login';
  static const signup = '/signup';
  static const forgotPassword = '/forgot-password';
  static const otpScreen = '/otp';
  static const patientDetail = '/patient-detail';
  static const home = '/home';
  static const support = '/support';
  static const docVerify = '/doc-verify';
  static const editProfile = '/edit-profile';
  static const patientList = '/patient-list';
}

final routerProvider = Provider<GoRouter>((ref) {
  final notifier = RouterNotifier(ref);

  return GoRouter(
    initialLocation: AppRoutes.splash,
    refreshListenable: notifier,
    redirect: (context, state) {
      final auth = notifier.authState;
      final isLoggedIn = auth.isAuthenticated && auth.user?.id != null;
      final location = state.matchedLocation;

      if (location == AppRoutes.splash) return null;
      if (!auth.isInitialized) return AppRoutes.splash;

      const authRoutes = [
        AppRoutes.login,
        AppRoutes.signup,
        AppRoutes.forgotPassword,
        AppRoutes.otpScreen,
      ];

      if (!isLoggedIn && !authRoutes.contains(location)) return AppRoutes.login;
      if (isLoggedIn && authRoutes.contains(location)) return AppRoutes.home;

      return null;
    },
    routes: [
      GoRoute(
        path: AppRoutes.splash,
        builder: (_, __) => const SplashScreen(),
      ),
      GoRoute(
        path: AppRoutes.login,
        builder: (_, __) => const LoginScreen(),
      ),
      GoRoute(
        path: AppRoutes.signup,
        builder: (_, __) => const SignUpScreen(),
      ),
      GoRoute(
        path: AppRoutes.forgotPassword,
        builder: (context, state) {
          final email = state.extra as String?;
          return ForgotPasswordScreen(email: email);
        },
      ),
      GoRoute(
        path: AppRoutes.otpScreen,
        builder: (context, state) {
          final extra = state.extra as Map<String, dynamic>? ?? {};
          return SignupVerificationScreen(
            email: extra['email'] ?? '',
            fullName: extra['fullName'] ?? '',
            phone: extra['phone'] ?? '',
          );
        },
      ),

      // ── 🏠 Home shell ──────────────────────────────────────
      GoRoute(
        path: AppRoutes.home,
        builder: (context, state) {
          final initialIndex = state.extra as int? ?? 0;

          return Consumer(
            builder: (context, ref, _) {
              final profileAsync = ref.watch(profileProvider);

              return profileAsync.when(
                // ✅ Full skeleton shell — no more bare CircularProgressIndicator
                loading: () => _HomeLoadingSkeleton(initialIndex: initialIndex),

                error: (e, _) => Scaffold(
                  body: Center(child: Text('Profile error: $e')),
                ),

                data: (profile) {
                  final healthcareId = profile.healthcareProfessionalsId ??
                      profile.user?.id ??
                      1;
                  return BottomNavBar(
                    initialIndex: initialIndex,
                    healthcareId: healthcareId,
                  );
                },
              );
            },
          );
        },
      ),

      GoRoute(
        path: AppRoutes.support,
        builder: (_, __) => const SupportScreen(),
      ),
      GoRoute(
        path: AppRoutes.docVerify,
        builder: (_, __) => const DocumentVerificationScreen(),
      ),
      GoRoute(
        path: AppRoutes.editProfile,
        builder: (_, __) => const EditProfileScreen(),
      ),
      GoRoute(
        path: AppRoutes.patientList,
        builder: (context, state) {
          final healthcareId = state.extra as int;
          return PatientListScreen(healthcareId: healthcareId);
        },
      ),
    ],
  );
});

// ─────────────────────────────────────────────────────────────
// _HomeLoadingSkeleton
//
// Shown while profileProvider resolves on the /home route.
// Full Scaffold + real BottomNav chrome so layout is identical
// to BottomNavBar — zero flash when the real shell mounts.
// ─────────────────────────────────────────────────────────────
class _HomeLoadingSkeleton extends StatelessWidget {
  final int initialIndex;
  const _HomeLoadingSkeleton({required this.initialIndex});

  @override
  Widget build(BuildContext context) {
    // Body skeleton that matches the requested starting tab
    final Widget body = switch (initialIndex) {
      1 => const PatientListSkeletonLoader(),
      2 => const ProfileScreenSkeletonLoader(),
      _ => const DashboardSkeletonLoader(), // tab 0 (default)
    };

    // AppBar that matches the real tab (Dashboard has none)
    final PreferredSizeWidget? appBar = switch (initialIndex) {
      1 => AppBar(
          centerTitle: true,
          backgroundColor: Colors.white,
          elevation: 0,
          title: const Text(
            'My Patients',
            style: TextStyle(
              color: Colors.black,
              fontWeight: FontWeight.w600,
              fontSize: 20,
            ),
          ),
          actions: [
            // Matches the real AppBar's refresh icon (inert during load)
            const Icon(Icons.refresh, color: Colors.black),
            const SizedBox(width: 8),
          ],
        ),
      2 => AppBar(
          centerTitle: true,
          backgroundColor: const Color(0xff199A8E),
          elevation: 0,
          title: const Text(
            'Profile',
            style: TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.w600,
              fontSize: 20,
            ),
          ),
        ),
      _ => null,
    };

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: appBar,
      body: body,
      bottomNavigationBar: _FakeBottomNav(selectedIndex: initialIndex),
    );
  }
}

// ─────────────────────────────────────────────────────────────
// _FakeBottomNav
//
// Pixel-identical to the real BottomNavBar nav bar but inert
// (no tap handlers) — only rendered during the loading phase.
// ─────────────────────────────────────────────────────────────
class _FakeBottomNav extends StatelessWidget {
  final int selectedIndex;
  const _FakeBottomNav({required this.selectedIndex});

  static const _items = [
    (Icons.dashboard_rounded, 'Dashboard'),
    (Icons.people_rounded, 'Patients'),
    (Icons.person, 'Profile'),
  ];

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.06),
            blurRadius: 12,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: List.generate(_items.length, (i) {
              final isSelected = i == selectedIndex;
              return AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 10,
                ),
                decoration: BoxDecoration(
                  color: isSelected
                      ? const Color(0xffE8F5F3).withOpacity(0.25)
                      : Colors.transparent,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      _items[i].$1,
                      size: 26,
                      color: isSelected ? const Color(0xff199A8E) : Colors.grey,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      _items[i].$2,
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight:
                            isSelected ? FontWeight.w600 : FontWeight.w400,
                        color:
                            isSelected ? const Color(0xff199A8E) : Colors.grey,
                      ),
                    ),
                  ],
                ),
              );
            }),
          ),
        ),
      ),
    );
  }
}

class RouterNotifier extends ChangeNotifier {
  final Ref _ref;

  RouterNotifier(this._ref) {
    _ref.listen<AuthState>(
      authProvider,
      (_, __) => notifyListeners(),
    );
  }

  AuthState get authState => _ref.read(authProvider);
}
