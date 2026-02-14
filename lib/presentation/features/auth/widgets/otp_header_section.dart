import 'package:flutter/material.dart';
import '../../../../core/theme/app_theme.dart';

class OTPHeaderSection extends StatelessWidget {
  final String maskedEmail;

  const OTPHeaderSection({
    Key? key,
    required this.maskedEmail,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Title
        Text(
          'Verify Your Email',
          style: AppTextStyles.heading1.copyWith(
            fontSize: 28,
            fontWeight: FontWeight.w700,
            height: 1.2,
            color: AppColors.textDark,
          ),
        ),
        const SizedBox(height: 12),

        // Subtitle
        Text.rich(
          TextSpan(
            children: [
              const TextSpan(
                text: 'We\'ve sent a verification code to ',
                style: TextStyle(color: AppColors.textLight),
              ),
              TextSpan(
                text: maskedEmail,
                style: const TextStyle(
                  color: AppColors.textDark,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const TextSpan(
                text: '. Please enter it below to complete your registration.',
                style: TextStyle(color: AppColors.textLight),
              ),
            ],
          ),
          style: AppTextStyles.bodyLarge.copyWith(
            fontSize: 16,
            height: 1.5,
          ),
        ),
      ],
    );
  }
}