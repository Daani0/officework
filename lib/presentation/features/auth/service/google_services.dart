// lib/features/auth/data/services/google_services.dart

import 'dart:convert';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:google_sign_in/google_sign_in.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/constants/dio_client.dart';
import '../model/auth_model.dart';

class GoogleAuthService {
  final GoogleSignIn _googleSignIn;
  final Dio _dio;

  /// Default constructor
  GoogleAuthService()
      : _googleSignIn = GoogleSignIn(
          scopes: ['email', 'profile'],
          serverClientId: ApiConstants.clientId,
        ),
        _dio = DioClient().dio;

  /// Constructor with injected DioClient
  GoogleAuthService.withDioClient(DioClient dioClient)
      : _googleSignIn = GoogleSignIn(
          scopes: ['email', 'profile'],
          serverClientId: ApiConstants.clientId,
        ),
        _dio = dioClient.dio;

  /// ================== GOOGLE SIGN-IN ==================

  Future<Map<String, dynamic>?> signInWithGoogle() async {
    try {
      debugPrint("🔐 Google Sign-In starting...");

      // 1️⃣ Pick Google account
      final GoogleSignInAccount? googleUser = await _googleSignIn.signIn();

      if (googleUser == null) {
        debugPrint("⚠️ Google Sign-In cancelled");
        return null;
      }

      debugPrint("✅ Google account: ${googleUser.email}");

      // 2️⃣ Get Google ID token
      final auth = await googleUser.authentication;
      final idToken = auth.idToken;

      if (idToken == null || idToken.isEmpty) {
        throw Exception("Failed to obtain Google ID token");
      }

      // 3️⃣ Send token to backend
      final response = await _dio.post(
        '/MHealthcareAuth/googlelogin',
        data: {"idToken": idToken},
        options: Options(
          headers: const {
            'Content-Type': 'application/json',
            'Accept': 'application/json',
          },
        ),
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        final dynamic responseData =
            response.data is String ? jsonDecode(response.data) : response.data;

        final data = Map<String, dynamic>.from(responseData);

        final String? token =
            data['jwt'] ?? data['token'] ?? data['access_token'];

        if (token == null || token.isEmpty) {
          throw Exception("Authentication token missing");
        }

        // ✅ CORRECT: decode inside UserData
        final user = UserData.fromJwt(token);

        debugPrint("✅ Google Sign-In successful");

        return {
          'token': token,
          'user': user,
        };
      }

      throw Exception("Google login failed (${response.statusCode})");
    } on DioException catch (e) {
      debugPrint("❌ Google Sign-In DioException: ${e.message}");

      switch (e.type) {
        case DioExceptionType.connectionError:
          throw Exception("No internet connection");

        case DioExceptionType.connectionTimeout:
        case DioExceptionType.sendTimeout:
        case DioExceptionType.receiveTimeout:
          throw Exception("Connection timeout");

        case DioExceptionType.badResponse:
          final status = e.response?.statusCode;
          final data = e.response?.data;

          String? message;
          if (data is Map) {
            message = data['message'] ?? data['error'];
          }

          switch (status) {
            case 400:
              throw Exception(message ?? "Invalid Google login");
            case 401:
              throw Exception(message ?? "Unauthorized Google login");
            case 404:
              throw Exception("Google login endpoint not found");
            case 500:
              throw Exception(message ?? "Server error");
            default:
              throw Exception(message ?? "Google login failed");
          }

        default:
          throw Exception("Network error during Google Sign-In");
      }
    } catch (e) {
      debugPrint("❌ Unexpected Google Sign-In error: $e");
      rethrow;
    }
  }

  /// ================== GOOGLE SESSION ==================

  Future<void> signOutGoogle() async {
    try {
      await _googleSignIn.signOut();
    } catch (_) {}
  }

  Future<bool> isSignedInWithGoogle() async {
    try {
      return await _googleSignIn.isSignedIn();
    } catch (_) {
      return false;
    }
  }

  GoogleSignInAccount? get currentUser => _googleSignIn.currentUser;

  Future<void> disconnectGoogle() async {
    try {
      await _googleSignIn.disconnect();
    } catch (_) {}
  }

  Future<GoogleSignInAccount?> silentSignIn() async {
    try {
      return await _googleSignIn.signInSilently();
    } catch (_) {
      return null;
    }
  }
}
