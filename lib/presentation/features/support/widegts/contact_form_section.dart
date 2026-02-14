import 'package:flutter/material.dart';
import '../../../../core/utils/app_utils.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/custom_button.dart';

class ContactFormSection extends StatefulWidget {
  final GlobalKey<FormState> formKey;
  final TextEditingController nameController;
  final TextEditingController emailController;
  final TextEditingController subjectController;
  final TextEditingController messageController;
  final String selectedCategory;
  final List<String> categories;
  final ValueChanged<String> onCategoryChanged;
  final VoidCallback onSubmit;
  final bool isSubmitting;

  const ContactFormSection({
    Key? key,
    required this.formKey,
    required this.nameController,
    required this.emailController,
    required this.subjectController,
    required this.messageController,
    required this.selectedCategory,
    required this.categories,
    required this.onCategoryChanged,
    required this.onSubmit,
    required this.isSubmitting,
  }) : super(key: key);

  @override
  State<ContactFormSection> createState() => _ContactFormSectionState();
}

class _ContactFormSectionState extends State<ContactFormSection> {
  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required String hintText,
    required FormFieldValidator<String> validator,
    required IconData icon,
    TextInputType keyboardType = TextInputType.text,
    int maxLines = 1,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: AppTextStyles.textFieldLabel.copyWith(
            color: AppColors.textDark,
          ),
        ),
        const SizedBox(height: 8),
        TextFormField(
          controller: controller,
          validator: validator,
          keyboardType: keyboardType,
          maxLines: maxLines,
          style: AppTextStyles.textFieldHint.copyWith(
            color: AppColors.textDark,
            fontSize: 14,
          ),
          decoration: InputDecoration(
            hintText: hintText,
            hintStyle: AppTextStyles.textFieldHint,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: const BorderSide(color: AppColors.borderColor),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: const BorderSide(color: AppColors.borderColor),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: const BorderSide(color: AppColors.loginGreen),
            ),
            errorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: const BorderSide(color: AppColors.error),
            ),
            prefixIcon: Icon(icon, color: AppColors.textHint),
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 12,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildCategoryDropdown() {
    return Container(
      height: 52,
      decoration: BoxDecoration(
        border: Border.all(color: AppColors.borderColor),
        borderRadius: BorderRadius.circular(8),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 12),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: widget.selectedCategory,
          isExpanded: true,
          icon: Icon(Icons.arrow_drop_down, color: AppColors.loginGreen),
          style: AppTextStyles.bodyMedium.copyWith(
            color: AppColors.textDark,
          ),
          onChanged: (String? newValue) {
            if (newValue != null) {
              widget.onCategoryChanged(newValue);
            }
          },
          items: widget.categories.map<DropdownMenuItem<String>>((String value) {
            return DropdownMenuItem<String>(
              value: value,
              child: Text(
                value,
                style: AppTextStyles.bodyMedium.copyWith(
                  color: AppColors.textDark,
                ),
              ),
            );
          }).toList(),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(
              Icons.email,
              color: AppColors.loginGreen,
              size: 24,
            ),
            const SizedBox(width: 8),
            Text(
              'Send us a message',
              style: AppTextStyles.heading2.copyWith(
                fontSize: 18,
                color: AppColors.textDark,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Text(
          'Fill out the form below and we\'ll get back to you',
          style: AppTextStyles.bodyMedium.copyWith(
            color: AppColors.textLight,
          ),
        ),
        const SizedBox(height: 20),
        
        Form(
          key: widget.formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Full Name Field
              _buildTextField(
                controller: widget.nameController,
                label: 'Full Name',
                hintText: 'Enter your full name',
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Full name is required';
                  }
                  return null;
                },
                icon: Icons.person_outline,
              ),
              const SizedBox(height: 16),
              
              // Email Field
              _buildTextField(
                controller: widget.emailController,
                label: 'Email Address',
                hintText: 'Enter your email address',
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Email is required';
                  }
                  if (!AppUtils.isValidEmail(value)) {
                    return 'Please enter a valid email';
                  }
                  return null;
                },
                icon: Icons.email_outlined,
                keyboardType: TextInputType.emailAddress,
              ),
              const SizedBox(height: 20),
              
              // Category Dropdown
              Text(
                'Category',
                style: AppTextStyles.textFieldLabel.copyWith(
                  color: AppColors.textDark,
                ),
              ),
              const SizedBox(height: 8),
              _buildCategoryDropdown(),
              const SizedBox(height: 20),
              
              // Subject Field
              _buildTextField(
                controller: widget.subjectController,
                label: 'Subject',
                hintText: 'Enter subject',
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Subject is required';
                  }
                  return null;
                },
                icon: Icons.subject_outlined,
              ),
              const SizedBox(height: 16),
              
              // Message Field
              _buildTextField(
                controller: widget.messageController,
                label: 'Message',
                hintText: 'Enter your message here...',
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Message is required';
                  }
                  if (value.length < 10) {
                    return 'Message should be at least 10 characters';
                  }
                  return null;
                },
                icon: Icons.message_outlined,
                maxLines: 5,
              ),
              const SizedBox(height: 30),
              
              // Submit Button
              CustomButton(
                onPressed: widget.onSubmit,
                text: 'Submit Request',
                isLoading: widget.isSubmitting,
                width: double.infinity,
              ),
            ],
          ),
        ),
      ],
    );
  }
}