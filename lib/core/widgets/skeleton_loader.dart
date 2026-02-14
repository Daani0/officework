import 'package:flutter/material.dart';

// ============================================================
// CORE SHIMMER ENGINE
// ============================================================

/// Shimmer animation widget for skeleton loading
class ShimmerWidget extends StatefulWidget {
  final Widget child;
  final Duration duration;

  const ShimmerWidget({
    super.key,
    required this.child,
    this.duration = const Duration(milliseconds: 1500),
  });

  @override
  State<ShimmerWidget> createState() => _ShimmerWidgetState();
}

class _ShimmerWidgetState extends State<ShimmerWidget>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: widget.duration)
      ..repeat();
    _animation = Tween<double>(begin: -2, end: 2).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOutSine),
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
        return ShaderMask(
          blendMode: BlendMode.srcATop,
          shaderCallback: (bounds) {
            return LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: const [
                Color(0xFFEBEBF4),
                Color(0xFFF4F4F4),
                Color(0xFFEBEBF4),
              ],
              stops: [
                _animation.value - 0.3,
                _animation.value,
                _animation.value + 0.3,
              ],
            ).createShader(bounds);
          },
          child: widget.child,
        );
      },
    );
  }
}

/// Base skeleton container — drop-in grey placeholder box
class SkeletonContainer extends StatelessWidget {
  final double? width;
  final double? height;
  final BorderRadius? borderRadius;

  const SkeletonContainer({
    super.key,
    this.width,
    this.height,
    this.borderRadius,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: const Color(0xFFE0E0E0),
        borderRadius: borderRadius ?? BorderRadius.circular(8),
      ),
    );
  }
}

// ============================================================
// DASHBOARD SCREEN SKELETON
// ============================================================

class DashboardSkeletonLoader extends StatelessWidget {
  const DashboardSkeletonLoader({super.key});

  @override
  Widget build(BuildContext context) {
    return ShimmerWidget(
      child: ListView(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        children: [
          const SizedBox(height: 8),

          // ── Header Card ──────────────────────────────────
          _DashboardHeaderSkeleton(),
          const SizedBox(height: 16),

          // ── Complete Profile Card ────────────────────────
          _CompleteProfileCardSkeleton(),
          const SizedBox(height: 24),

          // ── Quick Stats ──────────────────────────────────
          _QuickStatsSkeleton(),
          const SizedBox(height: 24),

          // ── Free Plan Card ───────────────────────────────
          _FreePlanCardSkeleton(),
          const SizedBox(height: 24),

          // ── Availability Card ────────────────────────────
          _AvailabilityCardSkeleton(),
          const SizedBox(height: 24),

          // ── Recent Patients ──────────────────────────────
          _PatientDashboardListSkeleton(),
          const SizedBox(height: 24),
        ],
      ),
    );
  }
}

class _DashboardHeaderSkeleton extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.06),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          const SkeletonContainer(
            width: 54,
            height: 54,
            borderRadius: BorderRadius.all(Radius.circular(100)),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SkeletonContainer(width: 130, height: 18),
                const SizedBox(height: 6),
                SkeletonContainer(
                  width: 90,
                  height: 14,
                  borderRadius: BorderRadius.circular(4),
                ),
              ],
            ),
          ),
          // Verified badge area
          SkeletonContainer(
            width: 72,
            height: 28,
            borderRadius: BorderRadius.circular(20),
          ),
        ],
      ),
    );
  }
}

class _CompleteProfileCardSkeleton extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      height: 140,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.06),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SkeletonContainer(width: 160, height: 16),
          const SizedBox(height: 12),
          SkeletonContainer(
            width: double.infinity,
            height: 8,
            borderRadius: BorderRadius.circular(4),
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const SkeletonContainer(width: 80, height: 14),
              SkeletonContainer(
                width: 100,
                height: 36,
                borderRadius: BorderRadius.circular(10),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _QuickStatsSkeleton extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SkeletonContainer(width: 100, height: 18),
        const SizedBox(height: 12),
        Row(
          children: List.generate(3, (i) {
            return Expanded(
              child: Container(
                margin: EdgeInsets.only(right: i < 2 ? 10 : 0),
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.06),
                      blurRadius: 6,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SkeletonContainer(
                      width: 32,
                      height: 32,
                      borderRadius: BorderRadius.all(Radius.circular(8)),
                    ),
                    const SizedBox(height: 10),
                    const SkeletonContainer(width: 40, height: 20),
                    const SizedBox(height: 4),
                    SkeletonContainer(
                      width: 60,
                      height: 12,
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ],
                ),
              ),
            );
          }),
        ),
      ],
    );
  }
}

