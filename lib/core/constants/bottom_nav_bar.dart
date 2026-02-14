// lib/core/widgets/bottom_nav_bar.dart

import 'package:doctor_app/presentation/features/dashboard/screens/dashboard_screen.dart';
import 'package:doctor_app/presentation/features/patients/screens/patient_list_screen.dart';
import 'package:doctor_app/presentation/features/profile/screens/edit_profile_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';

import '../theme/app_theme.dart';
import '../widgets/skeleton_loader.dart';

/// 🔹 Bottom navigation index provider
final bottomNavIndexProvider = StateProvider<int>((ref) => 0);

class BottomNavBar extends ConsumerStatefulWidget {
  final int initialIndex;
  final int healthcareId;

  const BottomNavBar({
    super.key,
    this.initialIndex = 0,
    required this.healthcareId,
  });

  @override
  ConsumerState<BottomNavBar> createState() => _BottomNavBarState();
}

class _BottomNavBarState extends ConsumerState<BottomNavBar> {
  /// Tracks which tabs have been visited at least once.
  /// Un-visited tabs show a skeleton until the user first taps them
  /// (or the active tab loads in the background via IndexedStack).
  final Set<int> _initializedTabs = {};

  @override
  void initState() {
    super.initState();

    // Mark the starting tab as already initialised
    _initializedTabs.add(widget.initialIndex);

    Future.microtask(() {
      ref.read(bottomNavIndexProvider.notifier).state = widget.initialIndex;
    });
  }

  void _onTabTap(int index) {
    // Mark tab as visited so we never show its skeleton again
    setState(() => _initializedTabs.add(index));
    ref.read(bottomNavIndexProvider.notifier).state = index;
  }

  @override
  Widget build(BuildContext context) {
    final currentIndex = ref.watch(bottomNavIndexProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      body: IndexedStack(
        index: currentIndex,
        children: [
          // ── Tab 0: Dashboard ──────────────────────────────
          _initializedTabs.contains(0)
              ? const DashboardScreen()
              : _skeletonScaffold(const DashboardSkeletonLoader()),

          // ── Tab 1: Patients ───────────────────────────────
          _initializedTabs.contains(1)
              ? PatientListScreen(healthcareId: widget.healthcareId)
              : _skeletonScaffold(
                  const PatientListSkeletonLoader(),
                  appBar: AppBar(
                    title: const Text(
                      'My Patients',
                      style: TextStyle(
                        color: Colors.black,
                        fontWeight: FontWeight.w600,
                        fontSize: 20,
                      ),
                    ),
                    centerTitle: true,
                    backgroundColor: Colors.white,
                    elevation: 0,
                  ),
                ),

          // ── Tab 2: Profile ────────────────────────────────
          _initializedTabs.contains(2)
              ? const ProfileScreen()
              : _skeletonScaffold(
                  const ProfileScreenSkeletonLoader(),
                  appBar: AppBar(
                    title: Text("Profile", style: AppTextStyles.heading2),
                    centerTitle: true,
                    backgroundColor: AppColors.loginGreen,
                    elevation: 0,
                  ),
                ),
        ],
      ),
      bottomNavigationBar: _bottomNav(context, currentIndex),
    );
  }

  /// Wraps a skeleton in a Scaffold so it fills the screen correctly
  Widget _skeletonScaffold(Widget skeleton, {PreferredSizeWidget? appBar}) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: appBar,
      body: skeleton,
    );
  }

  // ================= BOTTOM NAV =================
  Widget _bottomNav(BuildContext context, int currentIndex) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.background,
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
            children: [
              _navItem(
                icon: Icons.dashboard_rounded,
                label: 'Dashboard',
                index: 0,
                currentIndex: currentIndex,
              ),
              _navItem(
                icon: Icons.people_rounded,
                label: 'Patients',
                index: 1,
                currentIndex: currentIndex,
              ),
              _navItem(
                icon: Icons.person,
                label: 'Profile',
                index: 2,
                currentIndex: currentIndex,
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ================= NAV ITEM =================
  Widget _navItem({
    required IconData icon,
    required String label,
    required int index,
    required int currentIndex,
  }) {
    final bool isSelected = currentIndex == index;

    return GestureDetector(
      onTap: () => _onTabTap(index),
      behavior: HitTestBehavior.opaque,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
        decoration: BoxDecoration(
          color: isSelected
              ? AppColors.greenbg.withOpacity(0.25)
              : Colors.transparent,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              size: 26,
              color: isSelected ? AppColors.loginGreen : AppColors.textHint,
            ),
            const SizedBox(height: 4),
            Text(
              label,
              style: AppTextStyles.bodySmall.copyWith(
                fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
                color: isSelected ? AppColors.loginGreen : AppColors.textHint,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
