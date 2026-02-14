import 'package:doctor_app/presentation/features/dashboard/controller/dashboard_controller.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../../core/constants/sharedPref.dart';
import '../../../../core/providers/auth_service_provider.dart';
import 'auth_service.dart';
import '../model/auth_model.dart';
import 'package:jwt_decoder/jwt_decoder.dart';

import 'google_services.dart';

class AuthNotifier extends StateNotifier<AuthState> {
  final Ref ref;
  final AuthService _authService;
  final GoogleAuthService _googleAuthService;

  SharedPreferences? _prefs;

  AuthNotifier(
    this.ref,
    this._authService,
    this._googleAuthService,
  ) : super(AuthState(isLoading: true)) {
    _init();
  }

  Future<void> _init() async {
    await SharedPrefHelper.init();
    _prefs = await SharedPreferences.getInstance();
    _loadSavedAuth();
  }

  Future<void> _loadSavedAuth() async {
    try {
      final token = await SharedPrefHelper.getAuthToken();
      final email = await SharedPrefHelper.getUserEmail();
      final id = await SharedPrefHelper.getUserId();
      final name = await SharedPrefHelper.getUserName();
      final phone = await SharedPrefHelper.getUserPhone();

      if (token.isNotEmpty) {
        if (JwtDecoder.isExpired(token)) {
          await logout();
          return;
        }

        final user = UserData(
          id: id ?? 0,
          fullName: name ?? email!.split('@').first,
          email: email!,
          phone: phone ?? '',
        );

        state = state.copyWith(
          isAuthenticated: true,
          token: token,
          user: user,
          isLoading: false,
          isInitialized: true,
        );
        return;
      }
    } catch (_) {
      await logout();
    }

    state = state.copyWith(isLoading: false, isInitialized: true);
  }

  Future<void> _saveAuthData(String token, UserData user) async {
    await SharedPrefHelper.setAuthToken(token);
    await SharedPrefHelper.setUserEmail(user.email);
    await SharedPrefHelper.setUserId(user.id);
    await SharedPrefHelper.setUserName(user.fullName);
    await SharedPrefHelper.setUserPhone(user.phone);
  }

  Future<void> verifySignupOtp({
    required String email,
    required String otp,
  }) async {
    state = state.copyWith(isLoading: true, errorMessage: null);

    try {
      final result = await _authService.verifyOtp(email: email, otp: otp);
      final token = result['token'] as String;
      final decoded = result['decoded'] as Map<String, dynamic>;

      debugPrint('🔍 Decoded JWT claims: $decoded');

      final userIdRaw = decoded[
              'http://schemas.xmlsoap.org/ws/2005/05/identity/claims/nameidentifier'] ??
          decoded['Id'];

      final userEmail = decoded[
              'http://schemas.xmlsoap.org/ws/2005/05/identity/claims/emailaddress'] ??
          decoded['Email'] ??
          email;

      final userName = decoded[
              'http://schemas.xmlsoap.org/ws/2005/05/identity/claims/name'] ??
          decoded['Name'] ??
          email.split('@').first;

      int userId;
      if (userIdRaw == null) {
        debugPrint('⚠️ No user ID in token, using 0');
        userId = 0;
      } else if (userIdRaw is int) {
        userId = userIdRaw;
      } else if (userIdRaw is String) {
        userId = int.tryParse(userIdRaw) ?? 0;
      } else {
        userId = int.tryParse(userIdRaw.toString()) ?? 0;
      }

      debugPrint('✅ Extracted userId: $userId');
      debugPrint('✅ Extracted email: $userEmail');
      debugPrint('✅ Extracted name: $userName');

      final user = UserData(
        id: userId,
        email: userEmail.toString(),
        fullName: userName.toString(),
        phone: '',
      );

      await _saveAuthData(token, user);

      state = state.copyWith(
        isAuthenticated: true,
        token: token,
        user: user,
        isLoading: false,
      );

      debugPrint('✅ OTP verification complete - user authenticated');
    } catch (e, stackTrace) {
      debugPrint('❌ OTP Verification Error: $e');
      debugPrint('Stack trace: $stackTrace');

      state = state.copyWith(
        isLoading: false,
        errorMessage: e.toString().replaceFirst('Exception: ', ''),
      );
    }
  }

