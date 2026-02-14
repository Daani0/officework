import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/constants/Responsive_utils.dart';
import '../../../../core/theme/app_theme.dart';
import 'package:go_router/go_router.dart';
import '../../../routes/app_router.dart';
import '../../auth/service/auth_provider.dart';
import '../../auth/model/auth_model.dart';

class SplashScreen extends ConsumerStatefulWidget {
  const SplashScreen({super.key});

  @override
  ConsumerState<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends ConsumerState<SplashScreen> {
  late final DateTime _startTime;
  bool _navigated = false;
  late final ProviderSubscription<AuthState> _authSubscription;

  @override
  void initState() {
    super.initState();
    _startTime = DateTime.now();

    _authSubscription = ref.listenManual<AuthState>(
      authProvider,
      (previous, next) async {
        if (!next.isInitialized || _navigated) return;

        _navigated = true;

        final elapsed = DateTime.now().difference(_startTime);
        const minDuration = Duration(seconds: 2);

        if (elapsed < minDuration) {
          await Future.delayed(minDuration - elapsed);
        }

        if (!mounted) return;

        if (next.isAuthenticated) {
          context.go(AppRoutes.home);
        } else {
          context.go(AppRoutes.login);
        }
      },
    );
  }

  @override
  void dispose() {
    _authSubscription.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              AppColors.loginGreen,
              AppColors.greenbg,
              AppColors.loginGreen.withOpacity(0.8),
            ],
          ),
        ),
        child: SafeArea(
          child: Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                _PulseAnimation(
                  child: Icon(
                    Icons.medical_services_rounded,
                    size: ResponsiveUtils.isDesktop(context)
                        ? 100
                        : ResponsiveUtils.isTablet(context)
                            ? 90
                            : 80,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 20),
                const Text(
                  'BookEHealth',
                  style: TextStyle(
                    fontSize: 32,
                    fontWeight: FontWeight.w800,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 10),
                const Text(
                  'App for doctors and healthcare professionals',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Colors.white70,
                  ),
                ),
                const SizedBox(height: 40),
                const ResponsiveThreeDotsLoader(),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _PulseAnimation extends StatefulWidget {
  final Widget child;

  const _PulseAnimation({required this.child});

  @override
  State<_PulseAnimation> createState() => _PulseAnimationState();
}

class _PulseAnimationState extends State<_PulseAnimation>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2000),
    )..repeat(reverse: true);

    _animation = Tween<double>(begin: 0.95, end: 1.05).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _animation,
      builder: (context, child) {
        return Transform.scale(
          scale: _animation.value,
          child: widget.child,
        );
      },
    );
  }
}

class ResponsiveThreeDotsLoader extends StatefulWidget {
  const ResponsiveThreeDotsLoader({super.key});

  @override
  State<ResponsiveThreeDotsLoader> createState() =>
      _ResponsiveThreeDotsLoaderState();
}

class _ResponsiveThreeDotsLoaderState extends State<ResponsiveThreeDotsLoader>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Widget _dot(BuildContext context, double delay) {
    final dotSize = ResponsiveUtils.isDesktop(context)
        ? 12.0
        : ResponsiveUtils.isTablet(context)
            ? 10.0
            : 9.0;

    return AnimatedBuilder(
      animation: _controller,
      builder: (_, child) {
        final value = (_controller.value + delay) % 1;
        final scale = 0.5 + (value < 0.5 ? value : 1 - value) * 1.0;
        final opacity = 0.4 + (value < 0.5 ? value : 1 - value) * 0.6;

        return Transform.scale(
          scale: scale,
          child: Opacity(
            opacity: opacity,
            child: child,
          ),
        );
      },
      child: Container(
        width: dotSize,
        height: dotSize,
        decoration: BoxDecoration(
          color: Colors.white,
          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(
              color: Colors.white.withOpacity(0.5),
              blurRadius: 4,
              spreadRadius: 1,
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        _dot(context, 0.0),
        SizedBox(
          width: ResponsiveUtils.isDesktop(context)
              ? 10.0
              : ResponsiveUtils.isTablet(context)
                  ? 8.0
                  : 7.0,
        ),
        _dot(context, 0.2),
        SizedBox(
          width: ResponsiveUtils.isDesktop(context)
              ? 10.0
              : ResponsiveUtils.isTablet(context)
                  ? 8.0
                  : 7.0,
        ),
        _dot(context, 0.4),
      ],
    );
  }
}
