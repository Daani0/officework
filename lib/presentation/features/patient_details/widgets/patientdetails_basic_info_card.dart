import 'package:flutter/material.dart';
import '../../../../core/theme/app_theme.dart';
import '../../patients/screens/patient_list_screen.dart';
import 'patient_avatar.dart';

class PatientdetailsBasicInfoCard extends StatelessWidget {
  final String patientName;
  final int patientAge;
  final String patientGender;
  final String patientCondition;
  final int totalVisits;
  final String lastVisit;
  final String photoUrl;

  const PatientdetailsBasicInfoCard({
    Key? key,
    required this.patientName,
    required this.patientAge,
    required this.patientGender,
    required this.patientCondition,
    required this.totalVisits,
    required this.lastVisit,
    required this.photoUrl,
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
          children: [
            Row(
              children: [
                UserAvatar(
                  userName: patientName,
                  imageUrl: photoUrl,
                  radius: 35,
                ),
                // Patient Photo

                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        patientName,
                        style: AppTextStyles.heading2.copyWith(
                          fontSize: 20,
                          color: AppColors.textDark,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Gender - $patientGender',
                        style: AppTextStyles.bodyMedium.copyWith(
                          color: AppColors.textLight,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            const SizedBox(height: 16),
            Divider(
              color: AppColors.borderColor,
              height: 1,
            ),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildInfoItem(
                  icon: Icons.medical_services,
                  label: 'Total Visits',
                  value: '$totalVisits',
                ),
                Container(
                  width: 1,
                  height: 40,
                  color: AppColors.borderColor,
                ),
                _buildInfoItem(
                  icon: Icons.calendar_today,
                  label: 'Last Call',
                  value: lastVisit,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoItem({
    required IconData icon,
    required String label,
    required String value,
  }) {
    return Column(
      children: [
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              size: 16,
              color: AppColors.loginGreen,
            ),
            const SizedBox(width: 4),
            Text(
              label,
              style: AppTextStyles.bodySmall.copyWith(
                color: AppColors.textLight,
              ),
            ),
          ],
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: AppTextStyles.bodyMedium.copyWith(
            fontWeight: FontWeight.w600,
            color: AppColors.textDark,
          ),
        ),
      ],
    );
  }

  Widget _buildContactItem({
    required IconData icon,
    required String text,
  }) {
    return Row(
      children: [
        Icon(
          icon,
          size: 16,
          color: AppColors.textLight,
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            text,
            style: AppTextStyles.bodyMedium.copyWith(
              color: AppColors.textDark,
            ),
          ),
        ),
      ],
    );
  }
}
