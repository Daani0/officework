import 'package:flutter/material.dart';
import '../../../../core/theme/app_theme.dart';

class CallSupportSection extends StatelessWidget {
  final String primarySupportNumber;
  final VoidCallback onCallTap;

  const CallSupportSection({
    Key? key,
    required this.primarySupportNumber,
    required this.onCallTap,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.greenbg.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.loginGreen.withOpacity(0.3)),
      ),
      padding: const EdgeInsets.all(16),
      child: InkWell(
        onTap: onCallTap,
        borderRadius: BorderRadius.circular(12),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppColors.loginGreen.withOpacity(0.1),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(
                Icons.phone,
                color: AppColors.loginGreen,
                size: 28,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Call Support',
                    style: AppTextStyles.heading2.copyWith(
                      fontSize: 18,
                      color: AppColors.textDark,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    primarySupportNumber,
                    style: AppTextStyles.bodyMedium.copyWith(
                      color: AppColors.textLight,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Icon(
                        Icons.access_time,
                        color: AppColors.textHint,
                        size: 14,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        'Mon-Fri, 9AM-6PM IST',
                        style: AppTextStyles.bodySmall.copyWith(
                          color: AppColors.textHint,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Tap to call',
                    style: AppTextStyles.bodySmall.copyWith(
                      color: AppColors.loginGreen,
                    ),
                  ),
                ],
              ),
            ),
            Icon(
              Icons.chevron_right,
              color: AppColors.textHint,
              size: 24,
            ),
          ],
        ),
      ),
    );
  }
}