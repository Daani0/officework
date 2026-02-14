import 'package:flutter/material.dart';
import '../../../../core/theme/app_theme.dart';

class ResendOTPSection extends StatelessWidget {
  final bool canResend;
  final int resendTimer;
  final String maskedEmail;
  final bool isVerified;
  final VoidCallback onResendTap;

  const ResendOTPSection({
    Key? key,
    required this.canResend,
    required this.resendTimer,
    required this.maskedEmail,
    required this.isVerified,
    required this.onResendTap,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // Resend Code Section
        Center(
          child: Column(
            children: [
              Text(
                "Didn't receive the code?",
                style: AppTextStyles.bodyMedium.copyWith(
                  fontSize: 14,
                  color: AppColors.textLight,
                ),
              ),
              const SizedBox(height: 8),
              GestureDetector(
                onTap: canResend && !isVerified ? onResendTap : null,
                child: Text(
                  canResend
                      ? 'Resend OTP to $maskedEmail'
                      : 'Resend OTP in $resendTimer seconds',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: canResend && !isVerified
                        ? AppColors.loginGreen
                        : AppColors.textLight.withOpacity(0.5),
                  ),
                ),
              ),
            ],
          ),
        ),

        const SizedBox(height: 20),

        // Note Section
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: AppColors.greenbg.withOpacity(0.05),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(Icons.info_outline, color: AppColors.loginGreen, size: 18),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Check your spam folder if you don\'t see the email. The OTP will expire in 10 minutes.',
                  style: AppTextStyles.bodySmall.copyWith(
                    color: AppColors.textLight,
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}