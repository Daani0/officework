import 'package:flutter/material.dart';

class FreePlanCard extends StatelessWidget {
  final VoidCallback? onUpgrade;

  const FreePlanCard({
    super.key,
    this.onUpgrade,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 10),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: const Color(0xFFE8F7F4),
          borderRadius: BorderRadius.circular(16),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            const SizedBox(
              width: 10,
            ),
            // ===== LEFT CONTENT =====
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text(
                    'Free Plan',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF199A8E),
                    ),
                  ),
                  const SizedBox(height: 6),
                  const Text(
                    'upgrade for premium feature',
                    style: TextStyle(
                      fontSize: 13,
                      color: Color.fromARGB(221, 104, 102, 102),
                    ),
                  ),
                  const SizedBox(height: 12),
                  SizedBox(
                    height: 36,
                    child: ElevatedButton(
                      onPressed: () {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text(
                              '🚀 Premium feature coming soon!',
                              style: TextStyle(color: Colors.white),
                            ),
                            backgroundColor:
                                Color(0xff199A8E), // ✅ your theme color
                            duration: Duration(seconds: 2),
                            behavior: SnackBarBehavior.floating,
                          ),
                        );
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xff199A8E),
                        disabledBackgroundColor: const Color(0xFF18D4C2),
                      ),
                      child: const Text(
                        'Buy Premium',
                        style: TextStyle(color: Colors.white),
                      ),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(width: 10),

            // ===== RIGHT IMAGE (FIXED & SAFE) =====
            SizedBox(
              height: 110,
              width: 120,
              child: Image.asset(
                'assets/images/common/placeholders/freeplan_doctor.png',
                fit: BoxFit.contain,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
