import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:jwt_decoder/jwt_decoder.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/constants/sharedPref.dart';
import '../../../../core/constants/dio_client.dart';
import '../models/user_profile_model.dart';

class ProfileService {
  final DioClient _dioClient;

  ProfileService(this._dioClient);

  /// ==========================
  /// FETCH PROFILE
  /// ==========================
  Future<UserProfileModel> fetchProfile(int fallbackUserId) async {
    final token = await SharedPrefHelper.getAuthToken();

    if (token.isEmpty) {
      throw Exception("No auth token available");
    }

    try {
      int profileId = _extractProfileIdFromToken(token) ?? fallbackUserId;

      debugPrint("🔍 Fetching profile with ID: $profileId");

      final response = await _dioClient.dio.get(
        "${ApiConstants.getHealthcareProfile}/$profileId",
        options: Options(
          headers: {
            'Authorization': 'Bearer $token',
            'Accept': 'application/json',
          },
        ),
      );

      debugPrint("✅ Profile fetched successfully");
      debugPrint("📦 Status: ${response.statusCode}");

      final profile = UserProfileModel.fromJson(response.data);

      // Save healthcare ID if available
      if (profile.healthcareProfessionalsId != null) {
        await SharedPrefHelper.setHealthcareId(
          profile.healthcareProfessionalsId!,
        );
        debugPrint(
            "💾 Saved healthcareProfessionalsId: ${profile.healthcareProfessionalsId}");
      }

      _logProfileImage(profile);

      return profile;
    } on DioException catch (e) {
      debugPrint("❌ Dio Error: ${e.response?.data}");
      rethrow;
    } catch (e, stackTrace) {
      debugPrint("❌ Profile fetch error: $e");
      debugPrint("Stack trace: $stackTrace");
      rethrow;
    }
  }

  Future<UserProfileModel> fetchUserProfileOnly(int userId) async {
    final token = await SharedPrefHelper.getAuthToken();

    if (token.isEmpty) {
      throw Exception("No auth token available");
    }

    try {
      debugPrint(
          "🔍 Fetching user profile with ID: $userId from Auth endpoint");

      final response = await _dioClient.dio.get(
        "${ApiConstants.getProfile}/$userId",
        options: Options(
          headers: {
            'Authorization': 'Bearer $token',
            'Accept': 'application/json',
          },
        ),
      );

      debugPrint("✅ User profile fetched successfully");
      debugPrint("📦 Status: ${response.statusCode}");

      final profile = UserProfileModel.fromJson(response.data);

      _logProfileImage(profile);

      return profile;
    } on DioException catch (e) {
      debugPrint("❌ Dio Error fetching user profile: ${e.response?.data}");
      rethrow;
    } catch (e, stackTrace) {
      debugPrint("❌ User profile fetch error: $e");
      debugPrint("Stack trace: $stackTrace");
      rethrow;
    }
  }

  /// ==========================
  /// UPDATE USER PROFILE (OPTIMIZED)
  /// ==========================
  Future<UserProfileModel> updateUserProfile(
    UserProfileModel model, {
    bool imageChanged = false,
  }) async {
    final token = await SharedPrefHelper.getAuthToken();

    if (token.isEmpty) {
      throw Exception("No auth token");
    }

    final user = model.user;
    if (user == null || user.id == null || user.id == 0) {
      throw Exception("Invalid User ID");
    }

    try {
      debugPrint("🔄 Updating USER profile: ${user.id}");

      // Convert only USER object (not full profile)
      final Map<String, dynamic> userJson = user.toJson();

      // 🚀 Remove null fields
      userJson.removeWhere((key, value) => value == null);

      // 🚀 Handle image properly
      if (!imageChanged) {
        // Remove image completely if not changed
        userJson.remove('profilePictureBase64');
      } else {
        final image = userJson['profilePictureBase64'];

        if (image == null || image.toString().isEmpty) {
          userJson.remove('profilePictureBase64');
        } else {
          // Clean base64 if needed
          String cleaned = image.toString().trim();

          if (cleaned.startsWith('file://')) {
            cleaned = cleaned.substring(7);
          }

          if (cleaned.contains(',')) {
            cleaned = cleaned.split(',').last;
          }

          userJson['profilePictureBase64'] = cleaned;
        }
      }

      debugPrint("📦 Final Payload Size: ${jsonEncode(userJson).length} chars");

      final response = await _dioClient.dio.post(
        ApiConstants.updateProfile,
        data: userJson,
        options: Options(
          headers: {
            'Content-Type': 'application/json',
            'Authorization': 'Bearer $token',
          },
        ),
      );

      if (response.statusCode == 200) {
        debugPrint("✅ User profile updated successfully");

        return response.data != null
            ? UserProfileModel.fromJson(response.data)
            : model;
      } else {
        throw Exception("Failed to update user profile");
      }
    } on DioException catch (e) {
      debugPrint("❌ Dio User Update Error: ${e.response?.data}");
      rethrow;
    } catch (e) {
      debugPrint("❌ User update error: $e");
      rethrow;
    }
  }

  Future<UserProfileModel> updateHealthcareProfile(
      UserProfileModel model) async {
    final token = await SharedPrefHelper.getAuthToken();

    if (token.isEmpty) {
      throw Exception("No auth token");
    }

    final profileId = model.id;
    if (profileId == null || profileId == 0) {
      throw Exception("Invalid Healthcare Profile ID");
    }

    try {
      debugPrint("🔄 Updating HEALTHCARE profile: $profileId");

      final response = await _dioClient.dio.post(
        "/MHealthCareProfessionalProfile/$profileId",
        data: model.toJson(),
        options: Options(
          headers: {
            'Content-Type': 'application/json',
            'Authorization': 'Bearer $token',
          },
        ),
      );

      if (response.statusCode == 200) {
        debugPrint("✅ Healthcare profile updated successfully");

        return response.data != null
            ? UserProfileModel.fromJson(response.data)
            : model;
      } else {
        throw Exception("Failed to update healthcare profile");
      }
    } on DioException catch (e) {
      debugPrint("❌ Dio Healthcare Update Error: ${e.response?.data}");
      rethrow;
    } catch (e) {
      debugPrint("❌ Healthcare update error: $e");
      rethrow;
    }
  }

  /// ==========================
  /// HELPER METHODS
  /// ==========================

  int? _extractProfileIdFromToken(String token) {
    try {
      final decoded = JwtDecoder.decode(token);

      final rawId = decoded['HealthcareProfileId'];

      if (rawId == null) return null;

      return rawId is int ? rawId : int.tryParse(rawId.toString());
    } catch (e) {
      debugPrint("⚠️ Failed to decode token: $e");
      return null;
    }
  }

  UserProfileModel _cleanImageIfNeeded(UserProfileModel model) {
    final image = model.user?.profilePictureBase64;

    if (image == null || image.isEmpty) return model;

    String cleaned = image.trim();

    if (cleaned.startsWith('file://')) {
      cleaned = cleaned.substring(7);
    }

    if (cleaned.contains(',')) {
      cleaned = cleaned.split(',').last;
    }

    return model.copyWith(
      user: model.user?.copyWith(
        profilePictureBase64: cleaned,
      ),
    );
  }

  void _logProfileImage(UserProfileModel profile) {
    final image = profile.user?.profilePictureBase64;

    if (image == null || image.isEmpty) {
      debugPrint("📸 No profile image found");
      return;
    }

    debugPrint("📸 Profile image loaded (${image.length} chars)");
    debugPrint(
        "📸 Preview: ${image.length > 50 ? image.substring(0, 50) : image}...");
  }
}
