import 'package:flutter/material.dart';
import '../../../../core/constants/Responsive_utils.dart';
import '../../../../core/theme/app_theme.dart';

class MedicalHistoryCard extends StatelessWidget {
  final String patientId;
  final String patientName;

  const MedicalHistoryCard({
    super.key,
    required this.patientId,
    required this.patientName,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      child: Card(
        elevation: 4,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(
            ResponsiveUtils.radius(context,
                mobile: 12, tablet: 14, desktop: 16),
          ),
        ),
        child: Padding(
          padding: ResponsiveUtils.all(context, 4),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Medical History',
                style: AppTextStyles.heading2.copyWith(
                  fontSize: ResponsiveUtils.sp(context, 18, min: 16, max: 20),
                  color: AppColors.textDark,
                ),
              ),

              SizedBox(height: ResponsiveUtils.hp(context, 3)),

              /// ✅ EMPTY STATE (Centered & Clean)
              Center(
                child: Column(
                  children: [
                    Icon(
                      Icons.medical_information_outlined,
                      size: ResponsiveUtils.iconSize(
                        context,
                        mobile: 48,
                        tablet: 56,
                        desktop: 64,
                      ),
                      color: AppColors.textHint,
                    ),
                    SizedBox(height: ResponsiveUtils.hp(context, 1.5)),
                    Text(
                      'No medical history available',
                      style: AppTextStyles.bodyMedium.copyWith(
                        fontSize:
                            ResponsiveUtils.sp(context, 14, min: 13, max: 16),
                        color: AppColors.textLight,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    SizedBox(height: ResponsiveUtils.hp(context, 0.5)),
                    Text(
                      'Records will appear after the first consultation.',
                      textAlign: TextAlign.center,
                      style: AppTextStyles.bodySmall.copyWith(
                        fontSize:
                            ResponsiveUtils.sp(context, 12, min: 11, max: 14),
                        color: AppColors.textHint,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