class _FreePlanCardSkeleton extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.06),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          const SkeletonContainer(
            width: 44,
            height: 44,
            borderRadius: BorderRadius.all(Radius.circular(10)),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SkeletonContainer(width: 100, height: 16),
                const SizedBox(height: 6),
                SkeletonContainer(
                  width: double.infinity,
                  height: 12,
                  borderRadius: BorderRadius.circular(4),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          SkeletonContainer(
            width: 90,
            height: 36,
            borderRadius: BorderRadius.circular(10),
          ),
        ],
      ),
    );
  }
}

class _AvailabilityCardSkeleton extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.06),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const SkeletonContainer(width: 120, height: 18),
              SkeletonContainer(
                width: 50,
                height: 26,
                borderRadius: BorderRadius.circular(20),
              ),
            ],
          ),
          const SizedBox(height: 14),
          // Day chips row
          Row(
            children: List.generate(7, (i) {
              return Expanded(
                child: Container(
                  margin: EdgeInsets.only(right: i < 6 ? 6 : 0),
                  height: 36,
                  decoration: BoxDecoration(
                    color: const Color(0xFFE0E0E0),
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
              );
            }),
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: SkeletonContainer(
                  height: 44,
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: SkeletonContainer(
                  height: 44,
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _PatientDashboardListSkeleton extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const SkeletonContainer(width: 130, height: 18),
            SkeletonContainer(
              width: 60,
              height: 14,
              borderRadius: BorderRadius.circular(4),
            ),
          ],
        ),
        const SizedBox(height: 12),
        ...List.generate(3, (_) => _DashboardPatientRowSkeleton()),
      ],
    );
  }
}

class _DashboardPatientRowSkeleton extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          const SkeletonContainer(
            width: 42,
            height: 42,
            borderRadius: BorderRadius.all(Radius.circular(100)),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SkeletonContainer(width: 120, height: 14),
                const SizedBox(height: 5),
                SkeletonContainer(
                  width: 80,
                  height: 11,
                  borderRadius: BorderRadius.circular(4),
                ),
              ],
            ),
          ),
          SkeletonContainer(
            width: 60,
            height: 28,
            borderRadius: BorderRadius.circular(8),
          ),
        ],
      ),
    );
  }
}

// ============================================================
// PATIENT LIST SCREEN SKELETON
// ============================================================

class PatientListSkeletonLoader extends StatelessWidget {
  const PatientListSkeletonLoader({super.key});

  @override
  Widget build(BuildContext context) {
    return ShimmerWidget(
      child: Column(
        children: [
          // Search bar
          Container(
            color: Colors.white,
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
            child: SkeletonContainer(
              width: double.infinity,
              height: 48,
              borderRadius: BorderRadius.circular(12),
            ),
          ),

          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                // Stats row
                Row(
                  children: [
                    Expanded(child: _PatientStatCardSkeleton()),
                    const SizedBox(width: 12),
                    Expanded(child: _PatientStatCardSkeleton()),
                  ],
                ),
                const SizedBox(height: 20),

                // Section header
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const SkeletonContainer(width: 100, height: 18),
                    SkeletonContainer(
                      width: 70,
                      height: 14,
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ],
                ),
                const SizedBox(height: 12),

                // Patient cards
                ...List.generate(5, (_) => _PatientCardCompactSkeleton()),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _PatientStatCardSkeleton extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.06),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          SkeletonContainer(
            width: 36,
            height: 36,
            borderRadius: BorderRadius.circular(8),
          ),
          const SizedBox(width: 10),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SkeletonContainer(width: 36, height: 20),
              const SizedBox(height: 4),
              SkeletonContainer(
                width: 60,
                height: 12,
                borderRadius: BorderRadius.circular(4),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _PatientCardCompactSkeleton extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.06),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Avatar
          const SkeletonContainer(
            width: 50,
            height: 50,
            borderRadius: BorderRadius.all(Radius.circular(100)),
          ),
          const SizedBox(width: 12),

          // Info
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SkeletonContainer(width: 140, height: 16),
                const SizedBox(height: 6),
                SkeletonContainer(
                  width: 100,
                  height: 12,
                  borderRadius: BorderRadius.circular(4),
                ),
                const SizedBox(height: 6),
                SkeletonContainer(
                  width: 130,
                  height: 12,
                  borderRadius: BorderRadius.circular(4),
                ),
                const SizedBox(height: 8),
                // Tags / chips row
                Row(
                  children: [
                    SkeletonContainer(
                      width: 60,
                      height: 22,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    const SizedBox(width: 8),
                    SkeletonContainer(
                      width: 80,
                      height: 22,
                      borderRadius: BorderRadius.circular(20),
                    ),
                  ],
                ),
              ],
            ),
          ),

