import 'package:doctor_app/core/errors/exception_handler.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/providers/auth_service_provider.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/custom_button.dart';
import '../../../../core/utils/app_utils.dart';
import '../service/auth_provider.dart';
import './create_password_screen.dart';

class PasswordVerificationScreen extends ConsumerStatefulWidget {
  final String? email;

  const PasswordVerificationScreen({
    super.key,
    this.email,
  });

  @override
  ConsumerState<PasswordVerificationScreen> createState() =>
      _PasswordVerificationScreenState();
}

class _PasswordVerificationScreenState
    extends ConsumerState<PasswordVerificationScreen> {
  final List<TextEditingController> _codeControllers =
      List.generate(4, (_) => TextEditingController());
  final List<FocusNode> _codeFocusNodes = List.generate(4, (_) => FocusNode());

  bool _isLoading = false;
  String _enteredCode = '';
  bool _canResend = false;
  int _resendTimer = 30;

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

  void _updateEnteredCode() {
    setState(() {
      _enteredCode = _codeControllers.map((c) => c.text).join();
    });
  }

  void _onFieldChanged(String value, int index) {
    if (value.isNotEmpty && index < 3) {
      FocusScope.of(context).requestFocus(_codeFocusNodes[index + 1]);
    } else if (value.isEmpty && index > 0) {
      FocusScope.of(context).requestFocus(_codeFocusNodes[index - 1]);
    }
    _updateEnteredCode();
  }

  Future<void> _verifyCode() async {
    if (_enteredCode.length != 4) {
      AppUtils.showSnackBar(context, 'Please enter the 4-digit code',
          isError: true);
      return;
    }

    if (widget.email == null || widget.email!.isEmpty) {
      AppUtils.showSnackBar(context, 'Email is required', isError: true);
      return;
    }

    AppUtils.hideKeyboard(context);
    setState(() => _isLoading = true);

    try {
      // Call the verify password OTP API
      final authService = ref.read(authServiceProvider);
      final success = await authService.verifyPasswordOtp(
        email: widget.email!,
        otp: _enteredCode,
      );

      if (!mounted) return;

      setState(() => _isLoading = false);

      if (success) {
        AppUtils.showSnackBar(context, 'Verification successful!');

        // Navigate to create password screen
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (context) => CreatePasswordScreen(
              email: widget.email!,
            ),
          ),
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

  Future<void> _resendCode() async {
    if (!_canResend) return;

    if (widget.email == null || widget.email!.isEmpty) {
      AppUtils.showSnackBar(context, 'Email is required', isError: true);
      return;
    }

    try {
      // Resend OTP
      final authService = ref.read(authServiceProvider);
      final success = await authService.requestPasswordOtp(widget.email!);

      if (!mounted) return;

      if (success) {
        AppUtils.showSnackBar(context, 'New code sent!');

        setState(() {
          _canResend = false;
          _resendTimer = 30;
        });

        // Clear all code fields
        for (var controller in _codeControllers) {
          controller.clear();
        }
        FocusScope.of(context).requestFocus(_codeFocusNodes[0]);

        _startResendTimer();
      }
    } catch (e) {
      if (!mounted) return;

      AppUtils.showSnackBar(
        context,
        e.toString().replaceAll('Exception: ', ''),
        isError: true,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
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
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Top spacing
                const SizedBox(height: 40),

                // Title
                Text(
                  'Enter Verification Code',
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
                  widget.email != null
                      ? 'Enter code that we have sent to your email ${widget.email}'
                      : 'Enter code that we have sent to your email }',
                  style: AppTextStyles.bodyLarge.copyWith(
                    color: AppColors.textLight,
                    fontSize: 16,
                    height: 1.5,
                  ),
                ),

                const SizedBox(height: 60),

                // 4-Digit Code Input with LayoutBuilder
                LayoutBuilder(
                  builder: (context, constraints) {
                    final availableWidth = constraints.maxWidth;
                    final digitWidth = (availableWidth - 30) /
                        4; // 30 = total spacing (3 gaps * 10)

                    return Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: List.generate(4, (index) {
                        return SizedBox(
                          width: digitWidth,
                          child: TextField(
                            controller: _codeControllers[index],
                            focusNode: _codeFocusNodes[index],
                            textAlign: TextAlign.center,
                            keyboardType: TextInputType.number,
                            maxLength: 1,
                            style: TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.w600,
                              color: AppColors.loginGreen,
                            ),
                            decoration: InputDecoration(
                              counterText: '',
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                                borderSide: BorderSide(
                                  color: _codeControllers[index].text.isEmpty
                                      ? AppColors.borderColor
                                      : AppColors.loginGreen,
                                  width: 2,
                                ),
                              ),
                              focusedBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                                borderSide: BorderSide(
                                  color: AppColors.loginGreen,
                                  width: 2.5,
                                ),
                              ),
                              enabledBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                                borderSide: BorderSide(
                                  color: _codeControllers[index].text.isEmpty
                                      ? AppColors.borderColor
                                      : AppColors.loginGreen,
                                  width: 2,
                                ),
                              ),
                              contentPadding:
                                  const EdgeInsets.symmetric(vertical: 12),
                            ),
                            onChanged: (value) => _onFieldChanged(value, index),
                          ),
                        );
                      }),
                    );
                  },
                ),

                const SizedBox(height: 60),

                // Verify Button
                CustomButton(
                  onPressed: _verifyCode,
                  text: 'Verify',
                  isLoading: _isLoading,
                  backgroundColor: const Color(0xFF199A8E),
                  borderRadius: 12,
                  height: 56,
                ),

                const SizedBox(height: 40),

                // Resend Code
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
                        onTap: _canResend ? _resendCode : null,
                        child: Text(
                          _canResend
                              ? 'Resend'
                              : 'Resend in $_resendTimer seconds',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: _canResend
                                ? const Color(0xFF199A8E)
                                : AppColors.textLight,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 60),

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
