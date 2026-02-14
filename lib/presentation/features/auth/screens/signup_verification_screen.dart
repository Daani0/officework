// Updated SignupVerificationScreen with fixed async callback handling

import 'package:doctor_app/core/errors/exception_handler.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/providers/auth_service_provider.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/custom_button.dart';
import '../../../../core/utils/app_utils.dart';
import '../../../routes/app_router.dart';
import '../model/auth_model.dart';
import '../service/auth_provider.dart';
import '../widgets/otp_header_section.dart';
import '../widgets/otp_input_field.dart';
import '../widgets/resend_otp_section.dart';
import '../widgets/verification_status_card.dart';

class SignupVerificationScreen extends ConsumerStatefulWidget {
  final String email;
  final String fullName;
  final String phone;

  const SignupVerificationScreen({
    super.key,
    required this.email,
    required this.fullName,
    required this.phone,
  });

  @override
  ConsumerState<SignupVerificationScreen> createState() =>
      _SignupVerificationScreenState();
}

class _SignupVerificationScreenState
    extends ConsumerState<SignupVerificationScreen> {
  final List<TextEditingController> _codeControllers =
      List.generate(4, (_) => TextEditingController());
  final List<FocusNode> _codeFocusNodes = List.generate(4, (_) => FocusNode());

  bool _isLoading = false;
  String _enteredCode = '';
  bool _canResend = false;
  int _resendTimer = 30;
  bool _isVerified = false;

  @override
  void initState() {
    super.initState();
    // Setup focus node listeners
    for (int i = 0; i < _codeControllers.length; i++) {
      _codeControllers[i].addListener(() {
        if (_codeControllers[i].text.length == 1 &&
            i < _codeControllers.length - 1) {
          FocusScope.of(context).requestFocus(_codeFocusNodes[i + 1]);
        }
        _updateEnteredCode();
      });
    }

    // Start resend timer
    _startResendTimer();

    // Send OTP automatically when screen loads
    _sendOTP();
  }

  @override
  void dispose() {
    for (var controller in _codeControllers) {
      controller.dispose();
    }
    for (var focusNode in _codeFocusNodes) {
      focusNode.dispose();
    }
    super.dispose();
  }

  void _startResendTimer() {
    Future.delayed(const Duration(seconds: 1), () {
      if (mounted) {
        setState(() {
          if (_resendTimer > 0) {
            _resendTimer--;
            _startResendTimer();
          } else {
            _canResend = true;
          }
        });
      }
    });
  }

  Future<void> _sendOTP() async {
    try {
      // Request OTP from the backend
      final authService = ref.read(authServiceProvider);
      final success = await authService.sendOtp(email: widget.email);

      if (!mounted) return;

      if (success) {
        AppUtils.showSnackBar(context, 'OTP sent to ${widget.email}');
      }
    } catch (e) {
      if (!mounted) return;
      final message = ExceptionHandler.handle(e);

      AppUtils.showSnackBar(
        context,
        message,
        isError: true,
      );
    }
  }

  void _updateEnteredCode() {
    setState(() {
      _enteredCode = _codeControllers.map((c) => c.text).join();
    });
  }

  // ✅ Fixed: Made this a synchronous wrapper
  void _verifyCode() {
    if (_enteredCode.length != 4) {
      AppUtils.showSnackBar(context, 'Enter 4-digit OTP', isError: true);
      return;
    }

    // Call async method without await - state management handles the rest
    ref.read(authProvider.notifier).verifySignupOtp(
          email: widget.email,
          otp: _enteredCode,
        );
  }

  Future<void> _resendCode() async {
    if (!_canResend) return;

    try {
      // Resend OTP via API
      final authService = ref.read(authServiceProvider);
      final success = await authService.resendOtp(email: widget.email);

      if (!mounted) return;

      if (success) {
        AppUtils.showSnackBar(context, 'New OTP sent to ${widget.email}');

        setState(() {
          _canResend = false;
          _resendTimer = 30;
          _isVerified = false;
        });

        // Clear all code fields
        for (var controller in _codeControllers) {
          controller.clear();
        }
        FocusScope.of(context).requestFocus(_codeFocusNodes[0]);

        _startResendTimer();
      } else {
        AppUtils.showSnackBar(
          context,
          'Failed to resend OTP. Please try again.',
          isError: true,
        );
      }
    } catch (e) {
      if (!mounted) return;
      final message = ExceptionHandler.handle(e);

      AppUtils.showSnackBar(
        context,
        message,
        isError: true,
      );
    }
  }

  String _getMaskedEmail() {
    if (widget.email.isEmpty) return 'your email';

    final email = widget.email;
    final atIndex = email.indexOf('@');
    if (atIndex <= 1) return email;

    // Mask the middle part of the email
    final username = email.substring(0, atIndex);
    final domain = email.substring(atIndex);

    if (username.length <= 3) {
      return '${'*' * username.length}$domain';
    }

    final firstThree = username.substring(0, 3);
    final masked = '${firstThree}${'*' * (username.length - 3)}';
    return '$masked$domain';
  }

  @override
  Widget build(BuildContext context) {
    ref.listen<AuthState>(authProvider, (previous, next) {
      // Loading state
      if (next.isLoading != _isLoading) {
        setState(() => _isLoading = next.isLoading);
      }

      // Error handling
      if (next.errorMessage != null &&
          next.errorMessage != previous?.errorMessage) {
        AppUtils.showSnackBar(
          context,
          next.errorMessage!,
          isError: true,
        );
      }

      if (next.isAuthenticated &&
          previous?.isAuthenticated != true &&
          !_isVerified) {
        setState(() => _isVerified = true);

        // Show success message
        AppUtils.showSnackBar(
          context,
          'Email verified successfully! Welcome!',
        );

        // Navigate to home after a short delay
        Future.delayed(const Duration(milliseconds: 800), () {
          if (mounted) {
            context.go(AppRoutes.login);
          }
        });
      }
    });

    final maskedEmail = _getMaskedEmail();

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () {
            if (context.canPop()) {
              context.pop();
            }
          },
        ),
        title: Text(
          'Verify Email',
          style: AppTextStyles.heading1.copyWith(
            fontSize: 20,
            color: Colors.white,
          ),
        ),
        backgroundColor: AppColors.loginGreen,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Top spacing
                const SizedBox(height: 40),

                // Header Section
                OTPHeaderSection(maskedEmail: maskedEmail),

                const SizedBox(height: 40),

                // OTP Input Field
                OTPInputField(
                  controllers: _codeControllers,
                  focusNodes: _codeFocusNodes,
                  onCodeChanged: (code) => setState(() => _enteredCode = code),
                  isVerified: _isVerified,
                ),

                const SizedBox(height: 24),

                // Verification Status
                VerificationStatusCard(isVerified: _isVerified),

                const SizedBox(height: 40),

                // Verify Button - ✅ Now passes synchronous callback
                CustomButton(
                  onPressed: _isVerified ? null : _verifyCode,
                  text: _isVerified ? 'Verified ✓' : 'Verify & Continue',
                  isLoading: _isLoading,
                  backgroundColor:
                      _isVerified ? Colors.green : AppColors.loginGreen,
                  borderRadius: 12,
                  height: 56,
                ),

                const SizedBox(height: 32),

                // Resend OTP Section
                ResendOTPSection(
                  canResend: _canResend && !_isVerified,
                  resendTimer: _resendTimer,
                  maskedEmail: maskedEmail,
                  isVerified: _isVerified,
                  onResendTap: _resendCode,
                ),

                // Bottom spacing
                const SizedBox(height: 40),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