  Future<void> register({
    required String fullName,
    required String email,
    required String phone,
    required String password,
    int? specializationId,
    int? stateId, // ✅ Back to int
    int? countryId, // ✅ Back to int
  }) async {
    state = state.copyWith(
      isLoading: true,
      errorMessage: null,
      registrationSuccess: false,
    );

    try {
      final request = RegisterRequest(
        fullName: fullName,
        email: email,
        phone: phone,
        password: password,
        specializationId: specializationId,
        stateId: stateId, // ✅ Pass ID
        countryId: countryId, // ✅ Pass ID
      );

      final response = await _authService.register(request);

      state = state.copyWith(
        isLoading: false,
        registrationSuccess: true,
        errorMessage: response.isActive ? null : 'Registration successful!',
      );
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        registrationSuccess: false,
        errorMessage: e.toString().replaceFirst('Exception: ', ''),
      );
    }
  }

  void clearError() {
    state = state.copyWith(errorMessage: null);
  }

  Future<void> login(String email, String password) async {
    state = state.copyWith(isLoading: true, errorMessage: null);

    try {
      final request = LoginRequest(email: email, password: password);
      final response = await _authService.login(request);

      final token = response.token;
      if (token == null || token.isEmpty) {
        throw Exception("Token missing");
      }

      final decoded = JwtDecoder.decode(token);

      final userIdRaw = decoded[
              'http://schemas.xmlsoap.org/ws/2005/05/identity/claims/nameidentifier'] ??
          decoded['Id'];

      final userEmail = decoded[
              'http://schemas.xmlsoap.org/ws/2005/05/identity/claims/emailaddress'] ??
          decoded['Email'] ??
          email;

      final userName = decoded[
              'http://schemas.xmlsoap.org/ws/2005/05/identity/claims/name'] ??
          decoded['Name'] ??
          email.split('@').first;

      final user = UserData(
        id: int.tryParse(userIdRaw.toString()) ?? 0,
        email: userEmail.toString(),
        fullName: userName.toString(),
        phone: '',
      );

      await _saveAuthData(token, user);

      state = state.copyWith(
        isAuthenticated: true,
        token: token,
        user: user,
        isLoading: false,
      );
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        errorMessage: e.toString().replaceFirst('Exception: ', ''),
      );
    }
  }

  Future<void> loginWithGoogle() async {
    state = state.copyWith(isLoading: true, errorMessage: null);

    try {
      final result = await _googleAuthService.signInWithGoogle();

      if (result == null) {
        state = state.copyWith(isLoading: false);
        return;
      }

      final String token = result['token'] as String;
      final UserData user = result['user'] as UserData;

      await _saveAuthData(token, user);

      state = state.copyWith(
        isAuthenticated: true,
        token: token,
        user: user,
        isLoading: false,
      );
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        errorMessage: e.toString().replaceFirst('Exception: ', ''),
      );
    }
  }

  Future<void> logout() async {
    await _authService.logout();
    await _googleAuthService.signOutGoogle();
    await SharedPrefHelper.clearAuthToken();
    state = AuthState(isInitialized: true, isAuthenticated: false);
  }

  /// Reset registration success flag
  void resetRegistrationSuccess() {
    state = state.copyWith(registrationSuccess: false);
  }
}

/// Provider for GoogleAuthService
final googleAuthServiceProvider = Provider<GoogleAuthService>((ref) {
  return GoogleAuthService();
});

final StateNotifierProvider<AuthNotifier, AuthState> authProvider =
    StateNotifierProvider<AuthNotifier, AuthState>((ref) {
  final authService = ref.watch(authServiceProvider);
  final googleAuthService = ref.watch(googleAuthServiceProvider);

  return AuthNotifier(
    ref,
    authService,
    googleAuthService,
  );
});
