import 'package:doctor_app/core/constants/sharedPref.dart';
import 'package:doctor_app/presentation/routes/app_router.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../../core/utils/app_utils.dart';
import '../../../../core/theme/app_theme.dart';

import '../controller/support_controller.dart';
import '../models/support_model.dart';
import '../widegts/call_support_section.dart';
import '../widegts/contact_form_section.dart';
import '../widegts/support_header_section.dart';

class SupportScreen extends ConsumerStatefulWidget {
  const SupportScreen({super.key});

  @override
  ConsumerState<SupportScreen> createState() => _SupportScreenState();
}

class _SupportScreenState extends ConsumerState<SupportScreen> {
  final _formKey = GlobalKey<FormState>();

  late final TextEditingController _nameController;
  late final TextEditingController _emailController;
  final _subjectController = TextEditingController();
  final _messageController = TextEditingController();

  String _selectedCategory = 'General Inquiry';
  final List<String> _categories = [
    'General Inquiry',
    'Technical Issue',
    'Billing Question',
    'Feature Request',
    'Bug Report',
    'Other',
  ];
  final String _primarySupportNumber = '+91 9892788592';

  @override
  void initState() {
    super.initState();

    _nameController = TextEditingController();
    _emailController = TextEditingController();

    _loadUserDetails();
  }

  Future<void> _loadUserDetails() async {
    final fullName = await SharedPrefHelper.getUserName();
    final email = await SharedPrefHelper.getUserEmail();

    if (!mounted) return;

    _nameController.text = fullName ?? '';
    _emailController.text = email ?? '';
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _subjectController.dispose();
    _messageController.dispose();
    super.dispose();
  }

  Future<void> _submitRequest() async {
    AppUtils.hideKeyboard(context);

    if (!(_formKey.currentState?.validate() ?? false)) return;

    final nameParts = _nameController.text.trim().split(" ");
    final firstName = nameParts.isNotEmpty ? nameParts.first : "";
    final lastName = nameParts.length > 1 ? nameParts.sublist(1).join(" ") : "";

    final form = ContactFormModel(
      firstName: firstName,
      lastName: lastName,
      email: _emailController.text.trim(),
      phone: "", // Add phone field later if needed
      subject: "[$_selectedCategory] ${_subjectController.text.trim()}",
      message: _messageController.text.trim(),
      subscribeToNewsletter: false,
    );

    await ref.read(supportControllerProvider.notifier).submitForm(form);

    final state = ref.read(supportControllerProvider);

    state.when(
      data: (_) {
        AppUtils.showSuccessDialog(
          context,
          'Support request submitted successfully! Our team will respond within 24 hours.',
        );

        _formKey.currentState?.reset();
        _nameController.clear();
        _emailController.clear();
        _subjectController.clear();
        _messageController.clear();

        setState(() {
          _selectedCategory = 'General Inquiry';
        });
      },
      error: (e, _) {
        AppUtils.showSnackBar(
          context,
          'Failed to submit request. Please try again.',
          isError: true,
        );
      },
      loading: () {},
    );
  }

  Future<void> _callSupport(String phoneNumber) async {
    final cleanedNumber = phoneNumber.replaceAll(RegExp(r'[^\d+]'), '');
    final url = 'tel:$cleanedNumber';

    try {
      if (await canLaunchUrl(Uri.parse(url))) {
        await launchUrl(Uri.parse(url));
      } else {
        AppUtils.showErrorDialog(
          context,
          'Could not launch phone app. Please check if your device supports phone calls.',
        );
      }
    } catch (e) {
      AppUtils.showErrorDialog(
        context,
        'Failed to make call: ${e.toString()}',
      );
    }
  }

  Widget _buildOrDivider() {
    return Row(
      children: [
        Expanded(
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
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        Expanded(
          child: Divider(
            color: AppColors.dividerColor,
            thickness: 1,
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final supportState = ref.watch(supportControllerProvider);
    final isSubmitting = supportState.isLoading;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Help & Support',
          style: AppTextStyles.heading1.copyWith(
            color: Colors.white,
            fontSize: 20,
          ),
        ),
        backgroundColor: AppColors.loginGreen,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () {
            context.go(
              AppRoutes.home,
              extra: 2,
            );
          },
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SupportHeaderSection(),
            const SizedBox(height: 30),
            CallSupportSection(
              primarySupportNumber: _primarySupportNumber,
              onCallTap: () => _callSupport(_primarySupportNumber),
            ),
            const SizedBox(height: 30),
            _buildOrDivider(),
            const SizedBox(height: 30),
            ContactFormSection(
              formKey: _formKey,
              nameController: _nameController,
              emailController: _emailController,
              subjectController: _subjectController,
              messageController: _messageController,
              selectedCategory: _selectedCategory,
              categories: _categories,
              onCategoryChanged: (value) {
                setState(() {
                  _selectedCategory = value;
                });
              },
              onSubmit: _submitRequest,
              isSubmitting: isSubmitting,
            ),
            if (supportState.hasError) ...[
              const SizedBox(height: 16),
              Text(
                'Something went wrong. Please try again later.',
                style: AppTextStyles.bodySmall.copyWith(color: Colors.red),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
