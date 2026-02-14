// lib/features/auth/presentation/screens/signup_screen.dart

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/custom_button.dart';
import '../../../../core/widgets/custom_text_field.dart';
import '../../../../core/utils/app_utils.dart';
import '../../../routes/app_router.dart';
import '../model/auth_model.dart';
import '../service/auth_provider.dart';

// ─────────────────────────────────────────────────────────────────────────────
// Static lookup data — replace IDs with your actual backend enum/FK values
// ─────────────────────────────────────────────────────────────────────────────

class _IdLabel {
  final int id;
  final String label;
  const _IdLabel(this.id, this.label);
}

const List<_IdLabel> _specializations = [
  _IdLabel(1, 'General Physician'),
  _IdLabel(2, 'Cardiologist'),
  _IdLabel(3, 'Dermatologist'),
  _IdLabel(4, 'Endocrinologist'),
  _IdLabel(5, 'Gastroenterologist'),
  _IdLabel(6, 'Gynecologist'),
  _IdLabel(7, 'Neurologist'),
  _IdLabel(8, 'Oncologist'),
  _IdLabel(9, 'Ophthalmologist'),
  _IdLabel(10, 'Orthopedic Surgeon'),
  _IdLabel(11, 'Pediatrician'),
  _IdLabel(12, 'Psychiatrist'),
  _IdLabel(13, 'Pulmonologist'),
  _IdLabel(14, 'Radiologist'),
  _IdLabel(15, 'Urologist'),
];

const List<_IdLabel> _countries = [
  _IdLabel(1, 'India'),
  _IdLabel(2, 'United States'),
  _IdLabel(3, 'United Kingdom'),
  _IdLabel(4, 'Canada'),
  _IdLabel(5, 'Australia'),
];

const List<_IdLabel> _states = [
  _IdLabel(1, 'Andhra Pradesh'),
  _IdLabel(2, 'Arunachal Pradesh'),
  _IdLabel(3, 'Assam'),
  _IdLabel(4, 'Bihar'),
  _IdLabel(5, 'Chhattisgarh'),
  _IdLabel(6, 'Goa'),
  _IdLabel(7, 'Gujarat'),
  _IdLabel(8, 'Haryana'),
  _IdLabel(9, 'Himachal Pradesh'),
  _IdLabel(10, 'Jharkhand'),
  _IdLabel(11, 'Karnataka'),
  _IdLabel(12, 'Kerala'),
  _IdLabel(13, 'Madhya Pradesh'),
  _IdLabel(14, 'Maharashtra'),
  _IdLabel(15, 'Manipur'),
  _IdLabel(16, 'Meghalaya'),
  _IdLabel(17, 'Mizoram'),
  _IdLabel(18, 'Nagaland'),
  _IdLabel(19, 'Odisha'),
  _IdLabel(20, 'Punjab'),
  _IdLabel(21, 'Rajasthan'),
  _IdLabel(22, 'Sikkim'),
  _IdLabel(23, 'Tamil Nadu'),
  _IdLabel(24, 'Telangana'),
  _IdLabel(25, 'Tripura'),
  _IdLabel(26, 'Uttar Pradesh'),
  _IdLabel(27, 'Uttarakhand'),
  _IdLabel(28, 'West Bengal'),
  _IdLabel(29, 'Delhi'),
];

// ─────────────────────────────────────────────────────────────────────────────

class SignUpScreen extends ConsumerStatefulWidget {
  const SignUpScreen({super.key});

  @override
  ConsumerState<SignUpScreen> createState() => _SignUpScreenState();
}

class _SignUpScreenState extends ConsumerState<SignUpScreen> {
  final _formKey = GlobalKey<FormState>();
  final _fullNameController = TextEditingController();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();

  // ── Dropdown selections (store integer IDs sent to API) ───────────────────
  int? _selectedSpecializationId;
  int? _selectedStateId;
  int? _selectedCountryId;

  bool _obscurePassword = true;
  bool _obscureConfirmPassword = true;
  bool _agreeToTerms = false;

  @override
  void initState() {
    super.initState();
    _fullNameController.clear();
    _emailController.clear();
    _phoneController.clear();
    _passwordController.clear();
    _confirmPasswordController.clear();
  }

