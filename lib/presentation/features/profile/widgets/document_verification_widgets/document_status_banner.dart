import 'package:flutter/material.dart';
import '../../../../../core/constants/Responsive_utils.dart';
import '../../models/healthcare_document_model.dart';

class DocumentStatusBanner extends StatelessWidget {
  final HealthcareDocumentModel? document;
  final bool isDocumentsSubmitted;
  final bool hasRecord;
  final bool hasUploads;
  final bool allUploaded;

  const DocumentStatusBanner({
    super.key,
    required this.document,
    required this.isDocumentsSubmitted,
    required this.hasRecord,
    required this.hasUploads,
    required this.allUploaded,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // Submitted Status
        if (isDocumentsSubmitted)
          _buildStatusContainer(
            context: context,
            color: Colors.blue.shade50,
            borderColor: Colors.blue,
            icon: Icons.lock,
            iconColor: Colors.blue,
            title: 'Documents Submitted',
            subtitle: 'Documents cannot be changed once submitted.',
          ),

        // Verified Status
        if (document != null && document!.isVerified)
          _buildStatusContainer(
            context: context,
            color: Colors.green.shade50,
            borderColor: Colors.green,
            icon: Icons.verified,
            iconColor: Colors.green,
            title: 'Your documents have been verified and approved',
            subtitle: null,
          ),

        // Pending Verification
        if (document != null && !document!.isVerified && isDocumentsSubmitted)
          _buildStatusContainer(
            context: context,
            color: Colors.orange.shade50,
            borderColor: Colors.orange,
            icon: Icons.pending,
            iconColor: Colors.orange,
            title: 'Your documents are under review',
            subtitle: null,
          ),

        // Partial Upload Status
        if (hasRecord && !allUploaded)
          _buildStatusContainer(
            context: context,
            color: Colors.blue.shade50,
            borderColor: Colors.blue,
            icon: Icons.info,
            iconColor: Colors.blue,
            title: 'Documents Partially Uploaded',
            subtitle: hasUploads
                ? 'Some documents are already uploaded. Please upload the remaining documents.'
                : 'No documents uploaded yet. All documents are mandatory.',
          ),

        // Upload Progress (only show if no record exists)
        if (!hasRecord)
          Container(
            padding: EdgeInsets.symmetric(
              horizontal: ResponsiveUtils.isMobile(context) ? 16 : 20,
              vertical: 12,
            ),
            margin: const EdgeInsets.only(bottom: 16),
            decoration: BoxDecoration(
              color: allUploaded ? Colors.green.shade50 : Colors.yellow.shade50,
              borderRadius: BorderRadius.circular(
                ResponsiveUtils.radius(
                  context,
                  mobile: 12,
                  tablet: 14,
                  desktop: 16,
                ),
              ),
              border: Border.all(
                color: allUploaded ? Colors.green : Colors.orange,
              ),
            ),
            child: Row(
              children: [
                Icon(
                  allUploaded ? Icons.check_circle : Icons.warning,
                  color: allUploaded ? Colors.green : Colors.orange,
                  size: ResponsiveUtils.iconSize(
                    context,
                    mobile: 24,
                    tablet: 26,
                    desktop: 28,
                  ),
                ),
                SizedBox(width: ResponsiveUtils.isMobile(context) ? 12 : 16),
                Expanded(
                  child: Text(
                    allUploaded
                        ? 'All documents uploaded ✓ Ready to submit'
                        : 'All documents are mandatory. \nMax file size: 1MB. Supported: JPG, PNG, PDF',
                    style: TextStyle(
                      color: allUploaded
                          ? Colors.green.shade800
                          : Colors.orange.shade800,
                      fontWeight: FontWeight.w500,
                      fontSize: ResponsiveUtils.sp(context, 14),
                    ),
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }

  Widget _buildStatusContainer({
    required BuildContext context,
    required Color color,
    required Color borderColor,
    required IconData icon,
    required Color iconColor,
    required String title,
    required String? subtitle,
  }) {
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: ResponsiveUtils.isMobile(context) ? 16 : 20,
        vertical: 12,
      ),
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(
          ResponsiveUtils.radius(
            context,
            mobile: 12,
            tablet: 14,
            desktop: 16,
          ),
        ),
        border: Border.all(color: borderColor),
      ),
      child: Row(
        children: [
          Icon(
            icon,
            color: iconColor,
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
                  title,
                  style: TextStyle(
                    color: borderColor,
                    fontWeight: FontWeight.bold,
                    fontSize:
                        ResponsiveUtils.sp(context, subtitle != null ? 16 : 15),
                  ),
                ),
                if (subtitle != null) ...[
                  const SizedBox(height: 4),
                  Text(
                    subtitle,
                    style: TextStyle(
                      color: borderColor.withOpacity(0.8),
                      fontSize: ResponsiveUtils.sp(context, 12),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
