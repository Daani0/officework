// lib/presentation/features/patient_details/screens/patient_details_screen.dart

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/constants/Responsive_utils.dart';
import '../../../../core/theme/app_theme.dart';
import '../../patients/controllers/patient_controller.dart';
import '../../patients/models/patient_model.dart';
import '../widgets/medical_history_card.dart';
import '../widgets/patientdetails_basic_info_card.dart';
import '../widgets/contact_info_card.dart';

class PatientDetailsScreen extends ConsumerStatefulWidget {
  final String patientId;
  final String patientName;

  const PatientDetailsScreen({
    super.key,
    required this.patientId,
    required this.patientName,
  });

  @override
  ConsumerState<PatientDetailsScreen> createState() =>
      _PatientDetailsScreenState();
}

class _PatientDetailsScreenState extends ConsumerState<PatientDetailsScreen> {
  UserHealthcareMappingModel? _patientData;
  bool _isLoading = true;
  String? _error;
  bool isCallTrackingSupported = false;

  @override
  void initState() {
    super.initState();
    _loadPatientDetails();
  }

  Future<void> _loadPatientDetails() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final patientState = ref.read(patientControllerProvider);
      var patient = patientState.patients.firstWhere(
        (p) => p.user?.id.toString() == widget.patientId,
        orElse: () => _createEmptyPatient(),
      );

      if (patient.user == null) {
        final controller = ref.read(patientControllerProvider.notifier);
        final fetchedPatient = await controller.fetchPatientByUserId(
          int.tryParse(widget.patientId) ?? 0,
        );

        if (fetchedPatient != null) {
          patient = fetchedPatient;
        }
      }

      setState(() {
        _patientData = patient;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _error = 'Failed to load patient details: ${e.toString()}';
        _isLoading = false;
      });
    }
  }

  UserHealthcareMappingModel _createEmptyPatient() {
    return UserHealthcareMappingModel(
      id: 0,
      userId: int.tryParse(widget.patientId) ?? 0,
      healthcareId: 0,
      isActive: false,
      createdOn: DateTime.now().toIso8601String(),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          'Patient Details',
          style: AppTextStyles.heading1.copyWith(
            fontSize: ResponsiveUtils.sp(context, 20, min: 18, max: 22),
            color: Colors.white,
          ),
        ),
        backgroundColor: AppColors.loginGreen,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh, color: Colors.white),
            onPressed: _loadPatientDetails,
            tooltip: 'Refresh',
          ),
          IconButton(
            icon: const Icon(Icons.more_vert, color: Colors.white),
            onPressed: () => _showMoreOptions(context),
            tooltip: 'More options',
          ),
        ],
      ),
      body: _buildBody(),
    );
  }

  Widget _buildBody() {
    if (_isLoading) {
      return const Center(
        child: CircularProgressIndicator(
          color: AppColors.loginGreen,
        ),
      );
    }

    if (_error != null || _patientData?.user == null) {
      return ErrorState(
        error: _error,
        onRetry: _loadPatientDetails,
        onGoBack: () => Navigator.pop(context),
      );
    }

    return _buildPatientDetails();
  }

  Widget _buildPatientDetails() {
    final user = _patientData!.user!;
    final age = _calculateAge(_patientData!.createdOn);
    final lastVisit =
        _formatLastVisit(DateTime.tryParse(_patientData!.createdOn));

    return RefreshIndicator(
      onRefresh: _loadPatientDetails,
      color: AppColors.loginGreen,
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: ResponsiveUtils.all(context, 4),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            /// Patient Basic Info
            PatientdetailsBasicInfoCard(
              patientName: user.fullName,
              patientAge: age,
              patientGender: user.gender ?? 'Not specified',
              patientCondition: 'Patient',
              totalVisits: 0,
              lastVisit: lastVisit,
              photoUrl: 'https://i.pravatar.cc/150?u=${user.id}',
            ),

            SizedBox(height: ResponsiveUtils.hp(context, 2)),

            /// Contact Information
            ContactInfoCard(user: user),

            SizedBox(height: ResponsiveUtils.hp(context, 2)),

            /// Patient Status
            StatusInfoCard(mapping: _patientData!),

            SizedBox(height: ResponsiveUtils.hp(context, 2)),

            /// Medical History
            MedicalHistoryCard(
              patientId: widget.patientId,
              patientName: user.fullName,
            ),

            SizedBox(height: ResponsiveUtils.hp(context, 3)),

            /// Action Buttons
            ActionButtons(user: user),

            SizedBox(height: ResponsiveUtils.hp(context, 2.5)),
          ],
        ),
      ),
    );
  }

  void _showMoreOptions(BuildContext context) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => Container(
        padding: ResponsiveUtils.all(context, 5),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.edit, color: AppColors.loginGreen),
              title: const Text('Edit Patient Info'),
              onTap: () {
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Edit patient - Coming soon')),
                );
              },
            ),
            ListTile(
              leading: const Icon(Icons.history, color: AppColors.loginGreen),
              title: const Text('View Full History'),
              onTap: () {
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Full history - Coming soon')),
                );
              },
            ),
            ListTile(
              leading: const Icon(Icons.share, color: AppColors.loginGreen),
              title: const Text('Share Patient Info'),
              onTap: () {
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Share info - Coming soon')),
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  int _calculateAge(String? dateStr) {
    final date = DateTime.tryParse(dateStr ?? '');
    if (date == null) return 0;
    final now = DateTime.now();
    int age = now.year - date.year;
    if (now.month < date.month ||
        (now.month == date.month && now.day < date.day)) {
      age--;
    }
    return age.abs() > 100 ? 0 : age.abs();
  }

  String _formatLastVisit(DateTime? date) {
    if (date == null) return 'Unknown';
    final now = DateTime.now();
    final difference = now.difference(date);

    if (difference.inDays == 0) return 'Today';
    if (difference.inDays == 1) return 'Yesterday';
    if (difference.inDays < 7) return '${difference.inDays} days ago';
    if (difference.inDays < 30) {
      return '${(difference.inDays / 7).floor()} week${(difference.inDays / 7).floor() > 1 ? 's' : ''} ago';
    }
    if (difference.inDays < 365) {
      return '${(difference.inDays / 30).floor()} month${(difference.inDays / 30).floor() > 1 ? 's' : ''} ago';
    }
    return '${(difference.inDays / 365).floor()} year${(difference.inDays / 365).floor() > 1 ? 's' : ''} ago';
  }
}
