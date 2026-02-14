// lib/presentation/features/dashboard/controllers/dashboard_controller_cached.dart

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';
import 'package:jwt_decoder/jwt_decoder.dart';
import '../../../../core/constants/cache_manager.dart';
import '../../../../core/constants/sharedPref.dart';
import '../../patients/models/patient_model.dart';
import '../../patients/service/patient_service.dart';
import '../../profile/models/user_profile_model.dart';
import '../../profile/provider/profile_notifier.dart';
import '../models/healthcare_schedule.dart';
import '../services/schedule_service.dart';

// Dashboard State
class DashboardState {
  final bool isLoading;
  final String? userName;
  final String? userEmail;
  final bool isVerified;
  final int? userId;
  final int? healthcareId;
  final String? specialization;
  final String? error;
  final List<UserHealthcareMappingModel> recentPatients;
  final List<UserHealthcareMappingModel> allPatients;
  final Map<String, int> stats;
  final int profileCompletion;
  final bool isProfileComplete;
  final List<HealthcareProScheduleModel> schedules;
  final bool isLoadingSchedules;
  final bool isLoadedFromCache;

  const DashboardState({
    this.isLoading = false,
    this.userName,
    this.userEmail,
    this.userId,
    this.healthcareId,
    this.specialization,
    this.isVerified = false,
    this.error,
    this.recentPatients = const [],
    this.allPatients = const [],
    this.stats = const {},
    this.profileCompletion = 60,
    this.isProfileComplete = false,
    this.schedules = const [],
    this.isLoadingSchedules = false,
    this.isLoadedFromCache = false,
  });

  DashboardState copyWith({
    bool? isLoading,
    String? userName,
    String? userEmail,
    int? userId,
    int? healthcareId,
    String? specialization,
    String? error,
    List<UserHealthcareMappingModel>? recentPatients,
    List<UserHealthcareMappingModel>? allPatients,
    Map<String, int>? stats,
    int? profileCompletion,
    bool? isProfileComplete,
    bool? isVerified,
    List<HealthcareProScheduleModel>? schedules,
    bool? isLoadingSchedules,
    bool? isLoadedFromCache,
  }) {
    return DashboardState(
      isLoading: isLoading ?? this.isLoading,
      userName: userName ?? this.userName,
      userEmail: userEmail ?? this.userEmail,
      userId: userId ?? this.userId,
      healthcareId: healthcareId ?? this.healthcareId,
      specialization: specialization ?? this.specialization,
      error: error ?? this.error,
      recentPatients: recentPatients ?? this.recentPatients,
      allPatients: allPatients ?? this.allPatients,
      stats: stats ?? this.stats,
      profileCompletion: profileCompletion ?? this.profileCompletion,
      isProfileComplete: isProfileComplete ?? this.isProfileComplete,
      isVerified: isVerified ?? this.isVerified,
      schedules: schedules ?? this.schedules,
      isLoadingSchedules: isLoadingSchedules ?? this.isLoadingSchedules,
      isLoadedFromCache: isLoadedFromCache ?? this.isLoadedFromCache,
    );
  }

  Map<String, dynamic> toJson() => {
        'userName': userName,
        'userEmail': userEmail,
        'userId': userId,
        'healthcareId': healthcareId,
        'specialization': specialization,
        'isVerified': isVerified,
        'recentPatients': recentPatients.map((e) => e.toJson()).toList(),
        'allPatients': allPatients.map((e) => e.toJson()).toList(),
        'stats': stats,
        'profileCompletion': profileCompletion,
        'isProfileComplete': isProfileComplete,
        'schedules': schedules.map((e) => e.toJson()).toList(),
      };

