import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SharedPrefHelper {
  static SharedPreferences? _prefs;

  /// ---------------- KEYS ----------------
  // Auth & User
  static const _tokenKey = 'auth_token';
  static const _isLoggedInKey = 'is_logged_in';
  static const _userIdKey = 'user_id';
  static const _userEmailKey = 'user_email';
  static const _fullNameKey = 'full_name';
  static const _phoneKey = 'phone';
  static const _genderKey = 'gender';
  static const _ageKey = 'age';
  static const _profilePictureKey = 'profile_picture';

  // Healthcare
  static const _healthcareIdKey = 'healthcare_id';

  // Profile
  static const _profileCompletionKey = 'profile_completion';
  static const _isVerifiedKey = 'is_verified';

  // Cache
  static const cacheRecentPatientsKey = 'cache_recent_patients';
  static const cacheAllPatientsKey = 'cache_all_patients';
  static const cacheStatsKey = 'cache_stats';
  static const cacheSchedulesKey = 'cache_schedules';

  // Location
  static const _latitudeKey = 'user_latitude';
  static const _longitudeKey = 'user_longitude';
  static const _addressKey = 'user_address';

  /// ---------------- INIT ----------------
  static Future<void> init() async {
    _prefs ??= await SharedPreferences.getInstance();
  }

  static Future<bool?> getBool(String key) async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(key);
  }

  static Future<bool> setBool(String key, bool value) async {
    final prefs = await SharedPreferences.getInstance();
    return await prefs.setBool(key, value);
  }

  /// ---------------- AUTH ----------------
  static Future<void> saveAuth({
    required String token,
    required int userId,
    required String email,
    required String fullName,
  }) async {
    await init();
    await _prefs!
      ..setString(_tokenKey, token)
      ..setBool(_isLoggedInKey, true)
      ..setInt(_userIdKey, userId)
      ..setString(_userEmailKey, email)
      ..setString(_fullNameKey, fullName);
  }

  static Future<String> getAuthToken() async {
    await init();
    return _prefs!.getString(_tokenKey) ?? '';
  }

  static Future<void> clearAuthToken() async {
    await init();
    await _prefs!
      ..remove(_tokenKey)
      ..remove(_isLoggedInKey)
      ..remove(_userIdKey)
      ..remove(_userEmailKey)
      ..remove(_fullNameKey)
      ..remove(_healthcareIdKey)
      ..remove(_profileCompletionKey)
      ..remove(_isVerifiedKey);
  }

  static Future<bool> isLoggedIn() async {
    await init();
    return (_prefs!.getBool(_isLoggedInKey) ?? false) &&
        (_prefs!.getString(_tokenKey)?.isNotEmpty ?? false);
  }

  static Future<bool> setAuthToken(String token) async {
    await init();
    final result = await _prefs!.setString(_tokenKey, token);
    if (result) await _prefs!.setBool(_isLoggedInKey, true);
    return result;
  }

  /// ---------------- USER ----------------
  static Future<int?> getUserId() async {
    await init();
    return _prefs!.getInt(_userIdKey);
  }

  static Future<bool> setUserId(int id) async {
    await init();
    return _prefs!.setInt(_userIdKey, id);
  }

  static Future<String?> getUserEmail() async {
    await init();
    return _prefs!.getString(_userEmailKey);
  }

  static Future<bool> setUserEmail(String email) async {
    await init();
    return _prefs!.setString(_userEmailKey, email);
  }

  static Future<String?> getUserName() async {
    await init();
    return _prefs!.getString(_fullNameKey);
  }

  static Future<bool> setUserName(String name) async {
    await init();
    return _prefs!.setString(_fullNameKey, name);
  }

  static Future<String?> getUserPhone() async {
    await init();
    return _prefs!.getString(_phoneKey);
  }

  static Future<bool> setUserPhone(String phone) async {
    await init();
    return _prefs!.setString(_phoneKey, phone);
  }

  static Future<String?> getProfilePicture() async {
    await init();
    return _prefs!.getString(_profilePictureKey);
  }

  static Future<bool> setProfilePicture(String picture) async {
    await init();
    return _prefs!.setString(_profilePictureKey, picture);
  }

  /// ---------------- HEALTHCARE ----------------
  static Future<void> setHealthcareId(int id) async {
    await init();
    await _prefs!.setInt(_healthcareIdKey, id);
  }

  static Future<int?> getHealthcareId() async {
    await init();
    return _prefs!.getInt(_healthcareIdKey);
  }

  /// ---------------- PROFILE ----------------
  static Future<void> setProfileCompletion(int value) async {
    await init();
    await _prefs!.setInt(_profileCompletionKey, value);
  }

  static Future<int> getProfileCompletion() async {
    await init();
    return _prefs!.getInt(_profileCompletionKey) ?? 0;
  }

  static Future<void> setIsVerified(bool value) async {
    await init();
    await _prefs!.setBool(_isVerifiedKey, value);
  }

  static Future<bool> getIsVerified() async {
    await init();
    return _prefs!.getBool(_isVerifiedKey) ?? false;
  }

  /// ---------------- CACHE ----------------
  static Future<bool> setCache(String key, String value) async {
    await init();
    return _prefs!.setString(key, value);
  }

  static Future<String?> getCache(String key) async {
    await init();
    return _prefs!.getString(key);
  }

  static Future<bool> removeCache(String key) async {
    await init();
    return _prefs!.remove(key);
  }

  /// ---------------- LOCATION ----------------
  static Future<bool> setUserLocation({
    required double latitude,
    required double longitude,
    String? address,
  }) async {
    await init();
    await _prefs!
      ..setDouble(_latitudeKey, latitude)
      ..setDouble(_longitudeKey, longitude);
    if (address != null && address.isNotEmpty) {
      await _prefs!.setString(_addressKey, address);
    }
    return true;
  }

  static Future<double?> getUserLatitude() async {
    await init();
    return _prefs!.getDouble(_latitudeKey);
  }

  static Future<double?> getUserLongitude() async {
    await init();
    return _prefs!.getDouble(_longitudeKey);
  }

  static Future<String?> getUserAddress() async {
    await init();
    return _prefs!.getString(_addressKey);
  }

  static Future<Map<String, dynamic>?> getUserLocation() async {
    await init();
    final lat = _prefs!.getDouble(_latitudeKey);
    final lng = _prefs!.getDouble(_longitudeKey);
    final address = _prefs!.getString(_addressKey);
    if (lat == null || lng == null) return null;
    return {'latitude': lat, 'longitude': lng, 'address': address};
  }

  static Future<bool> hasUserLocation() async {
    await init();
    return _prefs!.containsKey(_latitudeKey) &&
        _prefs!.containsKey(_longitudeKey);
  }

  static Future<bool> clearUserLocation() async {
    await init();
    await _prefs!
      ..remove(_latitudeKey)
      ..remove(_longitudeKey)
      ..remove(_addressKey);
    return true;
  }

  /// ---------------- CLEAR ----------------
  static Future<bool> clearAll() async {
    await init();
    return _prefs!.clear();
  }

  static Future<bool> clearProfile() async {
    await init();
    await _prefs!
      ..remove(_fullNameKey)
      ..remove(_userEmailKey)
      ..remove(_phoneKey)
      ..remove(_genderKey)
      ..remove(_ageKey)
      ..remove(_profilePictureKey);
    return true;
  }
}
