// lib/presentation/features/patient_details/screens/patient_details_screen.dart

import 'package:doctor_app/core/widgets/skeleton_loader.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/app_theme.dart';
import '../../patients/controllers/patient_controller.dart';
import '../../patients/models/patient_model.dart';
import '../widgets/medical_history_card.dart';
import '../widgets/patientdetails_basic_info_card.dart';
import '../widgets/patient__details_stats_card.dart';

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
  List<Map<String, dynamic>> _recentCalls = [];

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
      // Try to get patient from controller list
      final patientState = ref.read(patientControllerProvider);
      var patient = patientState.patients.firstWhere(
        (p) => p.user?.id.toString() == widget.patientId,
        orElse: () => _createEmptyPatient(),
      );

      // If not found, fetch from API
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
            fontSize: 20,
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
        child: PatientDetailsSkeletonLoader(),
      );
    }

    if (_error != null || _patientData?.user == null) {
      return _buildErrorState();
    }

    return _buildPatientDetails();
  }

  Widget _buildErrorState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.error_outline, size: 64, color: Colors.grey),
          const SizedBox(height: 16),
          const Text(
            'Patient not found',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 8),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 32),
            child: Text(
              _error ?? 'Unable to load patient details',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 14, color: Colors.grey[600]),
            ),
          ),
          const SizedBox(height: 24),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              ElevatedButton(
                onPressed: () => Navigator.pop(context),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.grey,
                  foregroundColor: Colors.white,
                ),
                child: const Text('Go Back'),
              ),
              const SizedBox(width: 12),
              ElevatedButton(
                onPressed: _loadPatientDetails,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.loginGreen,
                  foregroundColor: Colors.white,
                ),
                child: const Text('Retry'),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildPatientDetails() {
    final user = _patientData!.user!;
    final profile = _patientData!.profile;
    final clinic = _patientData!.clinic;

    final age = _calculateAge(_patientData!.createdOn);
    final lastVisit =
        _formatLastVisit(DateTime.tryParse(_patientData!.createdOn));

    return RefreshIndicator(
      onRefresh: _loadPatientDetails,
      color: AppColors.loginGreen,
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            PatientdetailsBasicInfoCard(
              patientName: user.fullName,
              patientAge: age,
              patientGender: user.gender ?? 'Not specified',
              patientCondition:
                  profile?.qualification ?? clinic?.clinicName ?? 'General',
              totalVisits: 0, // TODO: Replace with actual visit count
              lastVisit: lastVisit,
              photoUrl: profile?.profilePhoto ??
                  'https://ui-avatars.com/api/?name=${Uri.encodeComponent(user.fullName)}',
            ),

            const SizedBox(height: 16),

            if (clinic != null) _buildClinicInfoCard(clinic),
            if (profile != null) _buildProfileInfoCard(profile),

            const SizedBox(height: 16),

            // // ✅ Recent Calls Card
            // RecentCallsCard(
            //   recentCalls: _recentCalls,
            //   patientName: user.fullName,
            //   onViewAll: () {
            //     ScaffoldMessenger.of(context).showSnackBar(
            //       const SnackBar(content: Text('View all calls - Coming soon')),
            //     );
            //   },
            //   // totalCalls: _recentCalls.length, // pass total calls dynamically
            // ),

            const SizedBox(height: 16),

            // Stats Card
            PatientDetailsStatsCard(
              totalVisits: _recentCalls.length,
              condition: 'General',
              lastVisit: lastVisit,
            ),

            const SizedBox(height: 16),

            MedicalHistoryCard(
              patientId: widget.patientId,
              patientName: user.fullName,
            ),

            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }

  // Clinic & Profile Cards
  Widget _buildClinicInfoCard(ClinicModel clinic) {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Clinic Information',
                style: AppTextStyles.heading2
                    .copyWith(fontSize: 18, color: AppColors.textDark)),
            const SizedBox(height: 12),
            if (clinic.clinicName != null)
              _buildContactRow(
                  Icons.local_hospital_outlined, clinic.clinicName!),
            if (clinic.city != null || clinic.state != null)
              const SizedBox(height: 12),
            if (clinic.city != null || clinic.state != null)
              _buildContactRow(
                Icons.location_on_outlined,
                '${clinic.city ?? ''}${clinic.city != null && clinic.state != null ? ', ' : ''}${clinic.state ?? ''}',
              ),
            if (clinic.phone != null) ...[
              const SizedBox(height: 12),
              _buildContactRow(Icons.phone_outlined, clinic.phone!),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildProfileInfoCard(HealthCareProfessionalProfileModel profile) {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Professional Details',
                style: AppTextStyles.heading2
                    .copyWith(fontSize: 18, color: AppColors.textDark)),
            const SizedBox(height: 12),
            if (profile.qualification != null)
              _buildInfoRow('Qualification', profile.qualification!),
            if (profile.experienceYears != null) const SizedBox(height: 8),
            if (profile.experienceYears != null)
              _buildInfoRow('Experience', '${profile.experienceYears} years'),
            if (profile.consultationFee != null) const SizedBox(height: 8),
            if (profile.consultationFee != null)
              _buildInfoRow('Consultation Fee',
                  '₹${profile.consultationFee?.toStringAsFixed(0)}'),
            if (profile.rating != null) const SizedBox(height: 8),
            if (profile.rating != null)
              _buildRatingRow(profile.rating!, profile.totalReviews ?? 0),
            const SizedBox(height: 8),
            _buildInfoRow(
                'Profile Status', profile.isActive ? 'Active' : 'Inactive',
                valueColor: profile.isActive ? Colors.green : Colors.orange),
          ],
        ),
      ),
    );
  }

  Widget _buildContactRow(IconData icon, String text) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: AppColors.greenbg.withOpacity(0.1),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(icon, size: 20, color: AppColors.loginGreen),
        ),
        const SizedBox(width: 12),
        Expanded(
            child: Text(text,
                style: AppTextStyles.bodyMedium
                    .copyWith(color: AppColors.textDark))),
      ],
    );
  }

  Widget _buildInfoRow(String label, String value, {Color? valueColor}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label,
            style:
                AppTextStyles.bodyMedium.copyWith(color: AppColors.textLight)),
        Text(value,
            style: AppTextStyles.bodyMedium.copyWith(
                fontWeight: FontWeight.w600,
                color: valueColor ?? AppColors.textDark)),
      ],
    );
  }

  Widget _buildRatingRow(double rating, int reviews) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text('Rating',
            style:
                AppTextStyles.bodyMedium.copyWith(color: AppColors.textLight)),
        Row(
          children: [
            const Icon(Icons.star, color: Colors.amber, size: 18),
            const SizedBox(width: 4),
            Text('$rating',
                style: AppTextStyles.bodyMedium.copyWith(
                    fontWeight: FontWeight.w600, color: AppColors.textDark)),
            Text(' ($reviews reviews)',
                style: AppTextStyles.bodySmall
                    .copyWith(color: AppColors.textLight)),
          ],
        ),
      ],
    );
  }

  void _showMoreOptions(BuildContext context) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (context) => Container(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.edit, color: AppColors.loginGreen),
              title: const Text('Edit Patient Info'),
              onTap: () {
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
                    content: Text('Edit patient - Coming soon')));
              },
            ),
            ListTile(
              leading: const Icon(Icons.history, color: AppColors.loginGreen),
              title: const Text('View Full History'),
              onTap: () {
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
                    content: Text('Full history - Coming soon')));
              },
            ),
            ListTile(
              leading: const Icon(Icons.share, color: AppColors.loginGreen),
              title: const Text('Share Patient Info'),
              onTap: () {
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Share info - Coming soon')));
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
        (now.month == date.month && now.day < date.day)) age--;
    return age < 0 || age > 100 ? 0 : age;
  }

  String _formatLastVisit(DateTime? date) {
    if (date == null) return 'Unknown';
    final now = DateTime.now();
    final diff = now.difference(date);
    if (diff.inDays == 0) return 'Today';
    if (diff.inDays == 1) return 'Yesterday';
    if (diff.inDays < 7) return '${diff.inDays} days ago';
    if (diff.inDays < 30)
      return '${(diff.inDays / 7).floor()} week${(diff.inDays / 7).floor() > 1 ? 's' : ''} ago';
    if (diff.inDays < 365)
      return '${(diff.inDays / 30).floor()} month${(diff.inDays / 30).floor() > 1 ? 's' : ''} ago';
    return '${(diff.inDays / 365).floor()} year${(diff.inDays / 365).floor() > 1 ? 's' : ''} ago';
  }
}
