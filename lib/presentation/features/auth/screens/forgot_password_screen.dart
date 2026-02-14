import 'package:doctor_app/core/errors/exception_handler.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/providers/auth_service_provider.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/custom_button.dart';
import '../../../../core/widgets/custom_text_field.dart';
import '../../../../core/utils/app_utils.dart';
import '../service/auth_provider.dart';
import 'password_verification_screen.dart';

class ForgotPasswordScreen extends ConsumerStatefulWidget {
  final String? email;
  const ForgotPasswordScreen({super.key, required this.email});

  @override
  ConsumerState<ForgotPasswordScreen> createState() =>
      _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends ConsumerState<ForgotPasswordScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _emailController;
  bool _isLoading = false;
  bool _useEmail = true;

  @override
  void initState() {
    super.initState();
    _emailController = TextEditingController(text: widget.email ?? '');
  }

  @override
  void dispose() {
    _emailController.dispose();
    // _phoneController.dispose();
    super.dispose();
  }

  Future<void> _sendResetCode() async {
    if (!_formKey.currentState!.validate()) return;

    AppUtils.hideKeyboard(context);

    setState(() => _isLoading = true);

    try {
      // Only email is supported by the backend
      if (_useEmail) {
        // Access AuthService through the authServiceProvider from auth_provider.dart
        final authService = ref.read(authServiceProvider);
        final success =
            await authService.requestPasswordOtp(_emailController.text.trim());

        if (!mounted) return;

        setState(() => _isLoading = false);

        if (success) {
          AppUtils.showSnackBar(
            context,
            'Verification code sent to your email',
          );

          // Navigate to verification screen
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => PasswordVerificationScreen(
                email: _emailController.text.trim(),
                // phone: null,
              ),
            ),
          );
        }
      } else {
        // Phone OTP not implemented in backend yet
        setState(() => _isLoading = false);
        AppUtils.showSnackBar(
          context,
          'Phone verification coming soon! Please use email.',
          isError: true,
        );
      }
    } catch (e) {
      if (!mounted) return;

      setState(() => _isLoading = false);

      final message = e.toString().replaceFirst('Exception: ', '');

      AppUtils.showSnackBar(
        context,
        message,
        isError: true,
      );
    }
  }

  void _toggleMethod() {
    setState(() {
      _useEmail = !_useEmail;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        leading: IconButton(
          icon: const Icon(
            Icons.arrow_back,
          ),
          onPressed: () {
            if (Navigator.canPop(context)) {
              Navigator.pop(context);
            }
          },
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Top spacing
                  const SizedBox(height: 20),

                  // Title
                  Text(
                    'Forgot Your Password?',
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
                    'Enter your email we will send you confirmation code',
                    style: AppTextStyles.bodyLarge.copyWith(
                      color: AppColors.textLight,
                      fontSize: 16,
                      height: 1.5,
                    ),
                  ),

                  const SizedBox(height: 40),

                  const SizedBox(height: 32),

                  // Email input field (when email is selected)
                  if (_useEmail)
                    CustomTextField(
                      controller: _emailController,
                      hintText: 'Enter your email',
                      prefixIcon: Icons.email_outlined,
                      keyboardType: TextInputType.emailAddress,
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Email is required';
                        }
                        if (!AppUtils.isValidEmail(value)) {
                          return 'Enter a valid email';
                        }
                        return null;
                      },
                    ),

                  const SizedBox(height: 40),

                  // Continue Button
                  CustomButton(
                    onPressed: _sendResetCode,
                    text: 'Continue',
                    isLoading: _isLoading,
                    backgroundColor: const Color(0xFF199A8E),
                    borderRadius: 8,
                    height: 56,
                  ),

                  // Bottom spacing
                  const SizedBox(height: 40),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
