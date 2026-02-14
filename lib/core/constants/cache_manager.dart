import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

class CacheManager {
  CacheManager._();

  static SharedPreferences? _prefs;

  // Keys
  static const String _keyDashboard = 'cache_dashboard';
  static const String _keySchedules = 'cache_schedules';
  static const String _keyPatients = 'cache_patients';
  static const String _keyProfile = 'cache_profile';
  static const String _keyCacheTimestamp = 'cache_timestamp';

  // ===========================
  // INITIALIZATION
  // ===========================

  static Future<void> initialize() async {
    _prefs ??= await SharedPreferences.getInstance();
  }

  static Future<void> _ensureInitialized() async {
    if (_prefs == null) {
      _prefs = await SharedPreferences.getInstance();
    }
  }

  static bool get isInitialized => _prefs != null;

  // ===========================
  // GENERIC HELPERS
  // ===========================

  static Future<bool> _save(String key, dynamic value) async {
    await _ensureInitialized();
    try {
      final encoded = jsonEncode(value);
      await _prefs!.setString(key, encoded);
      await _prefs!.setInt(
        _keyCacheTimestamp,
        DateTime.now().millisecondsSinceEpoch,
      );
      return true;
    } catch (e) {
      debugPrint('Cache save error ($key): $e');
      return false;
    }
  }

  static Future<dynamic> _read(String key) async {
    await _ensureInitialized();
    try {
      final raw = _prefs!.getString(key);
      if (raw == null) return null;
      return jsonDecode(raw);
    } catch (e) {
      debugPrint('Cache read error ($key): $e');
      return null;
    }
  }

  static Future<bool> _remove(String key) async {
    await _ensureInitialized();
    try {
      return await _prefs!.remove(key);
    } catch (e) {
      debugPrint('Cache remove error ($key): $e');
      return false;
    }
  }

  // ===========================
  // DASHBOARD
  // ===========================

  static Future<bool> cacheDashboardState(dynamic state) async {
    return _save(_keyDashboard, state.toJson());
  }

  static Future<dynamic> getCachedDashboardState(
      dynamic Function(Map<String, dynamic>) fromJson) async {
    final data = await _read(_keyDashboard);
    if (data == null) return null;
    return fromJson(Map<String, dynamic>.from(data));
  }

  static Future<bool> clearDashboardCache() async {
    return _remove(_keyDashboard);
  }

  // ===========================
  // SCHEDULES - 🔥 FIXED
  // ===========================

  static Future<bool> cacheSchedules(List<dynamic> schedules) async {
    return _save(
      _keySchedules,
      schedules.map((e) => e.toJson()).toList(),
    );
  }

  static Future<List<T>?> getCachedSchedules<T>(
      T Function(Map<String, dynamic>) fromJson) async {
    try {
      final data = await _read(_keySchedules);
      if (data == null) return null;

      // 🔥 FIXED: Handle both List and Map cases
      if (data is List) {
        return data
            .where((item) => item != null)
            .map((item) {
              if (item is Map<String, dynamic>) {
                return fromJson(item);
              } else if (item is Map) {
                return fromJson(Map<String, dynamic>.from(item));
              } else {
                debugPrint(
                    '⚠️ Unexpected schedule item type: ${item.runtimeType}');
                return null;
              }
            })
            .where((item) => item != null)
            .cast<T>()
            .toList();
      } else if (data is Map) {
        // Single schedule stored as map - convert to list
        final map = data is Map<String, dynamic>
            ? data
            : Map<String, dynamic>.from(data);
        return [fromJson(map)];
      }

      debugPrint('⚠️ Unexpected schedules cache type: ${data.runtimeType}');
      return null;
    } catch (e, stackTrace) {
      debugPrint('❌ Error getting cached schedules: $e');
      debugPrint('Stack trace: $stackTrace');
      return null;
    }
  }

  // ===========================
  // PATIENTS - 🔥 FIXED
  // ===========================