  @override
  void dispose() {
    _fullNameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  void _signUp() => _doSignUp();

  Future<void> _doSignUp() async {
    if (!_formKey.currentState!.validate()) return;

    if (_passwordController.text != _confirmPasswordController.text) {
      AppUtils.showSnackBar(context, 'Passwords do not match!', isError: true);
      return;
    }

    if (!_agreeToTerms) {
      AppUtils.showSnackBar(
        context,
        'Please agree to terms & conditions',
        isError: true,
      );
      return;
    }

    AppUtils.hideKeyboard(context);

    await ref.read(authProvider.notifier).register(
          fullName: _fullNameController.text.trim(),
          email: _emailController.text.trim(),
          phone: _phoneController.text.trim(),
          password: _passwordController.text,
          specializationId: _selectedSpecializationId,
          stateId: _selectedStateId,
          countryId: _selectedCountryId,
        );
  }

  void _onGoogleSignUp() {
    AppUtils.hideKeyboard(context);
    ref.read(authProvider.notifier).loginWithGoogle();
  }

  void _togglePasswordVisibility() =>
      setState(() => _obscurePassword = !_obscurePassword);

  void _toggleConfirmPasswordVisibility() =>
      setState(() => _obscureConfirmPassword = !_obscureConfirmPassword);

  // ── Reusable styled dropdown ───────────────────────────────────────────────
  Widget _buildDropdown({
    required String hintText,
    required IconData prefixIcon,
    required int? value,
    required List<_IdLabel> items,
    required String? Function(int?) validator,
    required ValueChanged<int?> onChanged,
  }) {
    return DropdownButtonFormField<int>(
      value: value,
      validator: validator,
      onChanged: onChanged,
      isExpanded: true,
      icon: const Icon(Icons.keyboard_arrow_down_rounded, size: 20),
      decoration: InputDecoration(
        hintText: hintText,
        hintStyle: TextStyle(color: AppColors.textHint, fontSize: 14),
        prefixIcon: Icon(prefixIcon, color: AppColors.textHint, size: 20),
        filled: true,
        fillColor: Colors.white,
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(color: AppColors.borderColor, width: 1),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(color: AppColors.borderColor, width: 1),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(color: AppColors.loginGreen, width: 1.5),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(color: Colors.red, width: 1),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(color: Colors.red, width: 1.5),
        ),
      ),
      items: items
          .map((e) => DropdownMenuItem<int>(
                value: e.id,
                child: Text(
                  e.label,
                  style:
                      const TextStyle(fontSize: 14, color: Color(0xFF1A1A1A)),
                ),
              ))
          .toList(),
    );
  }

