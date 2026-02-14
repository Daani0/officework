// login_success_dialog.dart
import 'package:flutter/material.dart';
import '../../core/theme/app_theme.dart';

class LoginSuccessDialog extends StatelessWidget {
  final String userEmail;
  final VoidCallback onGoToHomePressed;

  const LoginSuccessDialog({
    super.key,
    required this.userEmail,
    required this.onGoToHomePressed,
  });

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(24),
      ),
      child: Container(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
          // Green Tick Icon 
            Container(
              width: 60,
              height: 60,
              decoration: BoxDecoration(
                color: const Color(0xFF199A8E).withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.check,
                size: 32,
                color: Color(0xFF199A8E),
              ),
            ),
            
            // Divider
            Divider(
              color: AppColors.dividerColor.withOpacity(0.5),
              thickness: 1,
            ),
            
            const SizedBox(height: 24),
            
            // Welcome Message
            Text(
              'Yeah! Welcome Back',
              style: AppTextStyles.heading1.copyWith(
                fontSize: 20,
                fontWeight: FontWeight.w700,
                color: AppColors.textDark,
              ),
            ),
            
            const SizedBox(height: 12),
            
            // Description
            Text(
              'Once again you login successfully into medioc app',
              textAlign: TextAlign.center,
              style: AppTextStyles.bodyMedium.copyWith(
                fontSize: 14,
                color: AppColors.textLight,
                height: 1.5,
              ),
            ),
            
            const SizedBox(height: 32),
            
            // Go to Home Button
            SizedBox(
              width: double.infinity,
              height: 56,
              child: ElevatedButton(
                onPressed: onGoToHomePressed,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF199A8E),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  elevation: 0,
                ),
                child: const Text(
                  'Go to home',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
            
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }
}