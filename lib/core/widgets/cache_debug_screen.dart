// lib/presentation/features/debug/cache_debug_screen.dart

import 'package:flutter/material.dart';
import '../../presentation/features/dashboard/controller/dashboard_controller.dart';
import '../../presentation/features/dashboard/models/healthcare_schedule.dart';
import '../../presentation/features/patients/models/patient_model.dart';
import '../../presentation/features/profile/models/user_profile_model.dart';
import '../constants/cache_manager.dart';

/// Debug screen to test and monitor cache functionality
class CacheDebugScreen extends StatefulWidget {
  const CacheDebugScreen({super.key});

  @override
  State<CacheDebugScreen> createState() => _CacheDebugScreenState();
}

class _CacheDebugScreenState extends State<CacheDebugScreen> {
  Map<String, bool> cacheStatus = {};
  Duration? cacheAge;
  bool isLoading = true;
  String? errorMessage;

  @override
  void initState() {
    super.initState();
    _loadCacheInfo();
  }

  Future<void> _loadCacheInfo() async {
    if (!mounted) return;

    setState(() {
      isLoading = true;
      errorMessage = null;
    });

    try {
      final status = await CacheManager.getCacheStatus();
      final age = await CacheManager.getCacheAge();

      if (!mounted) return;

      setState(() {
        cacheStatus = status;
        cacheAge = age;
        isLoading = false;
      });

      await CacheManager.printCacheStats();
    } catch (e) {
      if (!mounted) return;

      setState(() {
        errorMessage = e.toString();
        isLoading = false;
      });

      debugPrint('❌ Error loading cache info: $e');
    }
  }

  Future<void> _testCache() async {
    try {
      debugPrint('🧪 Testing cache functionality...');

      final hasCached = await CacheManager.hasCachedData();
      debugPrint('Has cached data: $hasCached');

      final dashboardCache = await CacheManager.getCachedDashboardState(
        (json) => DashboardState.fromJson(json),
      );

      debugPrint(
        'Dashboard cache: ${dashboardCache != null ? "✅ Found" : "❌ Not found"}',
      );

      final patientCache = await CacheManager.getCachedPatientList(
        (json) => UserHealthcareMappingModel.fromJson(json),
      );

      debugPrint(
        'Patient cache: ${patientCache != null ? "✅ Found (${patientCache.length})" : "❌ Not found"}',
      );

      final profileCache = await CacheManager.getCachedProfile(
        (json) => UserProfileModel.fromJson(json),
      );

      debugPrint(
        'Profile cache: ${profileCache != null ? "✅ Found" : "❌ Not found"}',
      );

      final scheduleCache = await CacheManager.getCachedSchedules(
        (json) => HealthcareProScheduleModel.fromJson(json),
      );

      debugPrint(
        'Schedule cache: ${scheduleCache != null ? "✅ Found (${scheduleCache.length})" : "❌ Not found"}',
      );

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Check console for cache test results'),
        ),
      );

      await _loadCacheInfo();
    } catch (e) {
      debugPrint('❌ Cache test error: $e');

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: $e')),
      );
    }
  }

  Future<void> _clearAllCache() async {
    try {
      await CacheManager.clearAllCache();
      await _loadCacheInfo();

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('✅ All cache cleared')),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('❌ Error: $e')),
      );
    }
  }

  String _formatCacheAge() {
    if (cacheAge == null) return 'No cache available';

    final hours = cacheAge!.inHours;
    final minutes = cacheAge!.inMinutes % 60;

    if (hours == 0 && minutes == 0) {
      return 'Just now';
    }

    return '${hours}h ${minutes}m ago';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Cache Debug'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadCacheInfo,
            tooltip: 'Refresh',
          ),
        ],
      ),
      body: _buildBody(),
    );
  }

  Widget _buildBody() {
    if (isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (errorMessage != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.error, size: 48, color: Colors.red),
              const SizedBox(height: 16),
              Text(
                'Error: $errorMessage',
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: _loadCacheInfo,
                child: const Text('Retry'),
              ),
            ],
          ),
        ),
      );
    }

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        _buildCacheAgeCard(),
        const SizedBox(height: 16),
        _buildCacheStatusCard(),
        const SizedBox(height: 16),
        _buildActionsCard(),
        const SizedBox(height: 16),
        _buildInfoCard(),
      ],
    );
  }

  Widget _buildCacheAgeCard() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Cache Age',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              _formatCacheAge(),
              style: TextStyle(
                fontSize: 16,
                color: cacheAge != null ? Colors.green : Colors.grey,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCacheStatusCard() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Cache Status',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            if (cacheStatus.isEmpty)
              const Text('No cache data found')
            else
              ...cacheStatus.entries.map(
                (entry) => Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        entry.key.toUpperCase(),
                        style: const TextStyle(fontSize: 16),
                      ),
                      Icon(
                        entry.value ? Icons.check_circle : Icons.cancel,
                        color: entry.value ? Colors.green : Colors.red,
                      ),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildActionsCard() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text(
              'Actions',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            ElevatedButton.icon(
              onPressed: _testCache,
              icon: const Icon(Icons.science),
              label: const Text('Test Cache'),
            ),
            const SizedBox(height: 12),
            ElevatedButton.icon(
              onPressed: () async {
                await CacheManager.clearDashboardCache();
                await _loadCacheInfo();
                if (!mounted) return;
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Dashboard cache cleared')),
                );
              },
              icon: const Icon(Icons.dashboard),
              label: const Text('Clear Dashboard Cache'),
              style: ElevatedButton.styleFrom(backgroundColor: Colors.orange),
            ),
            const SizedBox(height: 12),
            ElevatedButton.icon(
              onPressed: () async {
                await CacheManager.clearPatientListCache();
                await _loadCacheInfo();
                if (!mounted) return;
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Patient list cache cleared')),
                );
              },
              icon: const Icon(Icons.people),
              label: const Text('Clear Patient Cache'),
              style: ElevatedButton.styleFrom(backgroundColor: Colors.orange),
            ),
            const SizedBox(height: 12),
            ElevatedButton.icon(
              onPressed: _clearAllCache,
              icon: const Icon(Icons.delete_forever),
              label: const Text('Clear ALL Cache'),
              style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoCard() {
    return Card(
      color: Colors.blue.shade50,
      child: const Padding(
        padding: EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'How Cache Works',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
            SizedBox(height: 12),
            Text(
              '• Cache loads instantly on app start\n'
              '• Fresh data fetches in background\n'
              '• Cache expires after 7 days\n'
              '• All cache clears on logout\n'
              '• Use "Test Cache" to verify',
            ),
          ],
        ),
      ),
    );
  }
}
