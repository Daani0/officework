import 'package:flutter/material.dart';
import '../../../../core/constants/Responsive_utils.dart';

class CompleteProfileCard extends StatelessWidget {
  final int progress; // 0–100
  final VoidCallback onPressed;
  final double height;

  const CompleteProfileCard({
    super.key,
    required this.progress,
    required this.onPressed,
    required this.height,
  });

  @override
  Widget build(BuildContext context) {
    final double progressValue = progress / 100;
    final radius = ResponsiveUtils.radius(context);

    return SizedBox(
      height: height,
      child: Container(
        margin: EdgeInsets.zero, // 👈 FIX: remove extra side margin
        padding: ResponsiveUtils.all(context, 3.5),
        decoration: BoxDecoration(
          color: const Color(0xFFEFF9F7),
          borderRadius: BorderRadius.circular(radius),
          border: Border.all(
            color: const Color(0xFF199A8E),
            width: 1,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ===== TITLE =====
            Row(
              children: [
                Icon(
                  Icons.info_outline,
                  color: const Color(0xFF199A8E),
                  size: ResponsiveUtils.iconSize(context,
                      mobile: 18, tablet: 20, desktop: 22),
                ),
                SizedBox(width: ResponsiveUtils.wp(context, 2)),
                Text(
                  'Complete Your Profile',
                  style: TextStyle(
                    fontSize: ResponsiveUtils.sp(context, 16, min: 14, max: 22),
                    fontWeight: FontWeight.w600,
                    color: const Color(0xFF199A8E),
                  ),
                ),
              ],
            ),

            SizedBox(height: ResponsiveUtils.hp(context, 1)),

            // ===== DESCRIPTION =====
            Text(
              'Finish setting up your profile to appear in patient searches '
              'and start receiving appointment requests.',
              style: TextStyle(
                fontSize: ResponsiveUtils.sp(context, 13, min: 11, max: 18),
                color: Colors.black87,
                height: 1.4,
              ),
              maxLines: ResponsiveUtils.isMobile(context) ? 3 : 4,
              overflow: TextOverflow.ellipsis,
            ),

            const Spacer(),

            // ===== PROGRESS BAR =====
            Row(
              children: [
                Expanded(
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(radius),
                    child: LinearProgressIndicator(
                      value: progressValue,
                      minHeight: ResponsiveUtils.hp(context, 1),
                      backgroundColor: Colors.white,
                      valueColor: const AlwaysStoppedAnimation<Color>(
                        Color(0xFF199A8E),
                      ),
                    ),
                  ),
                ),
                SizedBox(width: ResponsiveUtils.wp(context, 2)),
                Text(
                  '$progress%',
                  style: TextStyle(
                    fontSize: ResponsiveUtils.sp(context, 12, min: 10, max: 16),
                    fontWeight: FontWeight.w600,
                    color: const Color(0xFF199A8E),
                  ),
                ),
              ],
            ),

            SizedBox(height: ResponsiveUtils.hp(context, 1.5)),

            // ===== BUTTON =====
            SizedBox(
              width: double.infinity,
              height: ResponsiveUtils.hp(context, 6),
              child: ElevatedButton(
                onPressed: onPressed,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF199A8E),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(radius),
                  ),
                  elevation: 0,
                ),
                child: Text(
                  'Complete Profile Now',
                  style: TextStyle(
                    fontSize: ResponsiveUtils.sp(context, 14, min: 12, max: 18),
                    fontWeight: FontWeight.w600,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