  static Future<bool> cachePatientList(List<dynamic> patients) async {
    return _save(
      _keyPatients,
      patients.map((e) => e.toJson()).toList(),
    );
  }

  static Future<List<T>?> getCachedPatientList<T>(
      T Function(Map<String, dynamic>) fromJson) async {
    try {
      final data = await _read(_keyPatients);
      if (data == null) return null;

      // 🔥 FIXED: Handle both List and Map cases
      if (data is List) {
        return data
            .where((item) => item != null)
            .map((item) {
              if (item is Map<String, dynamic>) {
                return fromJson(item);
              } else if (item is Map) {
                return fromJson(Map<String, dynamic>.from(item));
              } else {
                debugPrint(
                    '⚠️ Unexpected patient item type: ${item.runtimeType}');
                return null;
              }
            })
            .where((item) => item != null)
            .cast<T>()
            .toList();
      } else if (data is Map) {
        // Single patient stored as map - convert to list
        final map = data is Map<String, dynamic>
            ? data
            : Map<String, dynamic>.from(data);
        return [fromJson(map)];
      }

      debugPrint('⚠️ Unexpected patients cache type: ${data.runtimeType}');
      return null;
    } catch (e, stackTrace) {
      debugPrint('❌ Error getting cached patients: $e');
      debugPrint('Stack trace: $stackTrace');
      return null;
    }
  }

  static Future<bool> clearPatientListCache() async {
    return _remove(_keyPatients);
  }

  // ===========================
  // PROFILE
  // ===========================

  static Future<bool> cacheProfile(dynamic profile) async {
    return _save(_keyProfile, profile.toJson());
  }

  static Future<T?> getCachedProfile<T>(
      T Function(Map<String, dynamic>) fromJson) async {
    final data = await _read(_keyProfile);
    if (data == null) return null;

    return fromJson(Map<String, dynamic>.from(data));
  }

  static Future<bool> clearProfileCache() async {
    return _remove(_keyProfile);
  }

  // ===========================
  // CACHE STATUS
  // ===========================

  static Future<bool> hasCachedData() async {
    await _ensureInitialized();
    return _prefs!.containsKey(_keyDashboard) ||
        _prefs!.containsKey(_keySchedules) ||
        _prefs!.containsKey(_keyPatients) ||
        _prefs!.containsKey(_keyProfile);
  }

  static Future<Map<String, bool>> getCacheStatus() async {
    await _ensureInitialized();
    return {
      'dashboard': _prefs!.containsKey(_keyDashboard),
      'schedules': _prefs!.containsKey(_keySchedules),
      'patients': _prefs!.containsKey(_keyPatients),
      'profile': _prefs!.containsKey(_keyProfile),
    };
  }

  static Future<Duration?> getCacheAge() async {
    await _ensureInitialized();
    final timestamp = _prefs!.getInt(_keyCacheTimestamp);
    if (timestamp == null) return null;

    final cachedTime = DateTime.fromMillisecondsSinceEpoch(timestamp);
    return DateTime.now().difference(cachedTime);
  }

  static Future<bool> clearAllCache() async {
    await _ensureInitialized();
    try {
      await _prefs!.remove(_keyDashboard);
      await _prefs!.remove(_keySchedules);
      await _prefs!.remove(_keyPatients);
      await _prefs!.remove(_keyProfile);
      await _prefs!.remove(_keyCacheTimestamp);
      return true;
    } catch (e) {
      debugPrint('Clear all cache error: $e');
      return false;
    }
  }

  static Future<void> printCacheStats() async {
    await _ensureInitialized();
    final status = await getCacheStatus();
    final age = await getCacheAge();

    debugPrint('===== CACHE STATUS =====');
    debugPrint('Dashboard: ${status['dashboard']}');
    debugPrint('Schedules: ${status['schedules']}');
    debugPrint('Patients: ${status['patients']}');
    debugPrint('Profile: ${status['profile']}');
    debugPrint('Cache age: ${age?.inMinutes ?? 'N/A'} minutes');
    debugPrint('========================');
  }
}
