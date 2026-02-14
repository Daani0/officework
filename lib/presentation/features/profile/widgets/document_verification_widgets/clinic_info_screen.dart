import 'package:flutter/material.dart';
import '../../../../../core/constants/Responsive_utils.dart';
import '../../widgets/verification_screen_widgets/edit_button.dart';
import '../../widgets/verification_screen_widgets/clinic_info_field.dart';

class ClinicInfoSection extends StatelessWidget {
  final GlobalKey<FormState> formKey;
  final bool isEditMode;
  final bool isVerified; // NEW: verification status
  final TextEditingController clinicNameController;
  final TextEditingController addressController;
  // final TextEditingController feesController;
  final TextEditingController contactController;
  // final TextEditingController registrationNoController;
  // final TextEditingController councilController;
  final VoidCallback onToggleEditMode;

  const ClinicInfoSection({
    super.key,
    required this.formKey,
    required this.isEditMode,
    required this.isVerified, // NEW: required parameter
    required this.clinicNameController,
    required this.addressController,
    // required this.feesController,
    required this.contactController,
    // required this.registrationNoController,
    // required this.councilController,
    required this.onToggleEditMode,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              "Clinic information",
              style: TextStyle(
                fontSize: ResponsiveUtils.sp(context, 18),
                fontWeight: FontWeight.bold,
              ),
            ),
            // Only show edit button if verified and not in edit mode
            if (isVerified && !isEditMode) EditButton(onTap: onToggleEditMode),
          ],
        ),

        const SizedBox(height: 20),

        // Show lock message if not verified
        if (!isVerified)
          Container(
            padding: EdgeInsets.symmetric(
              horizontal: ResponsiveUtils.isMobile(context) ? 12 : 16,
              vertical: 10,
            ),
            margin: const EdgeInsets.only(bottom: 16),
            decoration: BoxDecoration(
              color: Colors.orange.shade50,
              borderRadius: BorderRadius.circular(
                ResponsiveUtils.radius(
                  context,
                  mobile: 10,
                  tablet: 12,
                  desktop: 14,
                ),
              ),
              border: Border.all(color: Colors.orange),
            ),
            child: Row(
              children: [
                Icon(
                  Icons.lock_outline,
                  color: Colors.orange,
                  size: ResponsiveUtils.iconSize(
                    context,
                    mobile: 20,
                    tablet: 22,
                    desktop: 24,
                  ),
                ),
                SizedBox(width: ResponsiveUtils.isMobile(context) ? 10 : 12),
                Expanded(
                  child: Text(
                    'Clinic information can only be edited after document verification',
                    style: TextStyle(
                      color: Colors.orange.shade800,
                      fontWeight: FontWeight.w500,
                      fontSize: ResponsiveUtils.sp(context, 13),
                    ),
                  ),
                ),
              ],
            ),
          ),
        const SizedBox(height: 16),

        ClinicInfoField(
          label: "Hospital/clinic/Lab name",
          hint: "Enter clinic name",
          controller: clinicNameController,
          readOnly: !isEditMode || !isVerified, // Lock if not verified
          validator: (value) =>
              value!.isEmpty ? "Clinic name is required" : null,
        ),
        const SizedBox(height: 16),
        ClinicInfoField(
          label: "Hospital/clinic/Lab address",
          hint: "Enter clinic address",
          controller: addressController,
          readOnly: !isEditMode || !isVerified, // Lock if not verified
          validator: (value) => value!.isEmpty ? "Address is required" : null,
        ),
        const SizedBox(height: 16),
        // ClinicInfoField(
        //   label: "Clinic Fees",
        //   hint: "Enter fees",
        //   controller: feesController,
        //   readOnly: !isEditMode || !isVerified, // Lock if not verified
        //   keyboardType: TextInputType.number,
        //   validator: (value) {
        //     if (value!.isEmpty) return "Fees is required";
        //     if (double.tryParse(value) == null) {
        //       return "Enter valid amount";
        //     }
        //     return null;
        //   },
        // ),
        // const SizedBox(height: 16),
        ClinicInfoField(
          label: "Hospital/clinic/Lab Contact no.",
          hint: "Enter contact number",
          controller: contactController,
          readOnly: !isEditMode || !isVerified, // Lock if not verified
          keyboardType: TextInputType.phone,
          validator: (value) {
            if (value!.isEmpty) return "Contact is required";
            if (value.length < 10) {
              return "Enter valid contact number";
            }
            return null;
          },
        ),
        // const SizedBox(height: 16),
        // ClinicInfoField(
        //   label: "Registration No.",
        //   hint: "Enter registration number",
        //   controller: registrationNoController,
        //   readOnly: !isEditMode || !isVerified, // Lock if not verified
        //   validator: (value) =>
        //       value!.isEmpty ? "Registration no. required" : null,
        // ),
        // const SizedBox(height: 16),
        // ClinicInfoField(
        //   label: "Registration Council",
        //   hint: "Enter council name",
        //   controller: councilController,
        //   readOnly: !isEditMode || !isVerified, // Lock if not verified
        //   validator: (value) =>
        //       value!.isEmpty ? "Council name required" : null,
        // ),
      ],
    );
  }
}
