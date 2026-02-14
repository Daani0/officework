// lib/features/auth/data/services/auth_service.dart

import 'package:dio/dio.dart';
import 'package:doctor_app/core/errors/exception_handler.dart';
import 'package:flutter/material.dart';
import 'package:jwt_decoder/jwt_decoder.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/constants/cache_manager.dart';
import '../../../../core/constants/dio_client.dart';
import '../../../../core/constants/sharedPref.dart';
import '../model/auth_model.dart';

class AuthService {
  final DioClient _dioClient;

  AuthService(this._dioClient);

  // ---------------- OTP ----------------

  Future<bool> sendOtp({required String email}) async {
    try {
      debugPrint("📤 SENDING OTP TO: $email");

      final response = await _dioClient.dio.post(
        '/MOtp/send',
        data: '"$email"', // sending as JSON string
      );

      debugPrint("✅ OTP SENT: ${response.statusCode}");
      debugPrint("📥 RESPONSE DATA: ${response.data}");
      return response.statusCode == 200 || response.statusCode == 201;
    } catch (e) {
      if (e is DioException) {
        throw Exception(ExceptionHandler.handle(e));
      } else {
        throw Exception(e.toString());
      }

      // debugPrint("❌ OTP ERROR: $e");
      // return false;
    }
  }

  // Fixed verifyOtp method for auth_service.dart

  Future<Map<String, dynamic>> verifyOtp({
    required String email,
    required String otp,
  }) async {
    try {
      final response = await _dioClient.dio.post(
        '/MOtp/verify',
        data: {
          "email": email.trim(),
          "otpCode": otp.trim(),
        },
      );

      if (response.statusCode == 200 && response.data is Map) {
        final data = Map<String, dynamic>.from(response.data);
        final token = data['token'];

        if (token == null || token.isEmpty) {
          throw Exception("Token missing after OTP verification");
        }

        // Decode token to get user data
        final decoded = JwtDecoder.decode(token);

        return {
          'token': token,
          'decoded': decoded,
        };
      }

      throw Exception("OTP verification failed");
    } catch (e) {
      debugPrint("❌ OTP VERIFICATION ERROR: $e");
      if (e is DioException) {
        throw Exception(ExceptionHandler.handle(e));
      } else {
        throw Exception(e.toString());
      }

      // rethrow;
    }
  }

  Future<bool> resendOtp({required String email}) async {
    try {
      debugPrint("📤 RESENDING OTP TO: $email");

      final response = await _dioClient.dio.post(
        '/MOtp/resend',
        data: '"$email"',
        options: Options(
          headers: const {
            'Accept': 'application/json',
            'Content-Type': 'application/json',
          },
        ),
      );

      debugPrint("🔁 OTP RESENT: ${response.statusCode}");
      return response.statusCode == 200 || response.statusCode == 201;
    } catch (e) {
      if (e is DioException) {
        throw Exception(ExceptionHandler.handle(e));
      } else {
        throw Exception(e.toString());
      }
      // debugPrint("❌ RESEND OTP ERROR STATUS: ${e.response?.statusCode}");
      // debugPrint("❌ RESEND OTP ERROR BODY: ${e.response?.data}");
      // return false;
    }
  }

  Future<LoginResponse> login(LoginRequest request) async {
    try {
      debugPrint("📤 LOGIN REQUEST: ${request.toJson()}");

      final response = await _dioClient.post(
        ApiConstants.login,
        data: request.toJson(),
      );

      debugPrint("📥 LOGIN STATUS: ${response.statusCode}");
      debugPrint("📥 LOGIN DATA: ${response.data}");

      if (response.statusCode == 200 && response.data is Map) {
        final loginResponse = LoginResponse.fromJson(response.data);
        final token = loginResponse.token;

        // 🔐 Save token
        await SharedPrefHelper.setAuthToken(token);

        // 🔍 Decode safely
        final decoded = JwtDecoder.decode(token);

        final healthcareId =
            int.tryParse(decoded['HealthcareProfileId']?.toString() ?? '');

        final userId = int.tryParse(decoded['Id']?.toString() ?? '');

        debugPrint("🆔 HealthcareProfileId: $healthcareId");
        debugPrint("👤 UserId: $userId");

        if (healthcareId != null) {
          await SharedPrefHelper.setHealthcareId(healthcareId);
        }

        if (userId != null) {
          await SharedPrefHelper.setUserId(userId);
        }

        return loginResponse;
      }

      throw Exception("Login failed: Invalid response format");
    } catch (e) {
      // debugPrint("❌ LOGIN ERROR: ${e.response?.data}");
      if (e is DioException) {
        throw Exception(ExceptionHandler.handle(e));
      } else {
        throw Exception(e.toString());
      }
    }
  }

  Future<RegisterResponse> register(RegisterRequest request) async {
    try {
      final response = await _dioClient.post(
        ApiConstants.register,
        data: request.toJson(),
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        return RegisterResponse.fromJson(response.data);
      } else {
        throw Exception('Registration failed: ${response.statusMessage}');
      }
    } catch (e) {
      if (e is DioException) {
        throw Exception(ExceptionHandler.handle(e));
      } else {
        throw Exception(e.toString());
      }
    }
  }

  // ---------------- LOGOUT ----------------