          // Arrow
          SkeletonContainer(
            width: 16,
            height: 16,
            borderRadius: BorderRadius.circular(4),
          ),
        ],
      ),
    );
  }
}

// ============================================================
// PATIENT DETAILS SCREEN SKELETON
// ============================================================

class PatientDetailsSkeletonLoader extends StatelessWidget {
  const PatientDetailsSkeletonLoader({super.key});

  @override
  Widget build(BuildContext context) {
    return ShimmerWidget(
      child: SingleChildScrollView(
        physics: const NeverScrollableScrollPhysics(),
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ── Basic Info Card ──────────────────────────────
            _BasicInfoCardSkeleton(),
            const SizedBox(height: 16),

            // ── Clinic Info Card ─────────────────────────────
            _DetailCardSkeleton(
              title: 'Clinic Information',
              rows: 3,
            ),
            const SizedBox(height: 16),

            // ── Professional Details Card ────────────────────
            _DetailCardSkeleton(
              title: 'Professional Details',
              rows: 5,
            ),
            const SizedBox(height: 16),

            // ── Stats Card ───────────────────────────────────
            _PatientStatsCardSkeleton(),
            const SizedBox(height: 16),

            // ── Medical History Card ─────────────────────────
            _MedicalHistoryCardSkeleton(),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }
}

class _BasicInfoCardSkeleton extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.07),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Avatar
              SkeletonContainer(
                width: 72,
                height: 72,
                borderRadius: BorderRadius.circular(16),
              ),
              const SizedBox(width: 14),

              // Name + info
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SkeletonContainer(width: 160, height: 20),
                    const SizedBox(height: 8),
                    SkeletonContainer(
                      width: 100,
                      height: 14,
                      borderRadius: BorderRadius.circular(4),
                    ),
                    const SizedBox(height: 6),
                    SkeletonContainer(
                      width: 120,
                      height: 14,
                      borderRadius: BorderRadius.circular(4),
                    ),
                    const SizedBox(height: 8),
                    // Active badge
                    SkeletonContainer(
                      width: 70,
                      height: 24,
                      borderRadius: BorderRadius.circular(20),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          // Visit stats row
          Row(
            children: List.generate(3, (i) {
              return Expanded(
                child: Column(
                  children: [
                    const SkeletonContainer(width: 40, height: 22),
                    const SizedBox(height: 4),
                    SkeletonContainer(
                      width: 60,
                      height: 12,
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ],
                ),
              );
            }),
          ),
        ],
      ),
    );
  }
}

class _DetailCardSkeleton extends StatelessWidget {
  final String title;
  final int rows;

  const _DetailCardSkeleton({required this.title, this.rows = 4});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.06),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SkeletonContainer(width: 160, height: 18),
          const SizedBox(height: 14),
          ...List.generate(rows, (i) {
            return Column(
              children: [
                Row(
                  children: [
                    SkeletonContainer(
                      width: 36,
                      height: 36,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: SkeletonContainer(
                        height: 14,
                        borderRadius: BorderRadius.circular(4),
                      ),
                    ),
                    const SizedBox(width: 20),
                    SkeletonContainer(
                      width: 80,
                      height: 14,
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ],
                ),
                if (i < rows - 1)
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 10),
                    child: Divider(height: 1),
                  )
                else
                  const SizedBox(height: 4),
              ],
            );
          }),
        ],
      ),
    );
  }
}

class _PatientStatsCardSkeleton extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.06),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: List.generate(3, (_) {
          return Column(
            children: [
              const SkeletonContainer(width: 44, height: 22),
              const SizedBox(height: 6),
              SkeletonContainer(
                width: 70,
                height: 12,
                borderRadius: BorderRadius.circular(4),
              ),
            ],
          );
        }),
      ),
    );
  }
}

