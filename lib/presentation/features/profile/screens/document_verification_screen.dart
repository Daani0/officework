import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:doctor_app/core/constants/sharedPref.dart';
import 'package:doctor_app/presentation/features/profile/models/healthcare_document_model.dart';
import '../../../../core/constants/Responsive_utils.dart';
import '../controller/healthcare_document_controller.dart';
import '../../../../core/utils/file_upload_helper.dart';
import '../widgets/document_verification_widgets/action_button_widget.dart';
import '../widgets/document_verification_widgets/clinic_info_screen.dart';
import '../widgets/document_verification_widgets/document_status_banner.dart';
import '../widgets/document_verification_widgets/document_upload_section.dart';
import '../widgets/document_verification_widgets/document_verification_header.dart';

class DocumentVerificationScreen extends ConsumerStatefulWidget {
  const DocumentVerificationScreen({super.key});

  @override
  ConsumerState<DocumentVerificationScreen> createState() =>
      _DocumentVerificationScreenState();
}

class _DocumentVerificationScreenState
    extends ConsumerState<DocumentVerificationScreen> {
  final _formKey = GlobalKey<FormState>();
  bool _isEditMode = false;
  bool _isLoading = false;

  final _clinicNameController = TextEditingController();
  final _addressController = TextEditingController();
  // final _feesController = TextEditingController();
  final _contactController = TextEditingController();
  // final _registrationNoController = TextEditingController();
  // final _councilController = TextEditingController();

  // Track uploaded files
  String? _idProofBase64;
  String? _healthcareLicenseBase64;
  String? _clinicLicenseBase64;
  String? _qualificationDocumentBase64;

  // Track if data has been initialized from the document
  bool _hasInitializedFromDocument = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _checkUserAndLoadData();
    });
  }

  Future<void> _checkUserAndLoadData() async {
    final userId = await SharedPrefHelper.getUserId();
    print('🔍 Getting user ID: $userId');

    if (userId != null && userId > 0) {
      // Trigger a refresh to ensure we have latest data
      ref.read(healthcareDocumentControllerProvider.notifier).refresh();
    } else {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Please login to view documents'),
            duration: Duration(seconds: 2),
          ),
        );
      }
    }
  }

  // This method initializes the form fields from the document data
  void _initializeFromDocument(HealthcareDocumentModel? document) {
    if (document == null || _hasInitializedFromDocument) return;

    print('📝 Initializing form from document: ID=${document.id}');

    // Pre-fill form with existing data
    // _clinicNameController.text = document.clinicName ?? '';
    // _addressController.text = document.clinicAddress ?? '';
    // _feesController.text = document.clinicFees?.toString() ?? '';
    // _contactController.text = document.clinicContact ?? '';
    // _registrationNoController.text = document.registrationNo ?? '';
    // _councilController.text = document.registrationCouncil ?? '';

    // Set file references if they exist
    _idProofBase64 = document.idProof;
    _healthcareLicenseBase64 = document.healthcareLicense;
    _clinicLicenseBase64 = document.clinicLicense;
    _qualificationDocumentBase64 = document.qualificationDocument;

    _hasInitializedFromDocument = true;

    // Log what we loaded
    print('📄 Loaded documents:');
    print(
        '  - ID Proof: ${_idProofBase64 != null && _idProofBase64!.isNotEmpty ? "✅" : "❌"}');
    print(
        '  - Healthcare License: ${_healthcareLicenseBase64 != null && _healthcareLicenseBase64!.isNotEmpty ? "✅" : "❌"}');
    print(
        '  - Clinic License: ${_clinicLicenseBase64 != null && _clinicLicenseBase64!.isNotEmpty ? "✅" : "❌"}');
    print(
        '  - Qualification: ${_qualificationDocumentBase64 != null && _qualificationDocumentBase64!.isNotEmpty ? "✅" : "❌"}');

    if (mounted) {
      setState(() {});
    }
  }

  @override
  void dispose() {
    _clinicNameController.dispose();
    _addressController.dispose();
    // _feesController.dispose();
    _contactController.dispose();
    // _registrationNoController.dispose();
    // _councilController.dispose();
    super.dispose();
  }

  Future<void> _uploadFile({
    required Function(String?) onUploadComplete,
    required String documentType,
    required bool isLocked,
  }) async {
    if (isLocked) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('$documentType cannot be changed once submitted'),
          backgroundColor: Colors.orange,
          duration: const Duration(seconds: 2),
        ),
      );
      return;
    }

    try {
      final base64String = await FileUploadHelper.pickAndConvertToBase64(
        context: context,
      );

      if (base64String != null && mounted) {
        onUploadComplete(base64String);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('$documentType uploaded successfully'),
            backgroundColor: Colors.green,
            duration: const Duration(milliseconds: 600),
          ),
        );
      }
    } catch (e) {
      print('Upload error: $e');
    }
  }

  void _removeFile({
    required Function() onRemove,
    required String documentType,
  }) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(
          'Remove File',
          style: TextStyle(fontSize: ResponsiveUtils.sp(context, 16)),
        ),
        content: Text(
          'Are you sure you want to remove the $documentType?',
          style: TextStyle(fontSize: ResponsiveUtils.sp(context, 14)),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text(
              'Cancel',
              style: TextStyle(fontSize: ResponsiveUtils.sp(context, 14)),
            ),
          ),
          TextButton(
            onPressed: () {
              Navigator.of(context).pop();
              onRemove();
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text('$documentType removed'),
                  backgroundColor: Colors.blue,
                ),
              );
            },
            child: Text(
              'Remove',
              style: TextStyle(
                color: Colors.red,
                fontSize: ResponsiveUtils.sp(context, 14),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _submitDocuments() async {
    final List<String> missingDocuments = [];
    if (_idProofBase64 == null || _idProofBase64!.isEmpty) {
      missingDocuments.add('ID Proof');
    }
    if (_healthcareLicenseBase64 == null || _healthcareLicenseBase64!.isEmpty) {
      missingDocuments.add('Doctor License');
    }
    if (_clinicLicenseBase64 == null || _clinicLicenseBase64!.isEmpty) {
      missingDocuments.add('Clinic License');
    }
    if (_qualificationDocumentBase64 == null ||
        _qualificationDocumentBase64!.isEmpty) {
      missingDocuments.add('Qualification Document');
    }

    if (missingDocuments.isNotEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Please upload: ${missingDocuments.join(", ")}',
          ),
          backgroundColor: Colors.orange,
          duration: const Duration(seconds: 3),
        ),
      );
      return;
    }

    // Validate clinic information if needed
    // if (!_formKey.currentState!.validate()) {
    //   ScaffoldMessenger.of(context).showSnackBar(
    //     const SnackBar(
    //       content: Text('Please fill in all clinic information'),
    //       backgroundColor: Colors.red,
    //     ),
    //   );
    //   return;
    // }

    setState(() => _isLoading = true);

    try {
      final userId = await SharedPrefHelper.getUserId();
      if (userId == null || userId <= 0) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('User not logged in'),
              backgroundColor: Colors.red,
            ),
          );
        }
        return;
      }

      // Check if document already exists
      final currentDocument =
          ref.read(healthcareDocumentControllerProvider).value;

      if (currentDocument != null && currentDocument.id > 0) {
        // Document exists - UPDATE it
        print('📝 Updating existing document ID: ${currentDocument.id}');

        final updatedModel = currentDocument.copyWith(
          idProof: _idProofBase64,
          healthcareLicense: _healthcareLicenseBase64,
          clinicLicense: _clinicLicenseBase64,
          qualificationDocument: _qualificationDocumentBase64,
          isActive: true,
          modifiedOn: DateTime.now(),
          // Uncomment when clinic info is ready:
          // clinicName: _clinicNameController.text.trim(),
          // clinicAddress: _addressController.text.trim(),
          // clinicFees: double.tryParse(_feesController.text.trim()) ?? 0,
          // clinicContact: _contactController.text.trim(),
          // registrationNo: _registrationNoController.text.trim(),
          // registrationCouncil: _councilController.text.trim(),
        );

        await ref
            .read(healthcareDocumentControllerProvider.notifier)
            .updateHealthcareDocument(currentDocument.id, updatedModel);

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text(
                  'Documents updated successfully! Awaiting verification.'),
              backgroundColor: Colors.green,
              duration: Duration(seconds: 3),
            ),
          );
        }
      } else {
        // No document exists - CREATE new one
        print('📤 Creating new document for userId: $userId');

        final model = HealthcareDocumentModel(
          id: 0, // Will be assigned by backend
          userId: userId,
          idProof: _idProofBase64,
          healthcareLicense: _healthcareLicenseBase64,
          clinicLicense: _clinicLicenseBase64,
          qualificationDocument: _qualificationDocumentBase64,
          isVerified: false, // Will be verified by admin
          isActive: true,
          createdOn: DateTime.now(),
          modifiedOn: null,
          // Uncomment when clinic info is ready:
          // clinicName: _clinicNameController.text.trim(),
          // clinicAddress: _addressController.text.trim(),
          // clinicFees: double.tryParse(_feesController.text.trim()) ?? 0,
          // clinicContact: _contactController.text.trim(),
          // registrationNo: _registrationNoController.text.trim(),
          // registrationCouncil: _councilController.text.trim(),
        );

        await ref
            .read(healthcareDocumentControllerProvider.notifier)
            .createHealthcareDocument(model);

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text(
                  'Documents submitted successfully! Awaiting verification.'),
              backgroundColor: Colors.green,
              duration: Duration(seconds: 3),
            ),
          );
        }
      }

      // Refresh to get latest data
      if (mounted) {
        await Future.delayed(const Duration(milliseconds: 500));
        ref.read(healthcareDocumentControllerProvider.notifier).refresh();
      }
    } catch (e) {
      print('❌ Error submitting documents: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error: ${e.toString()}'),
            backgroundColor: Colors.red,
            duration: const Duration(seconds: 3),
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  Future<void> _saveClinicInformation() async {
    // Check if documents are verified before allowing clinic info save
    final documentState = ref.read(healthcareDocumentControllerProvider);
    final document = documentState.value;

    if (document == null || !document.isVerified) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
              'Documents must be verified before editing clinic information'),
          backgroundColor: Colors.orange,
          duration: Duration(seconds: 2),
        ),
      );
      return;
    }

    if (!_formKey.currentState!.validate()) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please fill in all required fields'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      // TODO: Implement API call to save clinic information
      // final updatedModel = document.copyWith(
      //   clinicName: _clinicNameController.text.trim(),
      //   clinicAddress: _addressController.text.trim(),
      //   clinicFees: double.tryParse(_feesController.text.trim()) ?? 0,
      //   clinicContact: _contactController.text.trim(),
      //   registrationNo: _registrationNoController.text.trim(),
      //   registrationCouncil: _councilController.text.trim(),
      //   modifiedOn: DateTime.now(),
      // );

      // await ref
      //     .read(healthcareDocumentControllerProvider.notifier)
      //     .updateHealthcareDocument(document.id, updatedModel);

      // Simulate successful save
      await Future.delayed(const Duration(seconds: 1));

      if (mounted) {
        setState(() => _isEditMode = false);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Clinic information saved successfully'),
            backgroundColor: Colors.green,
          ),
        );

        // Refresh data
        ref.read(healthcareDocumentControllerProvider.notifier).refresh();
      }
    } catch (e) {
      print('❌ Error saving clinic info: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error: ${e.toString()}'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  bool _hasAnyDocumentUploaded() {
    return (_idProofBase64 != null && _idProofBase64!.isNotEmpty) ||
        (_healthcareLicenseBase64 != null &&
            _healthcareLicenseBase64!.isNotEmpty) ||
        (_clinicLicenseBase64 != null && _clinicLicenseBase64!.isNotEmpty) ||
        (_qualificationDocumentBase64 != null &&
            _qualificationDocumentBase64!.isNotEmpty);
  }

  bool _areAllDocumentsUploaded() {
    return _idProofBase64 != null &&
        _idProofBase64!.isNotEmpty &&
        _healthcareLicenseBase64 != null &&
        _healthcareLicenseBase64!.isNotEmpty &&
        _clinicLicenseBase64 != null &&
        _clinicLicenseBase64!.isNotEmpty &&
        _qualificationDocumentBase64 != null &&
        _qualificationDocumentBase64!.isNotEmpty;
  }

  // Check if documents have been submitted (record exists and is active)
  bool _isDocumentsSubmitted(HealthcareDocumentModel? document) {
    return document != null && document.id > 0 && document.isActive;
  }

  // Check if any document exists in the database
  bool _hasAnyDocumentInDatabase(HealthcareDocumentModel? document) {
    if (document == null) return false;
    return (document.idProof != null && document.idProof!.isNotEmpty) ||
        (document.healthcareLicense != null &&
            document.healthcareLicense!.isNotEmpty) ||
        (document.clinicLicense != null &&
            document.clinicLicense!.isNotEmpty) ||
        (document.qualificationDocument != null &&
            document.qualificationDocument!.isNotEmpty);
  }

  // Check which documents are locked (already submitted and active)
  bool _isDocumentLocked(
      String? documentBase64, HealthcareDocumentModel? document) {
    if (!_isDocumentsSubmitted(document)) return false;
    return documentBase64 != null && documentBase64.isNotEmpty;
  }

  @override
  Widget build(BuildContext context) {
    final documentState = ref.watch(healthcareDocumentControllerProvider);

    return Scaffold(
      backgroundColor: Colors.white,
      body: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () => FocusScope.of(context).unfocus(),
        child: Column(
          children: [
            DocumentVerificationHeader(
              onBackPressed: () => Navigator.pop(context),
            ),
            SizedBox(height: ResponsiveUtils.isMobile(context) ? 70 : 80),
            Text(
              "Documents Required",
              style: TextStyle(
                fontSize: ResponsiveUtils.sp(context, 24),
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            Expanded(
              child: Form(
                key: _formKey,
                child: documentState.when(
                  data: (document) {
                    // Initialize from document if not already done
                    _initializeFromDocument(document);
                    return _buildFormContent(document);
                  },
                  loading: () => const Center(
                    child: CircularProgressIndicator(),
                  ),
                  error: (error, stackTrace) => Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.error_outline,
                          color: Colors.red,
                          size: ResponsiveUtils.iconSize(
                            context,
                            mobile: 48,
                            tablet: 52,
                            desktop: 56,
                          ),
                        ),
                        const SizedBox(height: 16),
                        Text(
                          'Error loading documents',
                          style: TextStyle(
                            fontSize: ResponsiveUtils.sp(context, 18),
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Padding(
                          padding: EdgeInsets.symmetric(
                            horizontal: ResponsiveUtils.width(context) * 0.1,
                          ),
                          child: Text(
                            '$error',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: Colors.grey,
                              fontSize: ResponsiveUtils.sp(context, 14),
                            ),
                          ),
                        ),
                        const SizedBox(height: 20),
                        SizedBox(
                          width: ResponsiveUtils.width(context) * 0.4,
                          child: ElevatedButton(
                            onPressed: () => ref
                                .read(healthcareDocumentControllerProvider
                                    .notifier)
                                .refresh(),
                            child: Text(
                              'Retry',
                              style: TextStyle(
                                fontSize: ResponsiveUtils.sp(context, 14),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFormContent(HealthcareDocumentModel? document) {
    final hasRecord = document != null && document.id > 0;
    final hasUploads = _hasAnyDocumentUploaded();
    final allUploaded = _areAllDocumentsUploaded();
    final isSubmitted = _isDocumentsSubmitted(document);
    final isVerified = document?.isVerified ?? false;

    // Calculate lock status for each document
    final isIdProofLocked = _isDocumentLocked(_idProofBase64, document);
    final isHealthcareLicenseLocked =
        _isDocumentLocked(_healthcareLicenseBase64, document);
    final isClinicLicenseLocked =
        _isDocumentLocked(_clinicLicenseBase64, document);
    final isQualificationLocked =
        _isDocumentLocked(_qualificationDocumentBase64, document);

    return SingleChildScrollView(
      padding: EdgeInsets.symmetric(
        horizontal: ResponsiveUtils.isMobile(context)
            ? 20
            : ResponsiveUtils.isTablet(context)
                ? 40
                : 60,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          DocumentStatusBanner(
            document: document,
            isDocumentsSubmitted: isSubmitted,
            hasRecord: hasRecord,
            hasUploads: hasUploads,
            allUploaded: allUploaded,
          ),
          const SizedBox(height: 20),
          DocumentUploadSection(
            idProofBase64: _idProofBase64,
            healthcareLicenseBase64: _healthcareLicenseBase64,
            clinicLicenseBase64: _clinicLicenseBase64,
            qualificationDocumentBase64: _qualificationDocumentBase64,
            isIdProofLocked: isIdProofLocked,
            isHealthcareLicenseLocked: isHealthcareLicenseLocked,
            isClinicLicenseLocked: isClinicLicenseLocked,
            isQualificationLocked: isQualificationLocked,
            onUploadFile: _uploadFile,
            onRemoveFile: _removeFile,
            onIdProofUpdated: (base64) {
              setState(() => _idProofBase64 = base64);
            },
            onHealthcareLicenseUpdated: (base64) {
              setState(() => _healthcareLicenseBase64 = base64);
            },
            onClinicLicenseUpdated: (base64) {
              setState(() => _clinicLicenseBase64 = base64);
            },
            onQualificationUpdated: (base64) {
              setState(() => _qualificationDocumentBase64 = base64);
            },
            onSetState: () => setState(() {}),
          ),
          const SizedBox(height: 25),
          ClinicInfoSection(
            formKey: _formKey,
            isEditMode: _isEditMode,
            isVerified: isVerified,
            clinicNameController: _clinicNameController,
            addressController: _addressController,
            // feesController: _feesController,
            contactController: _contactController,
            // registrationNoController: _registrationNoController,
            // councilController: _councilController,
            onToggleEditMode: () {
              // Only allow edit if verified
              if (isVerified) {
                setState(() => _isEditMode = true);
              } else {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text(
                        'Documents must be verified before editing clinic information'),
                    backgroundColor: Colors.orange,
                    duration: Duration(seconds: 2),
                  ),
                );
              }
            },
          ),
          const SizedBox(height: 30),
          ActionButtonsSection(
            isLoading: _isLoading,
            isEditMode: _isEditMode,
            isDocumentsSubmitted: isSubmitted,
            isVerified: isVerified,
            hasRecord: hasRecord,
            allUploaded: allUploaded,
            onSubmitDocuments: _submitDocuments,
            onSaveClinicInfo: _saveClinicInformation,
            onToggleEditMode: (value) {
              // Only allow edit if verified
              if (value && !isVerified) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text(
                        'Documents must be verified before editing clinic information'),
                    backgroundColor: Colors.orange,
                    duration: Duration(seconds: 2),
                  ),
                );
                return;
              }
              setState(() => _isEditMode = value);
            },
            onCancelEdit: () {
              setState(() {
                _isEditMode = false;
                // Re-initialize from document
                _hasInitializedFromDocument = false;
                _initializeFromDocument(document);
              });
            },
          ),
          SizedBox(
            height: ResponsiveUtils.isDesktop(context)
                ? 60
                : ResponsiveUtils.isTablet(context)
                    ? 50
                    : 40,
          ),
        ],
      ),
    );
  }
}
