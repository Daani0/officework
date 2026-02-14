// lib/core/services/service_manager_enhanced.dart

import 'package:flutter/material.dart';
import '../constants/cache_manager.dart';
import '../constants/dio_client.dart';
import 'preload_config.dart';

class ServiceManager {
  static bool _isInitialized = false;
  static DioClient? _dioClient;

  static Future<void> Function()? _unauthorizedHandler;

  static final Map<String, bool> _serviceStatus = {};
  static final Map<String, dynamic> _serviceErrors = {};

  /// Initialize all services
  static Future<void> initialize() async {
    if (_isInitialized) {
      debugPrint('⚠️ ServiceManager already initialized');
      return;
    }

    debugPrint('🔧 ServiceManager: Starting initialization...');

    try {
      await _initializeCriticalServices();
      await _initializeOptionalServices();

      _isInitialized = true;
      debugPrint('✅ ServiceManager: All services initialized');
      _printServiceStatus();
    } catch (e, stackTrace) {
      debugPrint('❌ ServiceManager initialization failed: $e');
      debugPrint('Stack trace: $stackTrace');
      _printServiceStatus();
      rethrow;
    }
  }

  /// Attach logout handler AFTER Riverpod is ready
  static void attachUnauthorizedHandler(Future<void> Function() handler) {
    _unauthorizedHandler = handler;

    // If dio already initialized, update handler dynamically
    _dioClient?.updateUnauthorizedHandler(handler);
  }

  /// Initialize Dio HTTP client
  static Future<void> _initializeDioClient() async {
    _dioClient = DioClient(
      onUnauthorized: () async {
        debugPrint('🔒 Unauthorized access detected');

        if (_unauthorizedHandler != null) {
          await _unauthorizedHandler!.call();
        }
      },
    );
  }

  /// Initialize CacheManager
  static Future<void> _initializeCacheManager() async {
    await CacheManager.initialize();
  }

  /// Get DioClient
  static DioClient get dioClient {
    if (_dioClient == null) {
      throw StateError(
        'DioClient not initialized. Call ServiceManager.initialize() first.',
      );
    }
    return _dioClient!;
  }

  /// Initialize critical services with retry
  static Future<void> _initializeCriticalServices() async {
    for (final serviceName in PreloadConfig.criticalServices) {
      await _initializeServiceWithRetry(
        serviceName: serviceName,
        initializer: _getServiceInitializer(serviceName),
        isCritical: true,
      );
    }
  }

  /// Initialize optional services (won't throw on failure)
  static Future<void> _initializeOptionalServices() async {
    for (final serviceName in PreloadConfig.optionalServices) {
      try {
        await _initializeServiceWithRetry(
          serviceName: serviceName,
          initializer: _getServiceInitializer(serviceName),
          isCritical: false,
        );
      } catch (e) {
        debugPrint('⚠️ Optional service $serviceName failed: $e');
        _serviceStatus[serviceName] = false;
        _serviceErrors[serviceName] = e;
      }
    }
  }

  /// Initialize a service with retry logic
  static Future<void> _initializeServiceWithRetry({
    required String serviceName,
    required Future<void> Function() initializer,
    required bool isCritical,
  }) async {
    int attempts = 0;
    dynamic lastError;

    while (attempts < PreloadConfig.maxRetryAttempts) {
      try {
        attempts++;
        debugPrint('🔄 Initializing $serviceName (attempt $attempts)...');

        await initializer();

        _serviceStatus[serviceName] = true;
        debugPrint('✅ $serviceName initialized successfully');
        return;
      } catch (e, stackTrace) {
        lastError = e;
        debugPrint(
            '❌ $serviceName initialization failed (attempt $attempts): $e');

        if (attempts < PreloadConfig.maxRetryAttempts &&
            PreloadConfig.retryOnFailure) {
          debugPrint(
              '⏳ Retrying $serviceName in ${PreloadConfig.retryDelay.inSeconds}s...');
          await Future.delayed(PreloadConfig.retryDelay);
        }
      }
    }

    // All retry attempts exhausted
    _serviceStatus[serviceName] = false;
    _serviceErrors[serviceName] = lastError;

    if (isCritical) {
      throw Exception(
        'Critical service $serviceName failed after ${PreloadConfig.maxRetryAttempts} attempts: $lastError',
      );
    }
  }

  /// Get initializer function for a service
  static Future<void> Function() _getServiceInitializer(String serviceName) {
    switch (serviceName) {
      case 'DioClient':
        return _initializeDioClient;
      case 'SharedPreferences':
        return _initializeSharedPreferences;
      case 'CacheManager':
        return _initializeCacheManager;
      // Add other services here
      default:
        return () async {
          debugPrint('⚠️ No initializer found for $serviceName');
        };
    }
  }

  /// Initialize SharedPreferences
  static Future<void> _initializeSharedPreferences() async {
    // SharedPreferences is already initialized in AppPreload
    // This is just a placeholder for the service status tracking
    debugPrint('✅ SharedPreferences already initialized');
  }

  /// Check if a specific service is initialized and healthy
  static bool isServiceHealthy(String serviceName) {
    return _serviceStatus[serviceName] ?? false;
  }

  /// Get error for a specific service (if any)
  static dynamic getServiceError(String serviceName) {
    return _serviceErrors[serviceName];
  }

  /// Check if all critical services are healthy
  static bool get areAllCriticalServicesHealthy {
    return PreloadConfig.criticalServices.every(
      (service) => _serviceStatus[service] ?? false,
    );
  }

  /// Check if services are initialized
  static bool get isInitialized => _isInitialized;

  /// Print status of all services
  static void _printServiceStatus() {
    debugPrint('━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━');
    debugPrint('📊 Service Status Report:');
    debugPrint('━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━');

    for (final entry in _serviceStatus.entries) {
      final status = entry.value ? '✅ HEALTHY' : '❌ FAILED';
      final error = _serviceErrors[entry.key];
      debugPrint('${entry.key}: $status');
      if (error != null) {
        debugPrint('  └─ Error: $error');
      }
    }

    debugPrint('━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━');
  }

  /// Get comprehensive service status
  static Map<String, dynamic> getServiceStatusReport() {
    return {
      'initialized': _isInitialized,
      'allCriticalHealthy': areAllCriticalServicesHealthy,
      'services': _serviceStatus,
      'errors': _serviceErrors,
    };
  }

  /// Reset all services (useful for testing)
  @visibleForTesting
  static void reset() {
    _isInitialized = false;
    _dioClient = null;
    _serviceStatus.clear();
    _serviceErrors.clear();
    debugPrint('🔄 ServiceManager reset');
  }

  /// Cleanup services before app termination
  static Future<void> dispose() async {
    debugPrint('🧹 ServiceManager: Cleaning up services...');

    _dioClient = null;
    _isInitialized = false;
    _serviceStatus.clear();
    _serviceErrors.clear();

    // Clear all caches
    await CacheManager.clearAllCache();

    debugPrint('✅ ServiceManager: Cleanup complete');
  }
}