class _MedicalHistoryCardSkeleton extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.06),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const SkeletonContainer(width: 140, height: 18),
              SkeletonContainer(
                width: 60,
                height: 14,
                borderRadius: BorderRadius.circular(4),
              ),
            ],
          ),
          const SizedBox(height: 14),
          ...List.generate(3, (i) {
            return Container(
              margin: const EdgeInsets.only(bottom: 10),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: const Color(0xFFF5F5F5),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const SkeletonContainer(width: 120, height: 14),
                      SkeletonContainer(
                        width: 70,
                        height: 12,
                        borderRadius: BorderRadius.circular(4),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  SkeletonContainer(
                    width: double.infinity,
                    height: 12,
                    borderRadius: BorderRadius.circular(4),
                  ),
                  const SizedBox(height: 4),
                  SkeletonContainer(
                    width: 200,
                    height: 12,
                    borderRadius: BorderRadius.circular(4),
                  ),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }
}

// ============================================================
// PROFILE SCREEN SKELETON
// Mirrors: ProfileScreen → _profileHeader + _infoCard + 4 _actionTile
// ============================================================

class ProfileScreenSkeletonLoader extends StatelessWidget {
  const ProfileScreenSkeletonLoader({super.key});

  @override
  Widget build(BuildContext context) {
    // Match ProfileScreen: Scaffold > SingleChildScrollView > Padding(wp 5)
    final avatarSize = MediaQuery.of(context).size.width * 0.28;

    return ShimmerWidget(
      child: SingleChildScrollView(
        physics: const NeverScrollableScrollPhysics(),
        padding: EdgeInsets.all(MediaQuery.of(context).size.width * 0.05),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            // ── _profileHeader ───────────────────────────────
            // Circle gradient container → CircleAvatar inside
            Container(
              width: avatarSize,
              height: avatarSize,
              decoration: BoxDecoration(
                color: const Color(0xFFE0E0E0),
                shape: BoxShape.circle,
              ),
            ),
            SizedBox(height: MediaQuery.of(context).size.height * 0.02),
            // Doctor full name  (heading1, sp 22)
            SkeletonContainer(
              width: 180,
              height: 22,
              borderRadius: BorderRadius.circular(6),
            ),
            SizedBox(height: MediaQuery.of(context).size.height * 0.005),
            // Email (bodyMedium, textLight)
            SkeletonContainer(
              width: 210,
              height: 14,
              borderRadius: BorderRadius.circular(4),
            ),

            SizedBox(height: MediaQuery.of(context).size.height * 0.03),

            // ── _infoCard ────────────────────────────────────
            // Container > Column with _infoRow + _divider × 12 fields
            _ProfileInfoCardSkeleton(),

            SizedBox(height: MediaQuery.of(context).size.height * 0.04),

            // ── 4 _actionTile rows ───────────────────────────
            // Edit Profile
            _ActionTileSkeleton(labelWidth: 88),
            // Change Password
            _ActionTileSkeleton(labelWidth: 128),
            // Help & Support
            _ActionTileSkeleton(labelWidth: 106),
            // Logout  (destructive — same shape, slightly shorter label)
            _ActionTileSkeleton(labelWidth: 56),
          ],
        ),
      ),
    );
  }
}

// 12-field info card — exact field list from _infoCard()
class _ProfileInfoCardSkeleton extends StatelessWidget {
  // (label_width, value_width) pairs — approximate real text widths
  static const _rows = <(double, double)>[
    (72, 140), // Full Name
    (44, 110), // Phone
    (52, 60), // Gender
    (90, 100), // Date of Birth
    (60, 130), // Location
    (90, 120), // Qualification
    (76, 64), // Experience
    (136, 110), // Registration Number
    (140, 100), // Registration Council
    (110, 70), // Consultation Fee
    (40, 160), // About
    (30, 32), // Age
  ];

  @override
  Widget build(BuildContext context) {
    final radius = 12.0;
    final hPad = MediaQuery.of(context).size.width * 0.04;

    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(horizontal: hPad, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(radius),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: List.generate(_rows.length * 2 - 1, (i) {
          // Odd indices → divider (matches _divider())
          if (i.isOdd) {
            return const Divider(
                height: 1, thickness: 0.7, color: Color(0xFFE8E8E8));
          }
          final row = _rows[i ~/ 2];
          return Padding(
            // Matches ResponsiveUtils.symmetric(v: 1.2) ≈ 9–10 px
            padding: const EdgeInsets.symmetric(vertical: 9),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                // Label (textLight)
                SkeletonContainer(
                  width: row.$1,
                  height: 14,
                  borderRadius: BorderRadius.circular(4),
                ),
                // Value (textDark, w500, right-aligned)
                SkeletonContainer(
                  width: row.$2,
                  height: 14,
                  borderRadius: BorderRadius.circular(4),
                ),
              ],
            ),
          );
        }),
      ),
    );
  }
}

