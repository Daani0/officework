import 'package:doctor_app/core/errors/exception_handler.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/providers/auth_service_provider.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/custom_button.dart';
import '../../../../core/widgets/custom_text_field.dart';
import '../../../../core/utils/app_utils.dart';
import '../../../../core/widgets/password_reset_success_dialog.dart';
import '../service/auth_provider.dart';

class CreatePasswordScreen extends ConsumerStatefulWidget {
  final String email;

  const CreatePasswordScreen({
    super.key,
    required this.email,
  });

  @override
  ConsumerState<CreatePasswordScreen> createState() =>
      _CreatePasswordScreenState();
}

class _CreatePasswordScreenState extends ConsumerState<CreatePasswordScreen> {
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();

  bool _isLoading = false;
  bool _obscurePassword = true;
  bool _obscureConfirmPassword = true;

  @override
  void dispose() {
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  Future<void> _createPassword() async {
    if (_passwordController.text.isEmpty) {
      AppUtils.showSnackBar(context, 'Please enter password', isError: true);
      return;
    }

    if (_passwordController.text != _confirmPasswordController.text) {
      AppUtils.showSnackBar(context, 'Passwords do not match', isError: true);
      return;
    }

    if (!AppUtils.isValidPassword(_passwordController.text)) {
      AppUtils.showSnackBar(
          context,
          'Password must contain at least 1 uppercase letter,\n'
          '1 number, 1 special character and be 6+ characters long',
          isError: true);
      return;
    }

    AppUtils.hideKeyboard(context);
    setState(() => _isLoading = true);

    try {
      // Call the reset password API
      final authService = ref.read(authServiceProvider);
      final success = await authService.resetPassword(
        email: widget.email,
        newPassword: _passwordController.text,
      );

      if (!mounted) return;

      setState(() => _isLoading = false);

      if (success) {
        // Show password reset success dialog
        _showPasswordResetSuccessDialog();
      }
    } catch (e) {
      if (!mounted) return;

      setState(() => _isLoading = false);

      final message = ExceptionHandler.handle(e);

      AppUtils.showSnackBar(
        context,
        message,
        isError: true,
      );
    }

    // catch (e) {
    //   if (!mounted) return;

    //   setState(() => _isLoading = false);

    //   AppUtils.showSnackBar(
    //     context,
    //     e.toString().replaceAll('Exception: ', ''),
    //     isError: true,
    //   );
    // }
  }

  void _showPasswordResetSuccessDialog() {
    showDialog(
      context: context,
      barrierDismissible: false, // User must tap button to close
      builder: (BuildContext context) {
        return PasswordResetSuccessDialog(
          onLoginPressed: () {
            Navigator.pop(context); // Close dialog
            // Navigate back to login screen
            Navigator.popUntil(context, (route) => route.isFirst);
          },
        );
      },
    );
  }

  void _togglePasswordVisibility() {
    setState(() {
      _obscurePassword = !_obscurePassword;
    });
  }

  void _toggleConfirmPasswordVisibility() {
    setState(() {
      _obscureConfirmPassword = !_obscureConfirmPassword;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Column(
          children: [
            // Top bar with back button
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
              child: Row(
                children: [
                  IconButton(
                    icon: const Icon(Icons.arrow_back),
                    onPressed: () {
                      if (Navigator.canPop(context)) {
                        Navigator.pop(context);
                      }
                    },
                  ),
                ],
              ),
            ),

            Expanded(
              child: SingleChildScrollView(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Title
                      Text(
                        'Create New Password',
                        style: AppTextStyles.heading1.copyWith(
                          fontSize: 28,
                          fontWeight: FontWeight.w700,
                          height: 1.2,
                          color: AppColors.textDark,
                        ),
                      ),
                      const SizedBox(height: 12),

                      // Subtitle
                      Text(
                        'Create your new password to login',
                        style: AppTextStyles.bodyLarge.copyWith(
                          color: AppColors.textLight,
                          fontSize: 16,
                        ),
                      ),

                      const SizedBox(height: 60),

                      // Password Field
                      CustomTextField(
                        controller: _passwordController,
                        hintText: 'Enter password',
                        prefixIcon: Icons.lock_outline,
                        obscureText: _obscurePassword,
                        suffixIcon: IconButton(
                          icon: Icon(
                            _obscurePassword
                                ? Icons.visibility_off
                                : Icons.visibility,
                            color: AppColors.textHint,
                            size: 20,
                          ),
                          onPressed: _togglePasswordVisibility,
                        ),
                      ),

                      const SizedBox(height: 20),

                      // Confirm Password Field
                      CustomTextField(
                        controller: _confirmPasswordController,
                        hintText: 'Confirm password',
                        prefixIcon: Icons.lock_outline,
                        obscureText: _obscureConfirmPassword,
                        suffixIcon: IconButton(
                          icon: Icon(
                            _obscureConfirmPassword
                                ? Icons.visibility_off
                                : Icons.visibility,
                            color: AppColors.textHint,
                            size: 20,
                          ),
                          onPressed: _toggleConfirmPasswordVisibility,
                        ),
                      ),

                      const SizedBox(height: 60),

                      // Create Password Button
                      CustomButton(
                        onPressed: _createPassword,
                        text: 'Create Password',
                        isLoading: _isLoading,
                        backgroundColor: const Color(0xFF199A8E),
                        borderRadius: 12,
                        height: 56,
                      ),

                      const SizedBox(height: 60),

                      // Bottom spacing
                      const SizedBox(height: 40),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