  Future<bool> logout() async {
    try {
      final token = await SharedPrefHelper.getAuthToken();

      if (token.isEmpty) {
        debugPrint("⚠️ No token found — treating as logged out");
        return true;
      }

      debugPrint("📤 LOGGING OUT USER");

      try {
        final response = await _dioClient.dio.post(
          ApiConstants.logout,
          options: Options(
            headers: {
              'Authorization': 'Bearer $token',
              'Accept': 'application/json',
            },
          ),
        );

        debugPrint("✅ LOGOUT STATUS: ${response.statusCode}");
      } catch (e) {
        debugPrint("⚠️ Server logout failed, proceeding with local logout");
      }
      await SharedPrefHelper.clearAuthToken();

      // 2. Clear all cached data
      await CacheManager.clearAllCache();

      // 3. Print cache stats to verify
      await CacheManager.printCacheStats();

      debugPrint("🧹 TOKEN CLEARED — USER LOGGED OUT");

      return true;
    } catch (e) {
      debugPrint("❌ LOGOUT ERROR: $e");
      await SharedPrefHelper.clearAuthToken();
      return true;
    }
  }

  Future<bool> requestPasswordOtp(String email) async {
    try {
      debugPrint("📤 REQUESTING PASSWORD OTP FOR: $email");

      final response = await _dioClient.dio.post(
        ApiConstants.requestPasswordOtp,
        data: '"$email"',
        options: Options(
          headers: const {
            'Accept': 'application/json',
            'Content-Type': 'application/json',
          },
        ),
      );
      debugPrint("✅ PASSWORD OTP : ${response.data}");
      debugPrint("✅ PASSWORD OTP SENT: ${response.statusCode}");
      return response.statusCode == 200;
    } catch (e) {
      // debugPrint("❌ PASSWORD OTP ERROR: ${e.response?.data}");
      if (e is DioException) {
        throw Exception(ExceptionHandler.handle(e));
      } else {
        throw Exception(e.toString());
      }
    }
  }

  Future<bool> verifyPasswordOtp({
    required String email,
    required String otp,
  }) async {
    try {
      debugPrint("📤 VERIFYING PASSWORD OTP FOR: $email");

      final response = await _dioClient.dio.post(
        ApiConstants.confirmPasswordOtp,
        data: {"email": email.trim(), "otp": otp.trim()},
      );

      debugPrint("✅ PASSWORD OTP VERIFIED");
      return response.statusCode == 200;
    } catch (e) {
      // debugPrint("❌ PASSWORD OTP VERIFY ERROR: ${e.response?.data}");
      // throw Exception(e.response?.data ?? "Invalid or expired OTP");
      if (e is DioException) {
        throw Exception(ExceptionHandler.handle(e));
      } else {
        throw Exception(e.toString());
      }
    }
  }

  Future<bool> resetPassword({
    required String email,
    required String newPassword,
  }) async {
    try {
      final token = await SharedPrefHelper.getAuthToken();

      debugPrint("🔐 RESET PASSWORD TOKEN: $token");

      final response = await _dioClient.dio.post(
        ApiConstants.passwordRecovery,
        data: {
          "email": email.trim(),
          "newPassword": newPassword,
        },
        options: Options(
          headers: {
            "Authorization": "Bearer $token",
            "Content-Type": "application/json",
          },
        ),
      );

      return response.statusCode == 200;
    } catch (e) {
      // debugPrint("❌ PASSWORD RESET ERROR: ${e.response?.data}");
      // throw Exception(e.response?.data ?? "Password reset failed");
      if (e is DioException) {
        throw Exception(ExceptionHandler.handle(e));
      } else {
        throw Exception(e.toString());
      }
    }
  }

  // ---------------- ERROR HANDLER ----------------

  // String _handleDioError(DioException error) {
  //   switch (error.type) {
  //     case DioExceptionType.connectionTimeout:
  //       return 'Connection timeout. Please try again.';
  //     case DioExceptionType.sendTimeout:
  //       return 'Send timeout. Please try again.';
  //     case DioExceptionType.receiveTimeout:
  //       return 'Receive timeout. Please try again.';
  //     case DioExceptionType.badResponse:
  //       final statusCode = error.response?.statusCode;
  //       final data = error.response?.data;

  //       if (statusCode == 500) {
  //         if (data is Map<String, dynamic>) {
  //           final message = data['message'] ?? data['Message'];
  //           final innerError = data['innerError'] ?? data['InnerException'];
  //           if (message != null)
  //             return innerError != null
  //                 ? '$message: $innerError'
  //                 : message.toString();
  //         }
  //         if (data is String) return data;
  //         return 'Server error. Please contact support.';
  //       }

  //       if (data != null) {
  //         if (data is String) return data;
  //         if (data is Map<String, dynamic>)
  //           return data['message'] ?? 'Server error: $statusCode';
  //       }
  //       return 'Server error: $statusCode';

  //     case DioExceptionType.cancel:
  //       return 'Request cancelled.';
  //     case DioExceptionType.connectionError:
  //       return 'No internet connection. Please check your network.';
  //     case DioExceptionType.badCertificate:
  //       return 'Security certificate error.';
  //     case DioExceptionType.unknown:
  //       return 'Network error. Please try again.';
  //     default:
  //       return 'Something went wrong. Please try again.';
  //   }
  // }
}
