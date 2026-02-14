import 'package:doctor_app/presentation/features/profile/screens/document_verification_screen.dart';
import 'package:doctor_app/presentation/features/profile/screens/edit_profile_screen.dart';
import 'package:flutter/material.dart';
import 'quick_stat_card.dart';

class QuickStatsSection extends StatelessWidget {
  final Map<String, int> stats;
  final bool isVerified;

  const QuickStatsSection({
    super.key,
    required this.stats,
    required this.isVerified,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Padding(
          padding: EdgeInsets.symmetric(horizontal: 16),
          child: Text(
            'Quick Stats',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        const SizedBox(height: 5),
        SizedBox(
          height: 210,
          child: ListView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            children: [
              // ID Verification Card
              QuickStatCard(
                icon: Icons.badge_outlined,
                title: 'ID Verification',
                subtitle: isVerified ? 'Verified' : 'Action Required',
                value: '',
                action: isVerified
                    ? Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 30,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFF10B981).withOpacity(0.1),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: const [
                            Icon(
                              Icons.check_circle,
                              color: Color(0xFF10B981),
                              size: 16,
                            ),
                            SizedBox(width: 4),
                            Text(
                              'Verified',
                              style: TextStyle(
                                fontSize: 12,
                                color: Color(0xFF10B981),
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      )
                    : ElevatedButton(
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) =>
                                  const DocumentVerificationScreen(),
                            ),
                          );
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF3B82F6),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 20,
                            vertical: 6,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(20),
                          ),
                          elevation: 0,
                        ),
                        child: const Text(
                          'Complete Now',
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const ProfileScreen(),
                    ),
                  );
                },
              ),
              const SizedBox(width: 12),

              // Patient Reached Card
              QuickStatCard(
                icon: Icons.person_outline,
                title: 'Patients Reached',
                subtitle: isVerified
                    ? 'Unique patients'
                    : 'Complete verification to unlock',
                value:
                    isVerified ? '${stats['patientsReached'] ?? 0}' : 'Locked',
                isLocked: !isVerified,
              ),
              const SizedBox(width: 12),
            ],
          ),
        ),
      ],
    );
  }
}