  // ✅ CORRECTED fromJson with helper functions INSIDE
  factory DashboardState.fromJson(Map<String, dynamic> json) {
    // 🔥 Helper function #1: Parse lists safely
    List<T> parseList<T>(
      dynamic raw,
      T Function(Map<String, dynamic>) fromJson,
    ) {
      try {
        if (raw == null) return [];

        if (raw is List) {
          return raw
              .where((item) => item != null)
              .map((item) {
                if (item is Map<String, dynamic>) {
                  return fromJson(item);
                } else if (item is Map) {
                  return fromJson(Map<String, dynamic>.from(item));
                } else {
                  debugPrint('⚠️ Unexpected item type: ${item.runtimeType}');
                  return null;
                }
              })
              .where((item) => item != null)
              .cast<T>()
              .toList();
        }

        if (raw is Map<String, dynamic>) {
          return [fromJson(raw)];
        }

        if (raw is Map) {
          return [fromJson(Map<String, dynamic>.from(raw))];
        }

        debugPrint('⚠️ Unexpected list type: ${raw.runtimeType}');
        return [];
      } catch (e, stackTrace) {
        debugPrint('❌ Error parsing list: $e');
        debugPrint('Stack trace: $stackTrace');
        return [];
      }
    }

    // 🔥 Helper function #2: Parse stats map safely
    Map<String, int> parseStats(dynamic statsRaw) {
      try {
        if (statsRaw == null) return {};

        if (statsRaw is Map<String, int>) {
          return statsRaw;
        }

        if (statsRaw is Map) {
          final result = <String, int>{};
          statsRaw.forEach((key, value) {
            if (value is int) {
              result[key.toString()] = value;
            } else if (value is num) {
              result[key.toString()] = value.toInt();
            } else if (value is String) {
              result[key.toString()] = int.tryParse(value) ?? 0;
            }
          });
          return result;
        }

        return {};
      } catch (e) {
        debugPrint('⚠️ Error parsing stats: $e');
        return {};
      }
    }

    // ✅ Return DashboardState with safe parsing
    return DashboardState(
      userName: json['userName']?.toString(),
      userEmail: json['userEmail']?.toString(),
      userId: json['userId'] is int
          ? json['userId']
          : int.tryParse(json['userId']?.toString() ?? ''),
      healthcareId: json['healthcareId'] is int
          ? json['healthcareId']
          : int.tryParse(json['healthcareId']?.toString() ?? ''),
      specialization: json['specialization']?.toString(),
      isVerified: json['isVerified'] == true,
      recentPatients: parseList(
        json['recentPatients'],
        (e) => UserHealthcareMappingModel.fromJson(e),
      ),
      allPatients: parseList(
        json['allPatients'],
        (e) => UserHealthcareMappingModel.fromJson(e),
      ),
      schedules: parseList(
        json['schedules'],
        (e) => HealthcareProScheduleModel.fromJson(e),
      ),
      stats: parseStats(json['stats']),
      profileCompletion: json['profileCompletion'] is int
          ? json['profileCompletion']
          : int.tryParse(json['profileCompletion']?.toString() ?? '20') ?? 20,
      isProfileComplete: json['isProfileComplete'] == true,
    );
  }
}

// Dashboard Controller with Cache Integration
class DashboardController extends StateNotifier<DashboardState> {
  final PatientService _patientService;
  final ScheduleService _scheduleService;
  final Ref _ref;

