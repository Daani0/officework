import 'package:doctor_app/presentation/routes/app_router.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../controller/dashboard_controller.dart';
import '../models/healthcare_schedule.dart';

class AvailabilityCard extends ConsumerStatefulWidget {
  final bool isApproved;
  final int healthcareId;

  const AvailabilityCard({
    super.key,
    required this.isApproved,
    required this.healthcareId,
  });

  @override
  ConsumerState<AvailabilityCard> createState() => _AvailabilityCardState();
}

class _AvailabilityCardState extends ConsumerState<AvailabilityCard> {
  String availabilityView = "Today";
  bool _isFixing = false;

  @override
  Widget build(BuildContext context) {
    final dashboardState = ref.watch(dashboardControllerProvider);

    final schedules = ref.watch(schedulesProvider);
    final todaySchedule = ref.watch(todayScheduleProvider);
    final weeklySchedules = ref.watch(weeklySchedulesProvider);

    final isLoadingSchedules = dashboardState.isLoadingSchedules;

    return _card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ===== HEADER =====
          Row(
            children: [
              const Text(
                "Availability",
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
              ),
              const Spacer(),
              // ✅ Show dropdown when approved (even if no schedules)
              if (widget.isApproved)
                Container(
                  padding: const EdgeInsets.only(left: 6, right: 4),
                  decoration: BoxDecoration(
                    color: Colors.grey.shade100,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: DropdownButton<String>(
                    value: availabilityView,
                    underline: const SizedBox(),
                    icon: const Icon(Icons.expand_more, size: 18),
                    style: const TextStyle(
                      fontSize: 13,
                      color: Colors.black,
                      fontWeight: FontWeight.w500,
                    ),
                    items: const [
                      DropdownMenuItem(value: "Today", child: Text("Today")),
                      DropdownMenuItem(value: "Weekly", child: Text("Weekly")),
                    ],
                    onChanged: (value) {
                      setState(() => availabilityView = value!);
                    },
                  ),
                ),
            ],
          ),

          const SizedBox(height: 16),

          // ===== BODY =====
          _buildBody(
            isLoadingSchedules,
            schedules,
            todaySchedule,
            weeklySchedules,
          ),
        ],
      ),
    );
  }

  String? _consultationModeLabel(String? mode) {
    if (mode == null) return null;

    switch (mode.toLowerCase()) {
      case 'in clinic':
      case 'inclinic':
        return 'In Clinic';
      case 'video consultation':
      case 'online':
        return 'In clinic';
      case 'home visit':
      case 'homevisit':
        return 'Home Visit';
      default:
        return mode; // Return as-is if unknown
    }
  }

  Widget _buildBody(
    bool isLoading,
    List<HealthcareProScheduleModel> schedules,
    HealthcareProScheduleModel? todaySchedule,
    Map<int, List<HealthcareProScheduleModel>> weeklySchedules,
  ) {
    // Loading state
    if (isLoading || _isFixing) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const CircularProgressIndicator(),
              if (_isFixing) ...[
                const SizedBox(height: 12),
                Text(
                  'Fixing schedules...',
                  style: TextStyle(
                    fontSize: 13,
                    color: Colors.grey.shade600,
                  ),
                ),
              ],
            ],
          ),
        ),
      );
    }

    // Not approved - show locked state
    if (!widget.isApproved) {
      return _pendingApproval();
    }

    // ✅ Show appropriate view even when no schedules
    if (schedules.isEmpty) {
      // If viewing "Today", show "Not Available" + Fix button
      if (availabilityView == "Today") {
        return Column(
          children: [
            _todayAvailability(null), // Shows "Not Available"

            // Add fix button for debugging
            if (kDebugMode) ...[
              const SizedBox(height: 12),
              _debugFixButton(),
            ],
          ],
        );
      }

      // If viewing "Weekly", show weekly view with all days "Not Available" + Fix button
      return Column(
        children: [
          _weeklyAvailability({}), // Empty map = all days show "Not Available"

          // Add fix button for debugging
          if (kDebugMode) ...[
            const SizedBox(height: 12),
            _debugFixButton(),
          ],
        ],
      );
    }

    // Show schedules based on view
    return availabilityView == "Today"
        ? _todayAvailability(todaySchedule)
        : _weeklyAvailability(weeklySchedules);
  }

  // ===== DEBUG FIX BUTTON =====
  Widget _debugFixButton() {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.orange.shade50,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.orange.shade200),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Icon(Icons.info_outline, size: 16, color: Colors.orange.shade700),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Debug Mode: No schedules found',
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.orange.shade900,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: _isFixing ? null : _handleFixSchedules,
              icon: const Icon(Icons.build_circle, size: 18),
              label: const Text('Fix Schedule IDs'),
              style: OutlinedButton.styleFrom(
                foregroundColor: Colors.orange.shade700,
                side: BorderSide(color: Colors.orange.shade300),
                padding: const EdgeInsets.symmetric(vertical: 12),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _handleFixSchedules() async {
    setState(() => _isFixing = true);

    try {
      final controller = ref.read(dashboardControllerProvider.notifier);
      final fixed = await controller.fixAllSchedules();

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Row(
              children: [
                Icon(
                  fixed ? Icons.check_circle : Icons.info,
                  color: Colors.white,
                  size: 20,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    fixed
                        ? 'Schedules fixed successfully!'
                        : 'No schedules to fix',
                    style: const TextStyle(fontSize: 14),
                  ),
                ),
              ],
            ),
            backgroundColor: fixed ? Colors.green : Colors.blue,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8),
            ),
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isFixing = false);
      }
    }
  }

  // ---------------- PENDING APPROVAL ----------------
  Widget _pendingApproval() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.orange.shade50,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: Colors.orange.shade200,
        ),
      ),
      child: Column(
        children: [
          Icon(
            Icons.lock_clock,
            size: 48,
            color: Colors.orange.shade400,
          ),
          const SizedBox(height: 12),
          const Text(
            'Availability Locked',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Complete your profile verification to set your availability schedule',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 13,
              color: Colors.grey.shade600,
              height: 1.4,
            ),
          ),
          const SizedBox(height: 16),
          ElevatedButton.icon(
            onPressed: () {
              context.go(AppRoutes.home, extra: 2);
            },
            icon: const Icon(Icons.arrow_forward, size: 16),
            label: const Text('Complete Profile'),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.orange,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(
                horizontal: 20,
                vertical: 10,
              ),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _todayAvailability(HealthcareProScheduleModel? schedule) {
    if (schedule == null) {
      return _availabilityRow(
        day: "Today",
        time: "Not Available",
        isAvailable: false,
        highlight: true,
      );
    }

    // ✅ SIMPLER FIX: Use DateTime's day name
    final now = DateTime.now();
    final weekdayNames = [
      'Monday',
      'Tuesday',
      'Wednesday',
      'Thursday',
      'Friday',
      'Saturday',
      'Sunday'
    ];
    final todayName = weekdayNames[now.weekday - 1]; // weekday is 1-7

    return _availabilityRow(
      day: "Today • $todayName",
      time: schedule.formattedTimeRange,
      isAvailable: true,
      mode: _consultationModeLabel(schedule.consultationMode),
      highlight: true,
    );
  }

  Widget _weeklyAvailability(
    Map<int, List<HealthcareProScheduleModel>> weeklySchedules,
  ) {
    final daysOfWeek = [
      (1, "Monday"),
      (2, "Tuesday"),
      (3, "Wednesday"),
      (4, "Thursday"),
      (5, "Friday"),
      (6, "Saturday"),
      (0, "Sunday"),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Padding(
          padding: EdgeInsets.only(bottom: 8),
          child: Text(
            "Weekly Schedule",
            style: TextStyle(
              fontWeight: FontWeight.w600,
              fontSize: 14,
            ),
          ),
        ),
        ...daysOfWeek.map((dayData) {
          final day = dayData.$1;
          final name = dayData.$2;
          final list = weeklySchedules[day] ?? [];

          if (list.isEmpty) {
            return _availabilityRow(
              day: name,
              time: "Not Available",
              isAvailable: false,
            );
          }

          final schedule = list.first;
          return _availabilityRow(
            day: name,
            time: schedule.formattedTimeRange,
            isAvailable: true,
            mode: _consultationModeLabel(schedule.consultationMode),
          );
        }),
      ],
    );
  }

  Widget _availabilityRow({
    required String day,
    required String time,
    required bool isAvailable,
    String? mode,
    bool highlight = false,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: highlight
            ? const Color(0xff199A8E).withOpacity(0.08)
            : Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isAvailable
              ? const Color(0xff199A8E).withOpacity(0.4)
              : Colors.grey.shade300,
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // STATUS DOT
          Container(
            width: 10,
            height: 10,
            margin: const EdgeInsets.only(top: 6),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color:
                  isAvailable ? const Color(0xff199A8E) : Colors.grey.shade400,
            ),
          ),
          const SizedBox(width: 12),

          // TEXT CONTENT
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  day,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  time,
                  style: TextStyle(
                    fontSize: 13,
                    color: isAvailable
                        ? Colors.grey.shade700
                        : Colors.grey.shade500,
                  ),
                ),
                if (mode != null && isAvailable) ...[
                  const SizedBox(height: 4),
                  Text(
                    mode,
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.grey.shade500,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _card({required Widget child}) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: child,
    );
  }
}