// Single action tile — mirrors _actionTile()
// Material elevation 2 > InkWell > Row(icon + label + arrow)
class _ActionTileSkeleton extends StatelessWidget {
  final double labelWidth;
  const _ActionTileSkeleton({this.labelWidth = 100});

  @override
  Widget build(BuildContext context) {
    final radius = 12.0;
    final hPad = MediaQuery.of(context).size.width * 0.04;

    return Padding(
      // Matches ResponsiveUtils.symmetric(v: 1.2)
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(radius),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.06),
              blurRadius: 6,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: hPad, vertical: 14),
          child: Row(
            children: [
              // icon (24 × 24)
              SkeletonContainer(
                width: 24,
                height: 24,
                borderRadius: BorderRadius.circular(6),
              ),
              SizedBox(width: MediaQuery.of(context).size.width * 0.04),
              // Title text
              SkeletonContainer(
                width: labelWidth,
                height: 14,
                borderRadius: BorderRadius.circular(4),
              ),
              const Spacer(),
              // arrow_forward_ios (size 16)
              SkeletonContainer(
                width: 10,
                height: 16,
                borderRadius: BorderRadius.circular(3),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ============================================================
// EDIT PROFILE SCREEN SKELETON
// ============================================================

class EditProfileSkeletonLoader extends StatelessWidget {
  const EditProfileSkeletonLoader({super.key});

  @override
  Widget build(BuildContext context) {
    return ShimmerWidget(
      child: Stack(
        children: [
          // Green gradient background
          Container(
            height: MediaQuery.of(context).size.height * 0.18,
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [Color(0xFFE9F8F3), Color(0xFF9FE3C8)],
              ),
            ),
          ),

          // White card body
          Positioned(
            top: MediaQuery.of(context).size.height * 0.18,
            left: 0,
            right: 0,
            bottom: 0,
            child: Container(
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
              ),
              padding: const EdgeInsets.fromLTRB(20, 80, 20, 100),
              child: SingleChildScrollView(
                physics: const NeverScrollableScrollPhysics(),
                child: _ProfileFormSkeleton(),
              ),
            ),
          ),

          // Avatar overlay
          Positioned(
            top: MediaQuery.of(context).size.height * 0.18 -
                MediaQuery.of(context).size.width * 0.15,
            left: 0,
            right: 0,
            child: Center(
              child: Container(
                width: MediaQuery.of(context).size.width * 0.30,
                height: MediaQuery.of(context).size.width * 0.30,
                decoration: BoxDecoration(
                  color: const Color(0xFFE0E0E0),
                  shape: BoxShape.circle,
                  border: Border.all(color: Colors.white, width: 4),
                ),
              ),
            ),
          ),

          // Bottom update button
          Positioned(
            left: 20,
            right: 20,
            bottom: 20,
            child: SkeletonContainer(
              width: double.infinity,
              height: 52,
              borderRadius: BorderRadius.circular(14),
            ),
          ),
        ],
      ),
    );
  }
}

class _ProfileFormSkeleton extends StatelessWidget {
  final List<_FieldMeta> _fields = const [
    _FieldMeta('First Name', 1),
    _FieldMeta('Last Name', 1),
    _FieldMeta('Phone', 1),
    _FieldMeta('Gender', 1),
    _FieldMeta('Age', 1),
    _FieldMeta('Date of Birth', 1),
    _FieldMeta('Address', 1),
    _FieldMeta('Qualification', 1),
    _FieldMeta('Experience (years)', 1),
    _FieldMeta('Registration Number', 1),
    _FieldMeta('Registration Council', 1),
    _FieldMeta('Consultation Fee', 1),
    _FieldMeta('About', 3),
  ];

  const _ProfileFormSkeleton();

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: _fields.map((field) {
        return Padding(
          padding: const EdgeInsets.only(bottom: 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SkeletonContainer(
                width: 100,
                height: 12,
                borderRadius: BorderRadius.circular(4),
              ),
              const SizedBox(height: 6),
              SkeletonContainer(
                width: double.infinity,
                height: field.lines == 1 ? 48 : 48.0 * field.lines,
                borderRadius: BorderRadius.circular(10),
              ),
            ],
          ),
        );
      }).toList(),
    );
  }
}

class _FieldMeta {
  final String label;
  final int lines;
  const _FieldMeta(this.label, this.lines);
}
