// import 'package:doctor_app/presentation/routes/app_router.dart';
// import 'package:flutter/material.dart';

// import 'package:doctor_app/core/widgets/bottom_navbar.dart';
// import 'package:doctor_app/core/constants/dio_client.dart';

// import 'package:doctor_app/presentation/features/profile/screens/edit_profile_screen.dart';
// import 'package:go_router/go_router.dart';

// import '../../auth/service/auth_service.dart';
// import '../widgets/profile_menu_widgets/profile_menu_header.dart';
// import '../widgets/profile_menu_widgets/profile_menu_item.dart';

// class ProfileMenuScreen extends StatefulWidget {
//   const ProfileMenuScreen({super.key});

//   @override
//   State<ProfileMenuScreen> createState() => _ProfileMenuScreenState();
// }

// class _ProfileMenuScreenState extends State<ProfileMenuScreen> {
//   BottomNavItem _currentItem = BottomNavItem.profile;
//   late final AuthService _authService;

//   @override
//   void initState() {
//     super.initState();
//     _authService = AuthService(DioClient());
//   }

//   void _onNavItemSelected(BottomNavItem item) {
//     setState(() {
//       _currentItem = item;
//     });
//   }

//   // ================= LOGOUT FLOW =================

  // Future<void> _showLogoutDialog() async {
  //   showDialog(
  //     context: context,
  //     barrierDismissible: false,
  //     builder: (context) => AlertDialog(
  //       title: const Text('Logout'),
  //       content: const Text('Are you sure you want to logout?'),
  //       shape: RoundedRectangleBorder(
  //         borderRadius: BorderRadius.circular(12),
  //       ),
  //       actions: [
  //         TextButton(
  //           onPressed: () => Navigator.pop(context),
  //           child: const Text('Cancel'),
  //         ),
  //         ElevatedButton(
  //           style: ElevatedButton.styleFrom(
  //             backgroundColor: Colors.red,
  //           ),
  //           onPressed: () async {
  //             Navigator.pop(context);
  //             await _handleLogout();
  //           },
  //           child: const Text('Logout'),
  //         ),
  //       ],
  //     ),
  //   );
  // }

  // Future<void> _handleLogout() async {
  //   try {
  //     final success = await _authService.logout();

  //     if (!mounted) return;

  //     if (success) {
  //       context.go(AppRoutes.login);
  //     }
  //   } catch (e) {
  //     if (!mounted) return;
  //     ScaffoldMessenger.of(context).showSnackBar(
  //       const SnackBar(
  //         content: Text('Logout failed. Please try again.'),
  //       ),
  //     );
  //   }
  // }

//   @override
//   Widget build(BuildContext context) {
//     final size = MediaQuery.of(context).size;
//     final double headerHeight = size.height * 0.34;

//     return Scaffold(
//       backgroundColor: Colors.white,
//       // bottomNavigationBar: AppBottomNavBar(
//       //   currentItem: _currentItem,
//       //   onItemSelected: _onNavItemSelected,
//       // ),
//       body: Column(
//         children: [
//           SizedBox(
//             height: headerHeight,
//             child: Stack(
//               children: [
//                 Container(
//                   decoration: const BoxDecoration(
//                     gradient: LinearGradient(
//                       colors: [
//                         Color(0xFF3BC8B6),
//                         Color(0xFF21C7B9),
//                       ],
//                       begin: Alignment.topLeft,
//                       end: Alignment.bottomRight,
//                     ),
//                   ),
//                 ),
//                 const ProfileMenuHeader(),
//               ],
//             ),
//           ),

//           // ================= MENU SHEET =================
//           Expanded(
//             child: Transform.translate(
//               offset: const Offset(0, -16),
//               child: Container(
//                 padding: const EdgeInsets.all(16),
//                 decoration: const BoxDecoration(
//                   color: Colors.white,
//                   borderRadius: BorderRadius.vertical(
//                     top: Radius.circular(24),
//                   ),
//                 ),
//                 child: Column(
//                   children: [
//                     ProfileMenuItem(
//                       title: 'Profile',
//                       icon: Icons.person_outline,
//                       showDivider: true,
//                       onTap: () {
//                         Navigator.push(
//                           context,
//                           MaterialPageRoute(
//                             builder: (_) => const ProfileScreen(),
//                           ),
//                         );
//                       },
//                     ),
//                     ProfileMenuItem(
//                       title: 'Reset Password',
//                       icon: Icons.lock_outline,
//                       showDivider: true,
//                       onTap: () {
//                         // TODO: Navigate to Reset Password Screen
//                       },
//                     ),
//                     ProfileMenuItem(
//                       title: 'FAQs',
//                       icon: Icons.help_outline,
//                       showDivider: true,
//                       onTap: () {
//                         // TODO: Navigate to FAQs
//                       },
//                     ),
//                     ProfileMenuItem(
//                       title: 'Help and Support',
//                       icon: Icons.contact_phone,
//                       showDivider: true,
//                       onTap: () {
//                         // TODO: Navigate to Support
//                       },
//                     ),
//                     ProfileMenuItem(
//                       title: 'Logout',
//                       icon: Icons.logout,
//                       titleColor: Colors.red,
//                       iconColor: Colors.red,
//                       showDivider: false,
//                       onTap: _showLogoutDialog,
//                     ),
//                   ],
//                 ),
//               ),
//             ),
//           ),
//         ],
//       ),
//     );
//   }
// }
