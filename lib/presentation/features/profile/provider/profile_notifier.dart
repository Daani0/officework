// lib/presentation/features/profile/provider/profile_notifier_cached.dart

import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';
import '../../../../core/constants/cache_manager.dart';
import '../../../../core/providers/network_provider.dart';
import '../../auth/service/auth_provider.dart';
import '../models/user_profile_model.dart';
import '../service/profile_service.dart';

class ProfileNotifier extends StateNotifier<AsyncValue<UserProfileModel>> {
  final ProfileService? _profileService;
  final int? _userId;

  ProfileNotifier(this._profileService, this._userId)
      : super(const AsyncLoading()) {
    if (_profileService != null && _userId != null && _userId! > 0) {
      loadProfile();
    } else {
      state = AsyncData(UserProfileModel.empty());
    }
  }

  ProfileNotifier.empty()
      : _profileService = null,
        _userId = null,
        super(AsyncData(UserProfileModel.empty()));

  /// ===============================
  /// LOAD PROFILE (Cache First)
  /// ===============================
  Future<void> loadProfile() async {
    if (_profileService == null || _userId == null || _userId! <= 0) {
      state = AsyncData(UserProfileModel.empty());
      return;
    }

    try {
      // 1️⃣ Load from cache first
      final cachedProfile = await CacheManager.getCachedProfile(
        (json) => UserProfileModel.fromJson(json),
      );

      if (cachedProfile != null) {
        debugPrint("📦 Profile loaded from cache");
        state = AsyncData(cachedProfile);

        // Silent background refresh
        Future.microtask(_refreshProfileInBackground);
        return;
      }

      // 2️⃣ Fetch from API
      final profile = await _profileService!.fetchProfile(_userId!);

      state = AsyncData(profile);

      // 3️⃣ Cache without base64 image
      await _cacheProfileSafely(profile);
    } catch (e, stack) {
      debugPrint("❌ Profile fetch failed: $e");
      debugPrint("$stack");

      final fallback = await CacheManager.getCachedProfile(
        (json) => UserProfileModel.fromJson(json),
      );

      state = AsyncData(fallback ?? UserProfileModel.empty());
    }
  }

  /// ===============================
  /// BACKGROUND REFRESH (Silent)
  /// ===============================
  Future<void> _refreshProfileInBackground() async {
    if (_profileService == null || _userId == null || _userId! <= 0) return;

    try {
      final profile = await _profileService!.fetchProfile(_userId!);

      // Avoid unnecessary rebuild if identical
      final current = state.value;
      if (current != null &&
          jsonEncode(current.toJson()) == jsonEncode(profile.toJson())) {
        return;
      }

      state = AsyncData(profile);

      await _cacheProfileSafely(profile);
    } catch (e) {
      debugPrint("⚠️ Background refresh failed: $e");
    }
  }

  /// ===============================
  /// SAFE CACHE (REMOVE BASE64)
  /// ===============================
  Future<void> _cacheProfileSafely(UserProfileModel profile) async {
    final safeProfile = profile.copyWith(
      user: profile.user?.copyWith(
        profilePictureBase64: null, // 🔥 critical fix
      ),
    );

    await CacheManager.cacheProfile(safeProfile);
  }

  /// ===============================
  /// UPDATE USER INFO
  /// ===============================
  Future<void> updateUserInfo(
    UserProfileModel updated, {
    bool imageChanged = false,
  }) async {
    if (_profileService == null) return;

    try {
      state = const AsyncLoading();

      UserProfileModel payload = updated;

      if (!imageChanged) {
        payload = updated.copyWith(
          user: updated.user?.copyWith(
            profilePictureBase64: null,
          ),
        );
      }

      await _profileService!.updateUserProfile(
        payload,
        imageChanged: imageChanged,
      );

      state = AsyncData(updated);
      await _cacheProfileSafely(updated);
    } catch (e, stack) {
      debugPrint("❌ updateUserInfo failed: $e");
      state = AsyncError(e, stack);
    }
  }

  /// ===============================
  /// UPDATE FULL PROFILE
  /// ===============================
  Future<void> updateProfile(UserProfileModel updated) async {
    if (_profileService == null) return;

    try {
      state = const AsyncLoading();

      await _profileService!.updateUserProfile(updated);
      await _profileService!.updateHealthcareProfile(updated);

      state = AsyncData(updated);
      await _cacheProfileSafely(updated);
    } catch (e, stack) {
      debugPrint("❌ updateProfile failed: $e");
      state = AsyncError(e, stack);
      rethrow;
    }
  }

  /// ===============================
  /// UPDATE HEALTHCARE INFO
  /// ===============================
  Future<void> updateHealthcareInfo(UserProfileModel updated) async {
    if (_profileService == null) return;

    try {
      state = const AsyncLoading();

      await _profileService!.updateHealthcareProfile(updated);

      state = AsyncData(updated);
      await _cacheProfileSafely(updated);
    } catch (e) {
      debugPrint("❌ updateHealthcareInfo failed: $e");
      state = AsyncData(updated);
    }
  }

  Future<void> clearCache() async {
    await CacheManager.clearProfileCache();
  }
}

/// ========================================
/// PROVIDERS
/// ========================================

final profileServiceProvider = Provider<ProfileService>(
  (ref) => ProfileService(ref.watch(dioClientProvider)),
);

final profileProvider =
    StateNotifierProvider<ProfileNotifier, AsyncValue<UserProfileModel>>(
  (ref) {
    final auth = ref.watch(authProvider);
    final userId = auth.user?.id;
    final profileService = ref.watch(profileServiceProvider);

    if (userId != null && userId > 0 && auth.isAuthenticated) {
      return ProfileNotifier(profileService, userId);
    } else {
      return ProfileNotifier.empty();
    }
  },
);

/// ========================================
/// PROFILE PICTURE HELPER (Optimized)
/// ========================================

class ProfilePictureHelper {
  static ImageProvider? getImageProvider(String? imageData) {
    if (imageData == null || imageData.trim().isEmpty) return null;

    final trimmed = imageData.trim();

    // URL
    if (trimmed.startsWith('http')) {
      return NetworkImage(trimmed);
    }

    // File path
    if (trimmed.startsWith('file://')) {
      return FileImage(File(trimmed.substring(7)));
    }

    if (trimmed.startsWith('/')) {
      final file = File(trimmed);
      if (file.existsSync()) {
        return FileImage(file);
      }
    }

    // Base64
    try {
      String base64String =
          trimmed.contains(',') ? trimmed.split(',').last : trimmed;

      final Uint8List bytes = base64Decode(base64String);

      return MemoryImage(bytes);
    } catch (_) {
      return null;
    }
  }

  static String getInitials(String? name) {
    if (name == null || name.trim().isEmpty) return '?';

    final parts = name.trim().split(RegExp(r'\s+'));
    if (parts.length >= 2) {
      return (parts[0][0] + parts[1][0]).toUpperCase();
    }
    return parts[0][0].toUpperCase();
  }

  static String cleanBase64(String base64String) {
    String cleaned = base64String.trim();
    if (cleaned.startsWith('file://')) {
      cleaned = cleaned.substring(7);
    }
    if (cleaned.contains(',')) {
      cleaned = cleaned.split(',').last;
    }
    return cleaned;
  }
}