  DashboardController(
    this._patientService,
    this._scheduleService,
    this._ref,
  ) : super(const DashboardState()) {
    _ref.listen<AsyncValue<UserProfileModel>>(
      profileProvider,
      (previous, next) {
        next.whenData((profile) async {
          int progress = 60;

          final isVerified = profile.isVerified == true;
          final isClinicCompleted = profile.isClinicCompleted == true;

          if (isVerified) {
            progress += 30;
          }

          if (isClinicCompleted) {
            progress += 10;
          }

          state = state.copyWith(
            profileCompletion: progress,
            isProfileComplete: progress == 100,
            isVerified: isVerified,
          );
          // final progress = profile.profileProgress;

          // debugPrint("🔥 PROFILE PROGRESS: $progress");
          // debugPrint("🔥 VERIFIED: ${profile.isVerified}");
          // debugPrint("🔥 CLINIC COMPLETED: ${profile.isClinicCompleted}");

          // state = state.copyWith(
          //   profileCompletion: progress,
          //   isProfileComplete: progress == 100,
          //   isVerified: profile.isVerified == true,
          // );

          final fullName =
              '${profile.user?.firstName ?? ''} ${profile.user?.lastName ?? ''}'
                  .trim();

          if (fullName.isNotEmpty && state.userName != fullName) {
            state = state.copyWith(userName: fullName);
          }

          final healthcareProfessionalId = profile.healthcareProfessionalsId;

          if (healthcareProfessionalId != null &&
              state.healthcareId != healthcareProfessionalId) {
            state = state.copyWith(
              healthcareId: healthcareProfessionalId,
            );

            await SharedPrefHelper.setHealthcareId(healthcareProfessionalId);
          }
        });
      },
    );

    // _ref.listen<AsyncValue<UserProfileModel>>(
    //   profileProvider,
    //   (previous, next) {
    //     next.whenData((profile) async {
    //       final newIsVerified = profile.isVerified ?? false;
    //       if (state.isVerified != newIsVerified) {
    //         state = state.copyWith(isVerified: newIsVerified);
    //         _calculateProfileCompletion();

    //         final safeProfile = profile.copyWith(
    //           user: profile.user?.copyWith(profilePictureBase64: null),
    //         );

    //         await CacheManager.cacheProfile(safeProfile);
    //       }

    //       final fullName =
    //           '${profile.user?.firstName ?? ''} ${profile.user?.lastName ?? ''}'
    //               .trim();
    //       if (fullName.isNotEmpty && state.userName != fullName) {
    //         state = state.copyWith(userName: fullName);
    //       }

    //       final healthcareProfessionalId = profile.healthcareProfessionalsId;

    //       if (healthcareProfessionalId != null &&
    //           state.healthcareId != healthcareProfessionalId) {
    //         debugPrint(
    //             '🏥 healthcareProfessionalsId set: $healthcareProfessionalId');

    //         state = state.copyWith(
    //           healthcareId: healthcareProfessionalId,
    //         );

    //         SharedPrefHelper.setHealthcareId(healthcareProfessionalId);
    //       }
    //     });
    //   },
    // );
  }

