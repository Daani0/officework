import 'package:flutter/material.dart';
import '../../../../core/theme/app_theme.dart';

class SupportHeaderSection extends StatelessWidget {
  const SupportHeaderSection({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          "We're here to help!",
          style: AppTextStyles.heading2.copyWith(
            color: AppColors.loginGreen,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          "Our support team typically responds within 24 hours",
          style: AppTextStyles.bodyMedium.copyWith(
            color: AppColors.textLight,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          "For urgent matters, please call us directly",
          style: AppTextStyles.bodySmall.copyWith(
            color: AppColors.textHint,
          ),
        ),
      ],
    );
  }
}