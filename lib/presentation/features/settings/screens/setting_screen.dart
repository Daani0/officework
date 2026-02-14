import 'package:doctor_app/core/widgets/logout_alert_dialog.dart';
import 'package:doctor_app/presentation/features/auth/screens/forgot_password_screen.dart';
import 'package:doctor_app/presentation/features/auth/screens/login_screen.dart';
import 'package:doctor_app/presentation/features/profile/screens/edit_profile_screen.dart';
import 'package:doctor_app/presentation/features/settings/widgets/setting_menu_header.dart';
import 'package:doctor_app/presentation/features/settings/widgets/setting_menu_item.dart';
import 'package:doctor_app/presentation/features/support/screens/support_screen.dart';
import 'package:flutter/material.dart';

class SettingScreen extends StatefulWidget {
  const SettingScreen({super.key});

  @override
  State<SettingScreen> createState() => _SettingScreenState();
}

class _SettingScreenState extends State<SettingScreen> {
  // BottomNavItem _currentItem = BottomNavItem.profile;

  // void _onNavItemSelected(BottomNavItem item) {
  //   setState(() {
  //     _currentItem = item;
  //   });

  //   // Navigation logic later
  // }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final double headerHeight = size.height * 0.34;

    return Scaffold(
      backgroundColor: Colors.white,
      body: Column(
        children: [
          // ===== HEADER =====
          SizedBox(
            height: headerHeight,
            child: Stack(
              children: [
                Container(
                  decoration: const BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        Color(0xFF3BC8B6),
                        Color.fromARGB(255, 33, 199, 185),
                      ],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                  ),
                ),
                const ProfileMenuHeader(),
              ],
            ),
          ),

          // ===== WHITE SHEET (WITH CURVE) =====
          Expanded(
            child: Transform.translate(
              offset: const Offset(0, -16),
              child: Container(
                padding: const EdgeInsets.all(16),
                decoration: const BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.vertical(
                    top: Radius.circular(24),
                  ),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    ProfileMenuItem(
                        title: 'Profile',
                        icon: Icons.person_outline,
                        showDivider: true,
                        onTap: () => Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => const ProfileScreen(),
                            ))),
                    ProfileMenuItem(
                      title: 'Reset Password',
                      icon: Icons.lock_outline,
                      showDivider: true,
                      onTap: () {
                        Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => const ForgotPasswordScreen(
                                email: '',
                              ),
                            ));
                      },
                    ),
                    ProfileMenuItem(
                      title: 'Help and Support',
                      icon: Icons.contact_phone,
                      showDivider: true,
                      onTap: () {
                        Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => const SupportScreen(),
                            ));
                      },
                    ),
                    ProfileMenuItem(
                      title: 'Logout',
                      icon: Icons.logout,
                      titleColor: Colors.red,
                      iconColor: Colors.red,
                      showDivider: false,
                      onTap: () {
                        showDialog(
                          context: context,
                          barrierDismissible: true,
                          builder: (_) => LogoutAlertDialog(
                            title: 'Confirm Logout',
                            message: 'Are you sure you want to log out?',
                            onConfirm: () {
                              Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) => const LoginScreen(),
                                  ));
                            },
                          ),
                        );

                        // todo -  add  the logic of  removing  the email id backend or  sharedpreference.
                      },
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