  /// Initialize dashboard - try cache first, then fetch from API
  Future<void> _initialize() async {
    state = state.copyWith(isLoading: true, error: null);

    try {
      // 1️⃣ Load user info
      await _loadUserInfo();

      // 🔍 DEBUG: Check initial state after loadUserInfo
      debugPrint('🔍 After loadUserInfo:');
      debugPrint('   - isVerified: ${state.isVerified}');
      debugPrint('   - healthcareId: ${state.healthcareId}');
      debugPrint('   - userName: ${state.userName}');

      // 2️⃣ Try loading from cache first
      final cachedState = await CacheManager.getCachedDashboardState(
          (json) => DashboardState.fromJson(json));

      final cachedSchedules = await CacheManager.getCachedSchedules(
          (json) => HealthcareProScheduleModel.fromJson(json));

      if (cachedState != null) {
        debugPrint('📦 Loading dashboard from cache');
        debugPrint('📦 Cached state verification:');
        debugPrint('   - Cached isVerified: ${cachedState.isVerified}');
        debugPrint('   - Cached healthcareId: ${cachedState.healthcareId}');

        // Merge cached state with current user info
        state = state.copyWith(
          recentPatients: cachedState.recentPatients,
          allPatients: cachedState.allPatients,
          stats: cachedState.stats,
          // profileCompletion: cachedState.profileCompletion,
          // isProfileComplete: cachedState.isProfileComplete,
          // isVerified: cachedState.isVerified,
          specialization: cachedState.specialization,
          isLoading: false,
          isLoadedFromCache: true,
          healthcareId: state.healthcareId ?? cachedState.healthcareId,
          userName: state.userName ?? cachedState.userName,
          userEmail: state.userEmail ?? cachedState.userEmail,
          userId: state.userId ?? cachedState.userId,
        );

        debugPrint('📦 After merging cache:');
        debugPrint('   - Current isVerified: ${state.isVerified}');

        // Load schedules from cache if available
        if (cachedSchedules != null && cachedSchedules.isNotEmpty) {
          state = state.copyWith(schedules: cachedSchedules);
          debugPrint(
              '📦 Loaded ${cachedSchedules.length} schedules from cache');
        }

        debugPrint('📦 Loaded from cache:');
        debugPrint('   - HealthcareId: ${state.healthcareId}');
        debugPrint('   - Recent patients: ${state.recentPatients.length}');
        debugPrint('   - All patients: ${state.allPatients.length}');
        debugPrint('   - Schedules: ${state.schedules.length}');

        // Fetch fresh data in background
        Future.microtask(() => _refreshDataInBackground());
      } else {
        debugPrint('❌ No cached state found - fetching from API');

        // No cache, fetch from API
        if (state.healthcareId != null) {
          debugPrint('✅ healthcareId available: ${state.healthcareId}');
          await Future.wait([
            _loadDashboardData(),
            _loadSchedules(),
          ]);
        } else {
          debugPrint('⚠️ healthcareId is null, checking SharedPreferences...');
          final savedHealthcareId = await SharedPrefHelper.getHealthcareId();
          if (savedHealthcareId != null) {
            debugPrint(
                '✅ Found healthcareId in SharedPrefs: $savedHealthcareId');
            state = state.copyWith(healthcareId: savedHealthcareId);
            await Future.wait([
              _loadDashboardData(),
              _loadSchedules(),
            ]);
          } else {
            debugPrint('❌ No healthcareId found anywhere');
          }
        }
      }

      // Future.microtask(() => _calculateProfileCompletion());

      // 🔍 DEBUG: Check profile provider state
      // final profileAsync = _ref.read(profileProvider);
      // debugPrint('🔍 Reading profile provider...');
      // profileAsync.whenData((profile) {
      //   debugPrint('🔍 Profile data received:');
      //   debugPrint('   - Profile isVerified: ${profile.isVerified}');
      //   debugPrint(
      //       '   - Profile healthcareProfessionalsId: ${profile.healthcareProfessionalsId}');

      //   state = state.copyWith(isVerified: profile.isVerified ?? false);

      //   debugPrint('🔍 After profile update:');
      //   debugPrint('   - Dashboard isVerified: ${state.isVerified}');
      // });

      // 🎯 FINAL STATE CHECK
      debugPrint('🎯 FINAL Dashboard State:');
      debugPrint('   - isVerified: ${state.isVerified}');
      debugPrint('   - healthcareId: ${state.healthcareId}');
      debugPrint('   - userName: ${state.userName}');
      debugPrint('   - schedules count: ${state.schedules.length}');
      debugPrint('   - patients count: ${state.allPatients.length}');
      debugPrint('   - profileCompletion: ${state.profileCompletion}%');

      state = state.copyWith(
        isLoading: false,
        isProfileComplete: state.isProfileComplete,
      );
    } catch (e, stackTrace) {
      debugPrint('❌ Dashboard initialization error: $e');
      debugPrint('Stack trace: $stackTrace');

      state = state.copyWith(
        isLoading: false,
        error: 'Failed to load dashboard: ${e.toString()}',
      );
    }
  }

  Future<void> _refreshDataInBackground() async {
    if (state.healthcareId == null) return;

    try {
      await _loadDashboardData(silent: true);
      await _loadSchedules(silent: true);
    } catch (e) {
      debugPrint('Background refresh error: $e');
    }
  }

  Future<void> _loadUserInfo() async {
    try {
      final token = await SharedPrefHelper.getAuthToken();

      if (token.isNotEmpty && !JwtDecoder.isExpired(token)) {
        final decodedToken = JwtDecoder.decode(token);

        final userEmail = decodedToken['email'] ?? decodedToken['Email'];
        final userIdRaw = decodedToken['id'] ?? decodedToken['Id'];

        final userId =
            userIdRaw is int ? userIdRaw : int.tryParse(userIdRaw.toString());

        state = state.copyWith(
          userId: userId,
          userEmail: userEmail?.toString(),
        );

        if (userId != null && userEmail != null) {
          await SharedPrefHelper.saveAuth(
            token: token,
            userId: userId,
            email: userEmail.toString(),
            fullName: '',
          );
        }

        await _loadNameFromProfile();
      } else {
        await _loadFromSharedPreferences();
      }
    } catch (e) {
      await _loadFromSharedPreferences();
    }
  }