  @override
  Widget build(BuildContext context) {
    ref.listen<AuthState>(authProvider, (previous, next) {
      if (next.errorMessage != null &&
          next.errorMessage != previous?.errorMessage) {
        AppUtils.showSnackBar(context, next.errorMessage!, isError: true);
      }

      // ✅ REGISTER SUCCESS → OTP SCREEN
      if (next.registrationSuccess && previous?.registrationSuccess != true) {
        context.go(
          AppRoutes.otpScreen,
          extra: {
            'email': _emailController.text.trim(),
            'fullName': _fullNameController.text.trim(),
            'phone': _phoneController.text.trim(),
          },
        );
        ref.read(authProvider.notifier).resetRegistrationSuccess();
      }

      // ✅ GOOGLE SIGN-UP SUCCESS → HOME
      if (next.isAuthenticated && previous?.isAuthenticated != true) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          context.go(AppRoutes.home);
        });
      }
    });

    final authState = ref.watch(authProvider);
    final isLoading = authState.isLoading;

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Column(
              children: [
                const SizedBox(height: 20),
                Text(
                  'Sign Up',
                  textAlign: TextAlign.center,
                  style: AppTextStyles.heading1.copyWith(
                    fontSize: 32,
                    fontWeight: FontWeight.w700,
                    height: 1.2,
                    color: AppColors.textDark,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Create your account to get started',
                  textAlign: TextAlign.center,
                  style: AppTextStyles.bodyLarge.copyWith(
                    color: AppColors.textLight,
                    fontSize: 16,
                  ),
                ),
                const SizedBox(height: 40),
                Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // ── Full Name ──────────────────────────────────────
                      CustomTextField(
                        controller: _fullNameController,
                        hintText: 'Enter your full name',
                        prefixIcon: Icons.person_outline,
                        keyboardType: TextInputType.name,
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'Full name is required';
                          }
                          if (value.length < 2) return 'Enter a valid name';
                          return null;
                        },
                      ),
                      const SizedBox(height: 20),

                      // ── Email ──────────────────────────────────────────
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

                      // ── Phone ──────────────────────────────────────────
                      CustomTextField(
                        controller: _phoneController,
                        hintText: 'Enter your phone number',
                        prefixIcon: Icons.phone_outlined,
                        keyboardType: TextInputType.phone,
                        inputFormatters: [
                          FilteringTextInputFormatter.digitsOnly,
                          LengthLimitingTextInputFormatter(10),
                        ],
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'Phone number is required';
                          }
                          if (!AppUtils.isValidPhone(value)) {
                            return 'Enter a valid 10-digit phone number';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 20),

                      // ── Specialization Dropdown ────────────────────────
                      _buildDropdown(
                        hintText: 'Select specialization',
                        prefixIcon: Icons.medical_services_outlined,
                        value: _selectedSpecializationId,
                        items: _specializations,
                        validator: (val) =>
                            val == null ? 'Specialization is required' : null,
                        onChanged: (val) =>
                            setState(() => _selectedSpecializationId = val),
                      ),
                      const SizedBox(height: 20),

                      // ── Country Dropdown ───────────────────────────────
                      _buildDropdown(
                        hintText: 'Select country',
                        prefixIcon: Icons.public_outlined,
                        value: _selectedCountryId,
                        items: _countries,
                        validator: (val) =>
                            val == null ? 'Country is required' : null,
                        onChanged: (val) {
                          setState(() {
                            _selectedCountryId = val;
                            _selectedStateId =
                                null; // reset state on country change
                          });
                        },
                      ),
                      const SizedBox(height: 20),

                      // ── State Dropdown ─────────────────────────────────
                      _buildDropdown(
                        hintText: 'Select state',
                        prefixIcon: Icons.map_outlined,
                        value: _selectedStateId,
                        items: _states,
                        validator: (val) =>
                            val == null ? 'State is required' : null,
                        onChanged: (val) =>
                            setState(() => _selectedStateId = val),
                      ),
                      const SizedBox(height: 20),

                      // ── Password ───────────────────────────────────────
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
                          if (!AppUtils.isValidPassword(value)) {
                            return 'Password must contain at least 1 uppercase letter,\n'
                                '1 number, 1 special character and be 6+ characters long';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 20),

                      // ── Confirm Password ───────────────────────────────
                      CustomTextField(
                        controller: _confirmPasswordController,
                        hintText: 'Confirm your password',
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
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'Please confirm your password';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 20),

                      // ── Terms & Conditions ─────────────────────────────
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Transform.scale(
                            scale: 0.9,
                            child: Checkbox(
                              value: _agreeToTerms,
                              onChanged: (value) {
                                setState(() {
                                  _agreeToTerms = value ?? false;
                                });
                              },
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(4),
                              ),
                              side: const BorderSide(
                                color: AppColors.borderColor,
                                width: 1.5,
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Padding(
                              padding: const EdgeInsets.only(top: 12),
                              child: RichText(
                                text: TextSpan(
                                  text: 'I agree to the ',
                                  style: AppTextStyles.bodyMedium.copyWith(
                                    fontSize: 14,
                                    color: AppColors.textLight,
                                  ),
                                  children: [
                                    TextSpan(
                                      text: 'Terms & Conditions',
                                      style: AppTextStyles.bodyMedium.copyWith(
                                        fontSize: 14,
                                        color: AppColors.linkBlue,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                    const TextSpan(
                                      text: ' and ',
                                      style: TextStyle(
                                        fontSize: 14,
                                        color: Color(0xFF666666),
                                      ),
                                    ),
                                    TextSpan(
                                      text: 'Privacy Policy',
                                      style: AppTextStyles.bodyMedium.copyWith(
                                        fontSize: 14,
                                        color: AppColors.linkBlue,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 32),

                      // ── Sign Up Button ─────────────────────────────────
                      CustomButton(
                        onPressed: _signUp,
                        text: 'Sign Up',
                        isLoading: isLoading,
                        backgroundColor: AppColors.loginGreen,
                        borderRadius: 8,
                        height: 56,
                      ),
                      const SizedBox(height: 40),

                      // ── Already have account ───────────────────────────
                      Center(
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              'Already have an account? ',
                              style: AppTextStyles.bodyMedium.copyWith(
                                fontSize: 14,
                                color: AppColors.textLight,
                              ),
                            ),
                            TextButton(
                              onPressed: () {
                                if (context.canPop()) context.pop();
                              },
                              style: TextButton.styleFrom(
                                padding: EdgeInsets.zero,
                                minimumSize: const Size(50, 30),
                              ),
                              child: Text(
                                'Login',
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

                      // ── OR Divider ─────────────────────────────────────
                      Row(
                        children: [
                          Expanded(
                            child: Divider(
                                color: AppColors.dividerColor, thickness: 1),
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
                          Expanded(
                            child: Divider(
                                color: AppColors.dividerColor, thickness: 1),
                          ),
                        ],
                      ),
                      const SizedBox(height: 32),

                      // ── Google Sign-Up ─────────────────────────────────
                      SizedBox(
                        width: double.infinity,
                        height: 56,
                        child: OutlinedButton(
                          onPressed: isLoading ? null : _onGoogleSignUp,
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
                                  child:
                                      CircularProgressIndicator(strokeWidth: 2),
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
                                      'Sign up with Google',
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
              ],
            ),
          ),
        ),
      ),
    );
  }
}
