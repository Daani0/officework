// FIXED dashboard_screen.dart

import 'package:doctor_app/core/widgets/skeleton_loader.dart';
import 'package:doctor_app/presentation/features/dashboard/widgets/availability_card.dart';
import 'package:doctor_app/presentation/features/dashboard/widgets/complete_profile_card.dart';
import 'package:doctor_app/presentation/features/dashboard/widgets/free_plan_card.dart';
import 'package:doctor_app/presentation/features/dashboard/widgets/patientdashboard_list.dart';
import 'package:doctor_app/presentation/features/dashboard/widgets/quick_stats_section.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/constants/Responsive_utils.dart';
import '../controller/dashboard_controller.dart';
import '../widgets/dashboard_header_card.dart';

class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final dashboardState = ref.watch(dashboardControllerProvider);
    final dashboardController = ref.read(dashboardControllerProvider.notifier);

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: () async {
            await dashboardController.refresh();
          },
          child: dashboardState.isLoading
              ? const Center(child: DashboardSkeletonLoader())
              : dashboardState.error != null
                  ? Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(
                            Icons.error_outline,
                            size: 60,
                            color: Colors.red,
                          ),
                          const SizedBox(height: 16),
                          Text(
                            dashboardState.error!,
                            textAlign: TextAlign.center,
                            style: const TextStyle(fontSize: 16),
                          ),
                          const SizedBox(height: 16),
                          ElevatedButton(
                            onPressed: () => dashboardController.refresh(),
                            child: const Text('Retry'),
                          ),
                        ],
                      ),
                    )
                  : ListView(
                      padding: ResponsiveUtils.symmetric(context, h: 4, v: 1),
                      children: [
                        SizedBox(height: ResponsiveUtils.hp(context, 1)),

                        // ===== DASHBOARD HEADER =====
                        DashboardHeaderCard(
                          userName: dashboardState.userName ?? 'User',
                          profileCompletion: dashboardState.profileCompletion,
                          isVerified: dashboardState.isVerified,
                        ),

                        SizedBox(height: ResponsiveUtils.hp(context, 2)),

                        // ===== COMPLETE PROFILE CARD =====
                        if (!dashboardState.isProfileComplete)
                          CompleteProfileCard(
                            progress: dashboardState.profileCompletion,
                            height: ResponsiveUtils.hp(context, 22),
                            onPressed: () {},
                          ),

                        SizedBox(height: ResponsiveUtils.hp(context, 3)),

                        // ===== QUICK STATS =====
                        QuickStatsSection(
                          stats: dashboardState.stats,
                          isVerified: dashboardState.isVerified,
                        ),

                        SizedBox(height: ResponsiveUtils.hp(context, 3)),

                        // ===== FREE PLAN CARD =====
                        const FreePlanCard(),

                        SizedBox(height: ResponsiveUtils.hp(context, 3)),

                        // ===== AVAILABILITY CARD =====
                        // ✅ Only show if healthcareId is available
                        if (dashboardState.healthcareId != null)
                          AvailabilityCard(
                            isApproved: dashboardState.isVerified,
                            healthcareId: dashboardState.healthcareId!,
                          )
                        else
                          Container(
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              color: Colors.orange.shade50,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color: Colors.orange.shade200,
                              ),
                            ),
                            child: Row(
                              children: [
                                Icon(
                                  Icons.info_outline,
                                  color: Colors.orange.shade700,
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Text(
                                    'Complete your profile to access schedule management',
                                    style: TextStyle(
                                      color: Colors.orange.shade900,
                                      fontSize: 14,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),

                        SizedBox(height: ResponsiveUtils.hp(context, 3)),

                        // ===== PATIENT LIST =====
                        PatientDashboardlist(
                          recentPatients: dashboardState.recentPatients,
                          healthcareId: dashboardState.healthcareId ?? 0,
                        ),

                        SizedBox(height: ResponsiveUtils.hp(context, 3)),
                      ],
                    ),
        ),
      ),
    );
  }
}
