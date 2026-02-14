// lib/core/preload/app_preload.dart

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../constants/cache_manager.dart';
import '../constants/sharedPref.dart';
import 'service_manager.dart';

/// Central preload manager for initializing critical services
/// before the app widget tree is built.
class AppPreload {
  static bool _isInitialized = false;

  /// Initialize all critical services
  static Future<void> initialize() async {
    if (_isInitialized) {
      debugPrint('⚠️ AppPreload already initialized, skipping...');
      return;
    }

    debugPrint('🚀 Starting AppPreload initialization...');

    try {
      // ⚠️ Do NOT call ensureInitialized here
      // It must only be called in main()

      // 1️⃣ Initialize SharedPreferences (base dependency)
      await SharedPrefHelper.init();
      debugPrint('✅ SharedPreferences initialized');

      // 2️⃣ Initialize CacheManager (FIX for your caching errors)
      await CacheManager.initialize();
      debugPrint('✅ CacheManager initialized');

      // 3️⃣ Initialize ServiceManager (API, interceptors, etc.)
      await ServiceManager.initialize();
      debugPrint('✅ ServiceManager initialized');

      // 4️⃣ Configure system UI overlay style
      SystemChrome.setSystemUIOverlayStyle(
        const SystemUiOverlayStyle(
          statusBarColor: Colors.transparent,
          statusBarIconBrightness: Brightness.dark,
          systemNavigationBarColor: Colors.white,
          systemNavigationBarIconBrightness: Brightness.dark,
        ),
      );
      debugPrint('✅ System UI overlay configured');

      _isInitialized = true;
      debugPrint('🎉 AppPreload initialization complete!');
    } catch (e, stackTrace) {
      debugPrint('❌ AppPreload initialization failed: $e');
      debugPrint('Stack trace: $stackTrace');
      rethrow;
    }
  }

  static bool get isInitialized => _isInitialized;

  @visibleForTesting
  static void reset() {
    _isInitialized = false;
    ServiceManager.reset();
  }
}
