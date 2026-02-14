import 'package:flutter/material.dart';
import '../../../../core/theme/app_theme.dart';

class PatientDetailsStatsCard extends StatelessWidget {
  final int totalVisits;
  final String condition;
  final String lastVisit;

  const PatientDetailsStatsCard({
    super.key,
    required this.totalVisits,
    required this.condition,
    required this.lastVisit,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Patient Statistics',
              style: AppTextStyles.heading2.copyWith(
                fontSize: 18,
                color: AppColors.textDark,
              ),
            ),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _buildStatItem(
                  icon: Icons.medical_services_outlined,
                  value: '$totalVisits',
                  label: 'Total Visits',
                  color: AppColors.loginGreen,
                ),
                _buildStatItem(
                  icon: Icons.timeline,
                  value: condition,
                  label: 'Condition',
                  color: Colors.blue,
                ),
                _buildStatItem(
                  icon: Icons.access_time,
                  value: lastVisit,
                  label: 'Last Call',
                  color: Colors.orange,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatItem({
    required IconData icon,
    required String value,
    required String label,
    required Color color,
  }) {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: color.withOpacity(0.1),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(
            icon,
            color: color,
            size: 24,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          value,
          style: AppTextStyles.bodyLarge.copyWith(
            fontWeight: FontWeight.w700,
            color: AppColors.textDark,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: AppTextStyles.bodySmall.copyWith(
            color: AppColors.textLight,
          ),
        ),
      ],
    );
  }
}
