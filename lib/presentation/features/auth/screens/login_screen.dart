import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/custom_button.dart';
import '../../../../core/widgets/custom_text_field.dart';
import '../../../../core/utils/app_utils.dart';
import '../../../routes/app_router.dart';
import '../model/auth_model.dart';
import '../service/auth_provider.dart';
import '../../../../core/widgets/login_success_dialog.dart';

class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  late final ProviderSubscription<AuthState> _authListener;

  bool _obscurePassword = true;

  @override
  void initState() {
    super.initState();

    _emailController.clear();
    _passwordController.clear();

    _authListener = ref.listenManual<AuthState>(
      authProvider,
      (previous, next) {
        if (!mounted) return;

        // Error handling
        if (next.errorMessage != null &&
            next.errorMessage!.isNotEmpty &&
            previous?.errorMessage != next.errorMessage) {
          AppUtils.showSnackBar(
            context,
            next.errorMessage!,
            isError: true,
          );
          ref.read(authProvider.notifier).clearError();
        }

        // Success handling — covers both email login and Google Sign-In
        if (next.isAuthenticated && previous?.isAuthenticated != true) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            _showLoginSuccessDialog();
          });
        }
      },
    );
  }

  @override
  void dispose() {
    _authListener.close();
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _login() {
    if (!_formKey.currentState!.validate()) return;

    AppUtils.hideKeyboard(context);

    ref.read(authProvider.notifier).login(
          _emailController.text.trim(),
          _passwordController.text,
        );
  }

  void _showLoginSuccessDialog() {
    // Determine display email: prefer the logged-in user's email from state
    final authState = ref.read(authProvider);
    final displayEmail = authState.user?.email ?? _emailController.text.trim();

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return LoginSuccessDialog(
          userEmail: displayEmail,
          onGoToHomePressed: () async {
            Navigator.pop(context);
            await Future.delayed(const Duration(milliseconds: 100));
            context.go(AppRoutes.home);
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

  void _onForgotPassword() {
    final email = _emailController.text.trim();
    context.push(
      AppRoutes.forgotPassword,
      extra: email.isEmpty ? null : email,
    );
  }

  /// Triggers Google Sign-In — works for both new and existing users.
  void _onGoogleSignIn() {
    AppUtils.hideKeyboard(context);
    ref.read(authProvider.notifier).loginWithGoogle();
  }

  void _onSignUp() {
    context.push(AppRoutes.signup);
  }

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authProvider);
    final isLoading = authState.isLoading;

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 60),
                  Center(
                    child: Text(
                      'Login',
                      style: AppTextStyles.heading1.copyWith(
                        fontSize: 32,
                        fontWeight: FontWeight.w700,
                        height: 1.2,
                        color: AppColors.textDark,
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Center(
                    child: Text(
                      'Sign in to continue to your account',
                      style: AppTextStyles.bodyLarge.copyWith(
                        color: AppColors.textLight,
                        fontSize: 16,
                      ),
                    ),
                  ),
                  const SizedBox(height: 48),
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
                  const SizedBox(height: 20),
                  CustomTextField(
                    controller: _passwordController,
                    hintText: 'Enter your password',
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
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Password is required';
                      }
                      if (value.length < 6) {
                        return 'Password must be at least 6 characters';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 16),
                  Align(
                    alignment: Alignment.centerRight,
                    child: TextButton(
                      onPressed: _onForgotPassword,
                      style: TextButton.styleFrom(
                        padding: EdgeInsets.zero,
                        minimumSize: const Size(50, 30),
                      ),
                      child: Text(
                        'Forgot Password?',
                        style: AppTextStyles.linkText.copyWith(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: AppColors.linkBlue,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 32),
                  CustomButton(
                    onPressed: _login,
                    text: 'Login',
                    isLoading: isLoading,
                    backgroundColor: AppColors.loginGreen,
                    borderRadius: 8,
                    height: 56,
                  ),
                  const SizedBox(height: 40),
                  Center(
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          'Don\'t have an account? ',
                          style: AppTextStyles.bodyMedium.copyWith(
                            fontSize: 14,
                            color: AppColors.textLight,
                          ),
                        ),
                        TextButton(
                          onPressed: isLoading ? null : _onSignUp,
                          style: TextButton.styleFrom(
                            padding: EdgeInsets.zero,
                            minimumSize: const Size(50, 30),
                          ),
                          child: Text(
                            'Sign Up',
                            style: AppTextStyles.linkText.copyWith(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                              color: AppColors.linkBlue,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 40),
                  Row(
                    children: [
                      const Expanded(
                        child: Divider(
                          color: AppColors.dividerColor,
                          thickness: 1,
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        child: Text(
                          'OR',
                          style: AppTextStyles.bodyMedium.copyWith(
                            color: AppColors.textLight,
                            fontSize: 14,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                      const Expanded(
                        child: Divider(
                          color: AppColors.dividerColor,
                          thickness: 1,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 32),
                  SizedBox(
                    width: double.infinity,
                    height: 56,
                    child: OutlinedButton(
                      // Disable button while any loading is in progress
                      onPressed: isLoading ? null : _onGoogleSignIn,
                      style: OutlinedButton.styleFrom(
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                        side: BorderSide(
                          color: isLoading
                              ? AppColors.borderColor.withOpacity(0.5)
                              : AppColors.borderColor,
                          width: 1.5,
                        ),
                        backgroundColor: Colors.white,
                      ),
                      child: isLoading
                          ? const SizedBox(
                              width: 24,
                              height: 24,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                const Icon(
                                  Icons.g_mobiledata_rounded,
                                  size: 32,
                                  color: Colors.red,
                                ),
                                const SizedBox(width: 12),
                                Text(
                                  'Sign in with Google',
                                  style: AppTextStyles.bodyMedium.copyWith(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w500,
                                    color: AppColors.textDark,
                                  ),
                                ),
                              ],
                            ),
                    ),
                  ),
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