  Future<void> _loadNameFromProfile() async {
    try {
      final profileAsync = _ref.read(profileProvider);

      await profileAsync.when(
        data: (UserProfileModel profile) async {
          final fullName =
              '${profile.user?.firstName ?? ''} ${profile.user?.lastName ?? ''}'
                  .trim();

          final healthcareId = profile.healthcareProfessionalsId;

          state = state.copyWith(
            userName: fullName.isNotEmpty ? fullName : state.userName,
            healthcareId: healthcareId ?? state.healthcareId,
          );

          if (fullName.isNotEmpty) await SharedPrefHelper.setUserName(fullName);
          if (healthcareId != null)
            await SharedPrefHelper.setHealthcareId(healthcareId);

          // Cache profile
          await CacheManager.cacheProfile(profile);
        },
        loading: () {},
        error: (e, _) {
          debugPrint('⚠️ Profile load error: $e');
        },
      );
    } catch (e) {
      debugPrint('❌ Failed to load name from profile: $e');
    }
  }

  Future<void> _loadFromSharedPreferences() async {
    try {
      final name = await SharedPrefHelper.getUserName();
      final email = await SharedPrefHelper.getUserEmail();
      final userId = await SharedPrefHelper.getUserId();
      final healthcareId = await SharedPrefHelper.getHealthcareId();

      state = state.copyWith(
        userName: name,
        userEmail: email,
        userId: userId,
        healthcareId: healthcareId,
      );
    } catch (e) {
      debugPrint('Error loading from SharedPreferences: $e');
    }
  }

  Future<void> _loadDashboardData({bool silent = false}) async {
    if (state.healthcareId == null) {
      debugPrint("❌ healthcareId is NULL - cannot load patients");
      return;
    }

    if (!silent) {
      debugPrint("✅ Loading patients for healthcareId: ${state.healthcareId}");
    }

    try {
      final response =
          await _patientService.getPatientsByHealthcareId(state.healthcareId!);

      if (response.success && response.data != null) {
        final allPatients = response.data!;

        final sortedPatients =
            List<UserHealthcareMappingModel>.from(allPatients)
              ..sort((a, b) {
                final dateA = DateTime.tryParse(a.createdOn) ?? DateTime(1970);
                final dateB = DateTime.tryParse(b.createdOn) ?? DateTime(1970);
                return dateB.compareTo(dateA);
              });

        final recentPatients = sortedPatients.take(5).toList();
        final stats = _calculateStats(allPatients);

        state = state.copyWith(
          recentPatients: recentPatients,
          allPatients: allPatients,
          stats: stats,
          isLoadedFromCache: false,
        );

        // Cache the updated state
        debugPrint('💾 Caching dashboard state...');
        final cached = await CacheManager.cacheDashboardState(state);
        if (cached) {
          debugPrint('✅ Dashboard state cached successfully');
        } else {
          debugPrint('❌ Failed to cache dashboard state');
        }
      }
    } catch (e) {
      if (!silent) {
        debugPrint('❌ Error loading dashboard data: $e');
      }
    }
  }

  Future<void> _loadSchedules({bool silent = false}) async {
    if (state.healthcareId == null) {
      debugPrint("❌ healthcareId is NULL - cannot load schedules");
      state = state.copyWith(isLoadingSchedules: false, schedules: []);
      return;
    }

    if (!silent) {
      state = state.copyWith(isLoadingSchedules: true);
    }

    try {
      final response = await _scheduleService.getAllSchedules();

      if (response.success && response.data != null) {
        final mySchedules = response.data!
            .where(
                (s) => s.healthcareProfessionalProfileId == state.healthcareId)
            .toList();

        state = state.copyWith(
          schedules: mySchedules,
          isLoadingSchedules: false,
        );

        // Cache schedules
        debugPrint('💾 Caching schedules...');
        final cached = await CacheManager.cacheSchedules(mySchedules);
        if (cached) {
          debugPrint('✅ Schedules cached successfully');
        } else {
          debugPrint('❌ Failed to cache schedules');
        }
      } else {
        state = state.copyWith(
          schedules: [],
          isLoadingSchedules: false,
        );
      }
    } catch (e) {
      if (!silent) {
        debugPrint("❌ Error loading schedules: $e");
      }
      state = state.copyWith(
        schedules: [],
        isLoadingSchedules: false,
      );
    }
  }

