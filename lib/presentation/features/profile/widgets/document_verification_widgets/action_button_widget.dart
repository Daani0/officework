import 'package:flutter/material.dart';
import '../../../../../core/constants/Responsive_utils.dart';
import '../../widgets/profile_screen_widgets/update_profile_button.dart';

class ActionButtonsSection extends StatelessWidget {
  final bool isLoading;
  final bool isEditMode;
  final bool isDocumentsSubmitted;
  final bool isVerified; // NEW: verification status
  final bool hasRecord;
  final bool allUploaded;
  final Future<void> Function() onSubmitDocuments;
  final Future<void> Function() onSaveClinicInfo;
  final void Function(bool value) onToggleEditMode;
  final VoidCallback onCancelEdit;

  const ActionButtonsSection({
    super.key,
    required this.isLoading,
    required this.isEditMode,
    required this.isDocumentsSubmitted,
    required this.isVerified, // NEW: required parameter
    required this.hasRecord,
    required this.allUploaded,
    required this.onSubmitDocuments,
    required this.onSaveClinicInfo,
    required this.onToggleEditMode,
    required this.onCancelEdit,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // Submit Documents Button
        if (!hasRecord || (hasRecord && !allUploaded))
          SizedBox(
            width: double.infinity,
            height: ResponsiveUtils.isDesktop(context)
                ? 52
                : ResponsiveUtils.isTablet(context)
                    ? 50
                    : 48,
            child: isLoading
                ? const Center(
                    child: CircularProgressIndicator(),
                  )
                : UpdateProfileButton(
                    title: hasRecord
                        ? 'Upload Missing Documents'
                        : 'Submit Documents',
                    onPressed: allUploaded ? onSubmitDocuments : null,
                    color: allUploaded ? Colors.blue : Colors.grey,
                  ),
          ),

        // Save Clinic Info Button (only show if verified)
        if (isEditMode && isVerified) ...[
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            height: ResponsiveUtils.isDesktop(context)
                ? 52
                : ResponsiveUtils.isTablet(context)
                    ? 50
                    : 48,
            child: isLoading
                ? const Center(
                    child: CircularProgressIndicator(),
                  )
                : UpdateProfileButton(
                    title: 'Save Clinic Information',
                    onPressed: onSaveClinicInfo,
                    color: Colors.green,
                  ),
          ),
        ],

        // Edit Clinic Info Button (only show if verified, not in edit mode, and documents submitted)
        if (!isEditMode && isDocumentsSubmitted && isVerified) ...[
          SizedBox(
            width: double.infinity,
            height: ResponsiveUtils.isDesktop(context)
                ? 52
                : ResponsiveUtils.isTablet(context)
                    ? 50
                    : 48,
            child: OutlinedButton(
              onPressed: () => onToggleEditMode(true),
              style: OutlinedButton.styleFrom(
                side: const BorderSide(color: Colors.blue),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(
                    ResponsiveUtils.radius(
                      context,
                      mobile: 8,
                      tablet: 10,
                      desktop: 12,
                    ),
                  ),
                ),
              ),
              child: Text(
                'Edit Clinic Information',
                style: TextStyle(
                  color: Colors.blue,
                  fontSize: ResponsiveUtils.sp(context, 14),
                ),
              ),
            ),
          ),
          const SizedBox(height: 16),
          Text(
            'Documents are already submitted and cannot be changed.',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: Colors.grey,
              fontSize: ResponsiveUtils.sp(context, 12),
            ),
          ),
        ],

        // Show verification pending message (documents submitted but not verified)
        if (isDocumentsSubmitted && !isVerified) ...[
          const SizedBox(height: 16),
          Container(
            padding: EdgeInsets.symmetric(
              horizontal: ResponsiveUtils.isMobile(context) ? 16 : 20,
              vertical: 12,
            ),
            decoration: BoxDecoration(
              color: Colors.orange.shade50,
              borderRadius: BorderRadius.circular(
                ResponsiveUtils.radius(
                  context,
                  mobile: 12,
                  tablet: 14,
                  desktop: 16,
                ),
              ),
              border: Border.all(color: Colors.orange),
            ),
            child: Row(
              children: [
                Icon(
                  Icons.schedule,
                  color: Colors.orange,
                  size: ResponsiveUtils.iconSize(
                    context,
                    mobile: 24,
                    tablet: 26,
                    desktop: 28,
                  ),
                ),
                SizedBox(width: ResponsiveUtils.isMobile(context) ? 12 : 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Awaiting Verification',
                        style: TextStyle(
                          color: Colors.orange.shade800,
                          fontWeight: FontWeight.bold,
                          fontSize: ResponsiveUtils.sp(context, 15),
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Your documents are under review. Clinic information can be edited once verified.',
                        style: TextStyle(
                          color: Colors.orange.shade700,
                          fontSize: ResponsiveUtils.sp(context, 12),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],

        // Cancel Button (only show if verified and in edit mode)
        if (isEditMode && isVerified) ...[
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            height: ResponsiveUtils.isDesktop(context)
                ? 52
                : ResponsiveUtils.isTablet(context)
                    ? 50
                    : 48,
            child: OutlinedButton(
              onPressed: onCancelEdit,
              style: OutlinedButton.styleFrom(
                side: const BorderSide(color: Colors.grey),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(
                    ResponsiveUtils.radius(
                      context,
                      mobile: 8,
                      tablet: 10,
                      desktop: 12,
                    ),
                  ),
                ),
              ),
              child: Text(
                'Cancel',
                style: TextStyle(
                  color: Colors.grey,
                  fontSize: ResponsiveUtils.sp(context, 14),
                ),
              ),
            ),
          ),
        ],
      ],
    );
  }
}
