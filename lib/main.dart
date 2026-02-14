// lib/main.dart

import 'package:doctor_app/core/constants/cache_manager.dart';
import 'package:doctor_app/core/constants/sharedPref.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'core/widgets/app_preload_files.dart';
import 'core/widgets/preload_error_screens.dart';
import 'core/widgets/service_manager.dart';
import 'presentation/features/auth/service/auth_provider.dart';
import 'presentation/routes/app_router.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);

  try {
    /// ✅ Initialize SharedPrefs first
    await SharedPrefHelper.init();

    /// ✅ ONE-TIME CACHE FIX
    final needsCacheClear =
        await SharedPrefHelper.getBool('cache_cleared_v1') ?? false;

    if (!needsCacheClear) {
      debugPrint('🗑️ Clearing old cache (one-time fix)...');
      await CacheManager.clearAllCache();
      await SharedPrefHelper.setBool('cache_cleared_v1', true);
      debugPrint('✅ Cache cleared');
    }

    /// ✅ Continue normal preload
    await AppPreload.initialize();

    runApp(
      const ProviderScope(
        child: MyApp(),
      ),
    );
  } catch (error, stackTrace) {
    debugPrint('❌ Failed to initialize app: $error');
    debugPrint('Stack trace: $stackTrace');

    runApp(
      PreloadErrorScreen(
        error: error,
        onRetry: () async {
          try {
            AppPreload.reset();
            await AppPreload.initialize();
            runApp(const ProviderScope(child: MyApp()));
          } catch (retryError) {
            debugPrint('❌ Retry failed: $retryError');
            runApp(
              PreloadErrorScreen(
                error: retryError,
                onRetry: () => main(),
              ),
            );
          }
        },
      ),
    );
  }
}

class MyApp extends ConsumerStatefulWidget {
  const MyApp({super.key});

  @override
  ConsumerState<MyApp> createState() => _MyAppState();
}

class _MyAppState extends ConsumerState<MyApp> {
  @override
  void initState() {
    super.initState();

    // Attach unauthorized handler ONCE
    ServiceManager.attachUnauthorizedHandler(() async {
      await ref.read(authProvider.notifier).logout();
    });
  }

  @override
  Widget build(BuildContext context) {
    final router = ref.watch(routerProvider);

    return MaterialApp.router(
      title: 'Healthcare App',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        primarySwatch: Colors.blue,
        scaffoldBackgroundColor: Colors.white,
      ),
      routerConfig: router,
    );
  }
}
