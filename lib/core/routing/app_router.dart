// import 'package:doctor_app/core/constants/bottom_nav_bar.dart';
// import 'package:doctor_app/presentation/features/dashboard/screens/dashboard_screen.dart';
// import 'package:doctor_app/presentation/routes/app_router.dart';
// import 'package:flutter/material.dart';
// import 'package:go_router/go_router.dart';
// import '../../presentation/features/profile/models/user_profile_model.dart';
// import 'route_names.dart';

// // Import your screens
// import '../../../presentation/features/splash/screens/splash_screen.dart';
// import '../../../presentation/features/auth/screens/login_screen.dart';
// // import '../../../presentation/features/dashboard/screens/dashboard_screen.dart';
// import '../../presentation/features/profile/screens/edit_profile_screen.dart';

// class AppRouter {
//   static final GoRouter router = GoRouter(
//     initialLocation: RouteNames.splash,
//     routes: [
//       GoRoute(
//         path: RouteNames.splash,
//         pageBuilder: (context, state) {
//           return const MaterialPage(
//             child: SplashScreen(),
//           );
//         },
//       ),
//       GoRoute(
//         path: RouteNames.login,
//         pageBuilder: (context, state) {
//           return const MaterialPage(
//             child: LoginScreen(),
//           );
//         },
//       ),
//       GoRoute(
//         path: RouteNames.dashboard,
//         pageBuilder: (context, state) {
//           return const MaterialPage(
//             child: DashboardScreen(),
//           );
//         },
//       ),
//       GoRoute(
//         path: AppRoutes.editProfile,
//         pageBuilder: (context, state) {
//           final user = state.extra as UserProfileModel; // cast to correct type
//           return MaterialPage(
//             child: EditProfileScreen(user: user),
//           );
//         },
//       ),
//       GoRoute(
//         path: RouteNames.profile,
//         pageBuilder: (context, state) {
//           return const MaterialPage(
//             child: ProfileScreen(),
//           );
//         },
//       ),
//     ],
//   );
// }
