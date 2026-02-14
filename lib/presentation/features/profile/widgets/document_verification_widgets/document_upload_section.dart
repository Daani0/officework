import 'package:flutter/material.dart';
import '../../../../../core/constants/Responsive_utils.dart';
import '../../widgets/verification_screen_widgets/document_upload_card.dart';

class DocumentUploadSection extends StatelessWidget {
  final String? idProofBase64;
  final String? healthcareLicenseBase64;
  final String? clinicLicenseBase64;
  final String? qualificationDocumentBase64;
  final bool isIdProofLocked;
  final bool isHealthcareLicenseLocked;
  final bool isClinicLicenseLocked;
  final bool isQualificationLocked;
  final Future<void> Function({
    required Function(String?) onUploadComplete,
    required String documentType,
    required bool isLocked,
  }) onUploadFile;
  final void Function({
    required Function() onRemove,
    required String documentType,
  }) onRemoveFile;
  final Function(String?) onIdProofUpdated;
  final Function(String?) onHealthcareLicenseUpdated;
  final Function(String?) onClinicLicenseUpdated;
  final Function(String?) onQualificationUpdated;
  final VoidCallback onSetState;

  const DocumentUploadSection({
    super.key,
    required this.idProofBase64,
    required this.healthcareLicenseBase64,
    required this.clinicLicenseBase64,
    required this.qualificationDocumentBase64,
    required this.isIdProofLocked,
    required this.isHealthcareLicenseLocked,
    required this.isClinicLicenseLocked,
    required this.isQualificationLocked,
    required this.onUploadFile,
    required this.onRemoveFile,
    required this.onIdProofUpdated,
    required this.onHealthcareLicenseUpdated,
    required this.onClinicLicenseUpdated,
    required this.onQualificationUpdated,
    required this.onSetState,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          "ID verification",
          style: TextStyle(
            fontSize: ResponsiveUtils.sp(context, 18),
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 15),
        Column(
          children: [
            DocumentUploadcard(
              title: "ID like (adhar card, pan card, driving license)",
              isUploaded: idProofBase64 != null && idProofBase64!.isNotEmpty,
              isLocked: isIdProofLocked,
              onUpload: () => onUploadFile(
                onUploadComplete: (base64) {
                  onIdProofUpdated(base64);
                  onSetState();
                },
                documentType: "ID Proof",
                isLocked: isIdProofLocked,
              ),
              onRemove: () => onRemoveFile(
                onRemove: () {
                  onIdProofUpdated(null);
                  onSetState();
                },
                documentType: "ID Proof",
              ),
            ),
            DocumentUploadcard(
              title:
                  "Doctor License issued by bodies like NMC or State Medical Councils",
              isUploaded: healthcareLicenseBase64 != null &&
                  healthcareLicenseBase64!.isNotEmpty,
              isLocked: isHealthcareLicenseLocked,
              onUpload: () => onUploadFile(
                onUploadComplete: (base64) {
                  onHealthcareLicenseUpdated(base64);
                  onSetState();
                },
                documentType: "Doctor License",
                isLocked: isHealthcareLicenseLocked,
              ),
              onRemove: () => onRemoveFile(
                onRemove: () {
                  onHealthcareLicenseUpdated(null);
                  onSetState();
                },
                documentType: "Doctor License",
              ),
            ),
            DocumentUploadcard(
              title:
                  "Clinic License mandatory Clinical Establishment Registration",
              isUploaded: clinicLicenseBase64 != null &&
                  clinicLicenseBase64!.isNotEmpty,
              isLocked: isClinicLicenseLocked,
              onUpload: () => onUploadFile(
                onUploadComplete: (base64) {
                  onClinicLicenseUpdated(base64);
                  onSetState();
                },
                documentType: "Clinic License",
                isLocked: isClinicLicenseLocked,
              ),
              onRemove: () => onRemoveFile(
                onRemove: () {
                  onClinicLicenseUpdated(null);
                  onSetState();
                },
                documentType: "Clinic License",
              ),
            ),
            DocumentUploadcard(
              title: "Qualification (degree, certificate, internship)",
              isUploaded: qualificationDocumentBase64 != null &&
                  qualificationDocumentBase64!.isNotEmpty,
              isLocked: isQualificationLocked,
              onUpload: () => onUploadFile(
                onUploadComplete: (base64) {
                  onQualificationUpdated(base64);
                  onSetState();
                },
                documentType: "Qualification Document",
                isLocked: isQualificationLocked,
              ),
              onRemove: () => onRemoveFile(
                onRemove: () {
                  onQualificationUpdated(null);
                  onSetState();
                },
                documentType: "Qualification Document",
              ),
            ),
          ],
        ),
      ],
    );
  }
}