  Future<bool> fixAllSchedules() async {
    if (state.healthcareId == null) {
      debugPrint("❌ Cannot fix schedules: healthcareId is null");
      return false;
    }

    debugPrint("🔧 Starting manual schedule fix...");

    final response = await _scheduleService.getAllSchedules();

    if (!response.success || response.data == null) {
      debugPrint("❌ Failed to fetch schedules for fixing");
      return false;
    }

    bool anyFixed = false;
    int fixCount = 0;

    for (var schedule in response.data!) {
      if (schedule.healthcareProfessionalProfileId != state.healthcareId) {
        final result = await _scheduleService.fixScheduleHealthcareId(
          schedule.id,
          state.healthcareId!,
        );

        if (result.success) {
          anyFixed = true;
          fixCount++;
        }
      }
    }

    if (anyFixed) {
      debugPrint("✅ Fixed $fixCount schedules, reloading...");
      await Future.delayed(const Duration(milliseconds: 500));
      await _loadSchedules();
      return true;
    }

    return false;
  }

  Map<String, int> _calculateStats(List<UserHealthcareMappingModel> patients) {
    final now = DateTime.now();

    final patientsWithUsers = patients.where((p) => p.user != null).toList();
    final uniqueUsers = patientsWithUsers.map((e) => e.userId).toSet();

    final thisMonth = patientsWithUsers
        .where((p) {
          final date = DateTime.tryParse(p.createdOn ?? '');
          return date != null &&
              date.year == now.year &&
              date.month == now.month;
        })
        .map((e) => e.userId)
        .toSet()
        .length;

    final today = patientsWithUsers
        .where((p) {
          final date = DateTime.tryParse(p.createdOn ?? '');
          return date != null &&
              date.year == now.year &&
              date.month == now.month &&
              date.day == now.day;
        })
        .map((e) => e.userId)
        .toSet()
        .length;

    return {
      'total': patients.length,
      'patientsReached': uniqueUsers.length,
      'thisMonth': thisMonth,
      'today': today,
    };
  }

  // Future<void> _calculateProfileCompletion() async {
  //   int completion = 20;
  //   bool isComplete = false;

  //   if (state.userName != null && state.userName!.isNotEmpty) {
  //     completion += 15;
  //   }
  //   if (state.userEmail != null && state.userEmail!.isNotEmpty) {
  //     completion += 15;
  //   }

  //   final additionalCompletion = await _checkAdditionalProfileFields();
  //   completion += additionalCompletion;

  //   isComplete = completion >= 100;

  //   state = state.copyWith(
  //     profileCompletion: completion.clamp(0, 100),
  //     isProfileComplete: isComplete,
  //   );

  //   await SharedPrefHelper.setProfileCompletion(completion);
  // }

  Future<void> preloadDashboard() async {
    try {
      state = state.copyWith(isLoading: true);

      if (state.healthcareId != null) {
        await Future.wait([
          _loadDashboardData(),
          _loadSchedules(),
        ]);
      } else {
        final savedHealthcareId = await SharedPrefHelper.getHealthcareId();
        if (savedHealthcareId != null) {
          state = state.copyWith(healthcareId: savedHealthcareId);
          await Future.wait([
            _loadDashboardData(),
            _loadSchedules(),
          ]);
        }
      }

      // await _calculateProfileCompletion();

      state = state.copyWith(isLoading: false);

      debugPrint('✅ Dashboard preload completed');
    } catch (e, st) {
      state = state.copyWith(isLoading: false);
      debugPrint('❌ Dashboard preload error: $e');
    }
  }

  Future<int> _checkAdditionalProfileFields() async {
    int completion = 0;

    try {
      final phone = await SharedPrefHelper.getUserPhone();
      if (phone != null && phone.isNotEmpty) completion += 10;

      final profileImage = await SharedPrefHelper.getProfilePicture();
      if (profileImage != null && profileImage.isNotEmpty) completion += 10;

      if (state.isVerified) completion += 15;

      final profileAsync = _ref.read(profileProvider);
      await profileAsync.when(
        data: (profile) async {
          final user = profile.user;
          if (user != null) {
            if (user.address != null && user.address!.isNotEmpty)
              completion += 5;
            if (profile.experienceYears != null && profile.experienceYears! > 0)
              completion += 5;
            if (user.city != null && user.city != null) completion += 5;
          }
        },
        loading: () {},
        error: (_, __) {},
      );
    } catch (e) {
      debugPrint('Error checking additional profile fields: $e');
    }

    return completion;
  }

