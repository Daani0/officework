import 'package:flutter/material.dart';
import '../../../../core/theme/app_theme.dart';

class MedicalHistoryCard extends StatelessWidget {
  final String patientId;
  final String patientName;

  const MedicalHistoryCard({
    Key? key,
    required this.patientId,
    required this.patientName,
  }) : super(key: key);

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
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Medical History',
                  style: AppTextStyles.heading2.copyWith(
                    fontSize: 18,
                    color: AppColors.textDark,
                  ),
                ),
                TextButton(
                  onPressed: () {
                    // Navigate to full medical history
                  },
                  child: Text(
                    'View All',
                    style: AppTextStyles.linkText.copyWith(
                      fontSize: 14,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            // Add medical history items here
            _buildHistoryItem(
              date: '15 Jan 2024',
              title: 'Blood Pressure Check',
              description: 'BP: 130/85 mmHg - Normal range',
            ),
            const SizedBox(height: 8),
            _buildHistoryItem(
              date: '10 Jan 2024',
              title: 'Medication Prescribed',
              description: 'Lisinopril 10mg daily',
            ),
            const SizedBox(height: 8),
            _buildHistoryItem(
              date: '5 Jan 2024',
              title: 'Lab Tests',
              description: 'Complete blood count - All normal',
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHistoryItem({
    required String date,
    required String title,
    required String description,
  }) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.greenbg.withOpacity(0.05),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: AppColors.loginGreen.withOpacity(0.1),
              borderRadius: BorderRadius.circular(6),
            ),
            child: Text(
              date,
              style: AppTextStyles.bodySmall.copyWith(
                color: AppColors.loginGreen,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: AppTextStyles.bodyMedium.copyWith(
                    fontWeight: FontWeight.w600,
                    color: AppColors.textDark,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  description,
                  style: AppTextStyles.bodySmall.copyWith(
                    color: AppColors.textLight,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}