import 'package:doctor_app/core/widgets/skeleton_loader.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/constants/bottom_nav_bar.dart';
import '../../patient_details/screens/patient_details_screen.dart';
import '../controllers/patient_controller.dart';
import '../models/patient_model.dart';
import '../widgets/patient_card_compact.dart';
import '../widgets/patient_stats_card.dart';

const Color primaryGreen = Color(0xff199A8E);
const Color bgColor = Color(0xffFAFAFA);

class PatientListScreen extends ConsumerStatefulWidget {
  final int healthcareId;

  const PatientListScreen({
    super.key,
    required this.healthcareId,
  });

  @override
  ConsumerState<PatientListScreen> createState() => _PatientListScreenState();
}

class _PatientListScreenState extends ConsumerState<PatientListScreen> {
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadPatients();
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _loadPatients() {
    ref
        .read(patientControllerProvider.notifier)
        .fetchPatientsByHealthcareId(widget.healthcareId);
  }

  @override
  Widget build(BuildContext context) {
    final PatientListState patientState = ref.watch(patientControllerProvider);
    final List<UserHealthcareMappingModel> filteredPatients =
        ref.watch(uniquePatientsProvider);
    final Map<String, int> statistics = ref.watch(patientStatsProvider);

    // Refresh when bottom nav index changes to this tab
    ref.listen<int>(bottomNavIndexProvider, (prev, next) {
      if (next == 1) _loadPatients();
    });

    return Scaffold(
      backgroundColor: bgColor,
      appBar: AppBar(
        centerTitle: true,
        backgroundColor: Colors.white,
        elevation: 0,
        title: const Text(
          'My Patients',
          style: TextStyle(
            color: Colors.black,
            fontWeight: FontWeight.w600,
            fontSize: 20,
          ),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh, color: Colors.black),
            onPressed: _loadPatients,
            tooltip: 'Refresh',
          ),
        ],
      ),
      body: Column(
        children: [
          _buildSearchBar(),
          Expanded(
            child: RefreshIndicator(
              onRefresh: () async => _loadPatients(),
              color: primaryGreen,
              child: _buildBody(patientState, filteredPatients, statistics),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBody(
    PatientListState state,
    List<UserHealthcareMappingModel> filteredPatients,
    Map<String, int> statistics,
  ) {
    // ✅ SKELETON: fills the Expanded area directly — no Center/Column wrapper
    if (state.isLoading && state.patients.isEmpty) {
      return const PatientListSkeletonLoader();
    }

    if (state.error != null && state.patients.isEmpty) {
      return _buildErrorState(state.error!);
    }

    if (state.patients.isEmpty) {
      return _buildEmptyState();
    }

    final uniquePatientCount =
        filteredPatients.map((e) => e.userId).toSet().length;

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        // Statistics Cards
        Row(
          children: [
            Expanded(
              child: PatientStatsCard(
                icon: Icons.people_outline,
                value: '${statistics['total'] ?? 0}',
                label: 'Total Patients',
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: PatientStatsCard(
                icon: Icons.calendar_today_outlined,
                value: '${statistics['thisMonth'] ?? 0}',
                label: 'This Month',
              ),
            ),
          ],
        ),
        const SizedBox(height: 20),

        // Section Header
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              ref.watch(searchQueryProvider).isEmpty
                  ? 'All Patients'
                  : 'Search Results',
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w600,
                color: Colors.black87,
              ),
            ),
            Text(
              '$uniquePatientCount ${uniquePatientCount == 1 ? 'patient' : 'patients'}',
              style: TextStyle(
                fontSize: 14,
                color: Colors.grey[600],
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),

        if (filteredPatients.isEmpty &&
            ref.watch(searchQueryProvider).isNotEmpty)
          _buildNoSearchResults()
        else
          ...filteredPatients.map((mapping) {
            final user = mapping.user;
            final profile = mapping.profile;
            final clinic = mapping.clinic;

            if (user == null) {
              debugPrint(
                  '⚠️ Unexpected: null user in filtered list for userId ${mapping.userId}');
              return const SizedBox.shrink();
            }

            final createdDate = DateTime.tryParse(mapping.createdOn);
            final age = createdDate != null ? _calculateAge(createdDate) : 0;
            final lastVisit =
                createdDate != null ? _formatLastVisit(createdDate) : 'Unknown';

            final imageUrl = profile?.profilePhoto ??
                'https://ui-avatars.com/api/?name=${Uri.encodeComponent(user.fullName)}';

            final condition = profile?.qualification ??
                clinic?.clinicName ??
                'General Patient';

            return PatientCardCompact(
              name: user.fullName,
              age: age > 0 ? age.toString() : 'N/A',
              gender: user.gender ?? 'U',
              mobile: user.mobile ?? 'N/A',
              condition: condition,
              lastVisit: lastVisit,
              imageUrl: imageUrl,
              isActive: mapping.isActive,
              onTap: () async {
                final patient = await ref
                    .read(patientControllerProvider.notifier)
                    .fetchPatientByUserId(user.id);

                if (patient != null && patient.user != null) {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => PatientDetailsScreen(
                        patientId: patient.userId.toString(),
                        patientName: patient.user!.fullName,
                      ),
                    ),
                  );
                } else {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                        content: Text('Failed to load patient details')),
                  );
                }
              },
            );
          }).toList(),

        // Pagination / background-refresh indicator
        if (state.isLoading && state.patients.isNotEmpty)
          const Padding(
            padding: EdgeInsets.all(16),
            child: Center(
              child: CircularProgressIndicator(color: primaryGreen),
            ),
          ),
      ],
    );
  }

  Widget _buildSearchBar() {
    return Container(
      color: Colors.white,
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
      child: TextField(
        controller: _searchController,
        onChanged: (value) =>
            ref.read(searchQueryProvider.notifier).state = value,
        decoration: InputDecoration(
          hintText: 'Search by patient name...',
          hintStyle: TextStyle(color: Colors.grey[400]),
          prefixIcon: const Icon(Icons.search, color: primaryGreen),
          suffixIcon: ref.watch(searchQueryProvider).isNotEmpty
              ? IconButton(
                  icon: Icon(Icons.clear, color: Colors.grey[600]),
                  onPressed: () {
                    _searchController.clear();
                    ref.read(searchQueryProvider.notifier).state = '';
                  },
                )
              : null,
          filled: true,
          fillColor: Colors.grey[50],
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide.none,
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide(color: Colors.grey[200]!, width: 1),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: primaryGreen, width: 2),
          ),
          contentPadding:
              const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        ),
      ),
    );
  }

  Widget _buildErrorState(String error) => Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.error_outline, size: 60, color: Colors.red.shade300),
            const SizedBox(height: 16),
            const Text(
              'Error loading patients',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 8),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 32),
              child: Text(
                error,
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 14, color: Colors.grey),
              ),
            ),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: _loadPatients,
              icon: const Icon(Icons.refresh),
              label: const Text('Retry'),
              style: ElevatedButton.styleFrom(
                backgroundColor: primaryGreen,
                foregroundColor: Colors.white,
                padding:
                    const EdgeInsets.symmetric(horizontal: 32, vertical: 12),
              ),
            ),
          ],
        ),
      );

  Widget _buildEmptyState() => Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.people_outline, size: 80, color: Colors.grey[300]),
            const SizedBox(height: 16),
            Text(
              'No patients found',
              style: TextStyle(
                  fontSize: 18,
                  color: Colors.grey[600],
                  fontWeight: FontWeight.w500),
            ),
            const SizedBox(height: 8),
            Text(
              'Patients will appear here once added',
              style: TextStyle(fontSize: 14, color: Colors.grey[500]),
            ),
          ],
        ),
      );

  Widget _buildNoSearchResults() => Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            children: [
              Icon(Icons.search_off, size: 60, color: Colors.grey[300]),
              const SizedBox(height: 16),
              Text(
                'No patients match your search',
                style: TextStyle(fontSize: 16, color: Colors.grey[600]),
              ),
              const SizedBox(height: 8),
              Text(
                'Try searching with a different name',
                style: TextStyle(fontSize: 14, color: Colors.grey[500]),
              ),
            ],
          ),
        ),
      );

  String _formatLastVisit(DateTime date) {
    final now = DateTime.now();
    final difference = now.difference(date);
    if (difference.inDays == 0) return 'Today';
    if (difference.inDays == 1) return 'Yesterday';
    if (difference.inDays < 7) return '${difference.inDays} days ago';
    if (difference.inDays < 30) {
      final weeks = (difference.inDays / 7).floor();
      return '$weeks week${weeks > 1 ? 's' : ''} ago';
    }
    if (difference.inDays < 365) {
      final months = (difference.inDays / 30).floor();
      return '$months month${months > 1 ? 's' : ''} ago';
    }
    final years = (difference.inDays / 365).floor();
    return '$years year${years > 1 ? 's' : ''} ago';
  }

  int _calculateAge(DateTime date) {
    final now = DateTime.now();
    int age = now.year - date.year;
    if (now.month < date.month ||
        (now.month == date.month && now.day < date.day)) {
      age--;
    }
    return age.abs() > 100 ? 0 : age.abs();
  }
}