  Future<void> refresh() async {
    await _initialize();
  }

  // Future<void> updateProfileCompletion(int percentage) async {
  //   final clampedPercentage = percentage.clamp(0, 100);
  //   state = state.copyWith(
  //     profileCompletion: clampedPercentage,
  //     isProfileComplete: clampedPercentage >= 100,
  //   );
  //   await SharedPrefHelper.setProfileCompletion(clampedPercentage);
  // }

  Future<void> markAsVerified() async {
    await SharedPrefHelper.setIsVerified(true);
    state = state.copyWith(isVerified: true);
    // await _calculateProfileCompletion();
  }

  void clearError() {
    state = state.copyWith(error: null);
  }

  /// Logout - clear all data and cache
  Future<void> logout() async {
    await SharedPrefHelper.clearAuthToken();
    await CacheManager.clearAllCache();
    state = DashboardState();
    debugPrint('✅ Dashboard cleared on logout');
  }
}

final dashboardControllerProvider =
    StateNotifierProvider<DashboardController, DashboardState>((ref) {
  final patientService = ref.watch(patientServiceProvider);
  final scheduleService = ref.watch(scheduleServiceProvider);

  final controller = DashboardController(patientService, scheduleService, ref);

  controller.refresh(); // consider moving this to UI init
  return controller;
});

final userNameProvider = Provider<String?>((ref) {
  final state = ref.watch(dashboardControllerProvider);
  return state.userName;
});

final profileCompletionProvider = Provider<int>((ref) {
  final state = ref.watch(dashboardControllerProvider);
  return state.profileCompletion;
});

final isProfileCompleteProvider = Provider<bool>((ref) {
  final state = ref.watch(dashboardControllerProvider);
  return state.isProfileComplete;
});

final dashboardStatsProvider = Provider<Map<String, int>>((ref) {
  final state = ref.watch(dashboardControllerProvider);
  return state.stats;
});

final recentPatientsProvider =
    Provider<List<UserHealthcareMappingModel>>((ref) {
  final state = ref.watch(dashboardControllerProvider);
  return state.recentPatients;
});

final allPatientsProvider = Provider<List<UserHealthcareMappingModel>>((ref) {
  final state = ref.watch(dashboardControllerProvider);
  return state.allPatients;
});

final totalPatientsCountProvider = Provider<int>((ref) {
  final state = ref.watch(dashboardControllerProvider);
  return state.allPatients.length;
});

final uniquePatientNamesProvider = Provider<List<String>>((ref) {
  final state = ref.watch(dashboardControllerProvider);

  final uniquePatients = <int, String>{};

  for (final patient in state.allPatients) {
    if (patient.userId != null && patient.user != null) {
      uniquePatients[patient.userId!] = patient.user!.fullName;
    }
  }

  return uniquePatients.values.toList();
});

final schedulesProvider = Provider<List<HealthcareProScheduleModel>>((ref) {
  final state = ref.watch(dashboardControllerProvider);
  return state.schedules;
});

final todayScheduleProvider = Provider<HealthcareProScheduleModel?>((ref) {
  final schedules = ref.watch(schedulesProvider);

  if (schedules.isEmpty) return null;

  final today = DateTime.now().weekday;

  try {
    return schedules.firstWhere((s) => s.appliesToDay(today));
  } catch (_) {
    return null;
  }
});

final weeklySchedulesProvider =
    Provider<Map<int, List<HealthcareProScheduleModel>>>((ref) {
  final schedules = ref.watch(schedulesProvider);

  final Map<int, List<HealthcareProScheduleModel>> grouped = {};

  for (final schedule in schedules) {
    for (final day in schedule.daysOfWeek) {
      grouped.putIfAbsent(day, () => []);
      grouped[day]!.add(schedule);
    }
  }

  return grouped;
});

final patientReachRatioProvider = Provider<double>((ref) {
  final stats = ref.watch(dashboardStatsProvider);

  final total = stats['total'] ?? 0;
  final reached = stats['patientsReached'] ?? 0;

  if (total == 0) return 0;

  return (reached / total) * 100;
});
