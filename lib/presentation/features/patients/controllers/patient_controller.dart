import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';
import '../../../../core/constants/cache_manager.dart';
import '../../../../core/constants/dio_client.dart';
import '../../../../core/constants/sharedPref.dart';
import '../../../../core/providers/network_provider.dart';
import '../models/patient_model.dart';

// State class
class PatientListState {
  final bool isLoading;
  final List<UserHealthcareMappingModel> patients;
  final String? error;
  final bool isLoadedFromCache;

  PatientListState({
    this.isLoading = false,
    this.patients = const [],
    this.error,
    this.isLoadedFromCache = false,
  });

  PatientListState copyWith({
    bool? isLoading,
    List<UserHealthcareMappingModel>? patients,
    String? error,
    bool? isLoadedFromCache,
  }) {
    return PatientListState(
      isLoading: isLoading ?? this.isLoading,
      patients: patients ?? this.patients,
      error: error,
      isLoadedFromCache: isLoadedFromCache ?? this.isLoadedFromCache,
    );
  }
}

class PatientController extends StateNotifier<PatientListState> {
  final DioClient _dioClient;
  final String _token;

  PatientController(this._dioClient, this._token) : super(PatientListState()) {
    // Initialize by loading from cache first
    _initializeWithCache();
  }

  Future<void> _initializeWithCache() async {
    final cachedPatients = await CacheManager.getCachedPatientList(
      (json) => UserHealthcareMappingModel.fromJson(json),
    );

    if (cachedPatients != null && cachedPatients.isNotEmpty) {
      debugPrint(
          '📦 Loading patient list from cache (${cachedPatients.length} patients)');

      state = state.copyWith(
        patients: cachedPatients,
        isLoadedFromCache: true,
      );

      Future.microtask(() => _refreshInBackground());
    }
  }

  /// Refresh data in background (silent)
  Future<void> _refreshInBackground() async {
    final healthcareId = await SharedPrefHelper.getHealthcareId();
    if (healthcareId != null) {
      await fetchPatientsByHealthcareId(healthcareId, silent: true);
    }
  }

  /// Fetch all patients for a healthcare profile
  Future<void> fetchPatientsByHealthcareId(int healthcareId,
      {bool silent = false}) async {
    if (_token.isEmpty) return;

    if (!silent) {
      state = state.copyWith(isLoading: true, error: null);
    }

    try {
      final response = await _dioClient.get(
        '/MUserHealthcareMapping/by-healthcare/$healthcareId',
        options: Options(headers: {'Authorization': 'Bearer $_token'}),
      );

      if (response.statusCode == 200 && response.data is List) {
        final patients = (response.data as List)
            .map((e) => UserHealthcareMappingModel.fromJson(e))
            .toList();

        debugPrint('✅ Loaded ${patients.length} patient mappings');
        debugPrint(
            '✅ Mappings with user data: ${patients.where((p) => p.user != null).length}');

        state = state.copyWith(
          isLoading: false,
          patients: patients,
          isLoadedFromCache: false,
        );

        // Cache the patient list
        await CacheManager.cachePatientList(patients);
      } else {
        state = state.copyWith(
          isLoading: false,
          error: 'Unexpected server response',
        );
      }
    } catch (e) {
      debugPrint('❌ Error in fetchPatientsByHealthcareId: $e');
      if (!silent) {
        state = state.copyWith(isLoading: false, error: e.toString());
      }
    }
  }

  /// Fetch a single patient by userId (for details)
  Future<UserHealthcareMappingModel?> fetchPatientByUserId(int userId) async {
    if (_token.isEmpty) return null;

    try {
      final response = await _dioClient.get(
        '/MUserHealthcareMapping/by-user/$userId',
        options: Options(headers: {'Authorization': 'Bearer $_token'}),
      );

      if (response.statusCode == 200 && response.data != null) {
        final data = response.data is List
            ? (response.data as List).first
            : response.data;

        return UserHealthcareMappingModel.fromJson(data);
      }
      return null;
    } catch (e) {
      debugPrint('❌ fetchPatientByUserId error: $e');
      return null;
    }
  }

  /// Manually refresh patient list
  Future<void> refresh() async {
    final healthcareId = await SharedPrefHelper.getHealthcareId();
    if (healthcareId != null) {
      await fetchPatientsByHealthcareId(healthcareId);
    }
  }

  /// Clear cache and state
  Future<void> clearCache() async {
    await CacheManager.clearPatientListCache();
    state = PatientListState();
  }
}

// Token provider
final authTokenProvider = FutureProvider<String>((ref) async {
  return await SharedPrefHelper.getAuthToken();
});

// PatientController provider, depends on token
final patientControllerProvider =
    StateNotifierProvider<PatientController, PatientListState>((ref) {
  final dio = ref.watch(dioClientProvider);
  final tokenAsync = ref.watch(authTokenProvider);

  return tokenAsync.when(
    data: (token) => PatientController(dio, token),
    loading: () => PatientController(dio, ''),
    error: (_, __) => PatientController(dio, ''),
  );
});

// Search query provider
final searchQueryProvider = StateProvider<String>((ref) => '');

// Unique patients provider with search
final uniquePatientsProvider =
    Provider<List<UserHealthcareMappingModel>>((ref) {
  final patients = ref.watch(patientControllerProvider).patients;
  final searchQuery = ref.watch(searchQueryProvider).toLowerCase();

  // First, filter out patients without user data
  final patientsWithUsers = patients.where((p) => p.user != null).toList();

  debugPrint('📊 Total mappings: ${patients.length}');
  debugPrint('📊 Mappings with users: ${patientsWithUsers.length}');

  // Deduplicate by userId
  final map = <int, UserHealthcareMappingModel>{};

  for (final p in patientsWithUsers) {
    if (p.userId != null && !map.containsKey(p.userId)) {
      map[p.userId!] = p;
    }
  }

  var uniqueList = map.values.toList();

  debugPrint('📊 Unique patients: ${uniqueList.length}');

  // Apply search filter
  if (searchQuery.isNotEmpty) {
    uniqueList = uniqueList.where((mapping) {
      final userName = mapping.user?.fullName?.toLowerCase() ?? '';
      final mobile = mapping.user?.mobile?.toLowerCase() ?? '';
      final clinicName = mapping.clinic?.clinicName?.toLowerCase() ?? '';

      return userName.contains(searchQuery) ||
          mobile.contains(searchQuery) ||
          clinicName.contains(searchQuery);
    }).toList();
  }

  return uniqueList;
});

// Patient stats provider
final patientStatsProvider = Provider<Map<String, int>>((ref) {
  final patients = ref.watch(patientControllerProvider).patients;

  // Only count patients with valid user data
  final patientsWithUsers = patients.where((p) => p.user != null).toList();

  // Deduplicate by userId
  final uniqueByUserId = <int, UserHealthcareMappingModel>{};

  for (final mapping in patientsWithUsers) {
    if (!uniqueByUserId.containsKey(mapping.userId)) {
      uniqueByUserId[mapping.userId] = mapping;
    }
  }

  final now = DateTime.now();

  final thisMonthCount = uniqueByUserId.values.where((mapping) {
    final createdOn = DateTime.tryParse(mapping.createdOn ?? '');
    return createdOn != null &&
        createdOn.year == now.year &&
        createdOn.month == now.month;
  }).length;

  debugPrint('📊 Stats - Total unique patients: ${uniqueByUserId.length}');
  debugPrint('📊 Stats - This month: $thisMonthCount');

  return {
    'total': uniqueByUserId.length,
    'thisMonth': thisMonthCount,
  };
});
