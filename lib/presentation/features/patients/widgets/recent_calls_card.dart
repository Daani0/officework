import 'package:flutter/material.dart';
import '../../../../core/theme/app_theme.dart';

class RecentCallsCard extends StatelessWidget {
  final List<Map<String, dynamic>> recentCalls;
  final String patientName;
  final VoidCallback onViewAll;

  const RecentCallsCard({
    super.key,
    required this.recentCalls,
    required this.patientName,
    required this.onViewAll,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 2,
      color: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ===== Header =====
            Row(
              children: [
                Expanded(
                  child: Text(
                    'Recent Calls',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.heading2.copyWith(
                      fontSize: 18,
                      color: AppColors.textDark,
                    ),
                  ),
                ),
                if (recentCalls.length > 2)
                  TextButton(
                    onPressed: onViewAll,
                    style: TextButton.styleFrom(
                      padding: EdgeInsets.zero,
                      minimumSize: const Size(40, 30),
                    ),
                    child: Text(
                      'View All',
                      style: AppTextStyles.linkText.copyWith(fontSize: 14),
                    ),
                  ),
              ],
            ),

            Text(
              patientName,
              style: AppTextStyles.bodySmall.copyWith(
                color: AppColors.textLight,
              ),
            ),

            const SizedBox(height: 16),

            // ===== Empty State =====
            if (recentCalls.isEmpty)
              Center(
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 24),
                  child: Column(
                    children: [
                      Icon(
                        Icons.phone_disabled,
                        size: 44,
                        color: AppColors.textHint,
                      ),
                      const SizedBox(height: 10),
                      Text(
                        'No recent calls found',
                        style: AppTextStyles.bodyMedium.copyWith(
                          color: AppColors.textLight,
                        ),
                      ),
                    ],
                  ),
                ),
              )
            else
              Column(
                children: recentCalls
                    .take(2)
                    .map((call) => _buildCallItem(call))
                    .toList(),
              ),

            const SizedBox(height: 8),

            // ===== Footer =====
            if (recentCalls.isNotEmpty)
              Text(
                'Latest call: ${recentCalls.first['date']}',
                style: AppTextStyles.bodySmall.copyWith(
                  color: AppColors.textHint,
                  fontStyle: FontStyle.italic,
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildCallItem(Map<String, dynamic> call) {
    final isCompleted = call['status'] == 'Completed';

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.greenbg.withOpacity(0.06),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ===== Icon =====
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: AppColors.greenbg.withOpacity(0.15),
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Icon(
              Icons.phone,
              size: 20,
              color: AppColors.loginGreen,
            ),
          ),

          const SizedBox(width: 12),

          // ===== Content =====
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        call['date'],
                        style: AppTextStyles.bodyMedium.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: isCompleted
                            ? Colors.green.withOpacity(0.12)
                            : Colors.orange.withOpacity(0.12),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        call['status'],
                        style: AppTextStyles.bodySmall.copyWith(
                          color: isCompleted ? Colors.green : Colors.orange,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  '${call['type']} • ${call['duration']}',
                  style: AppTextStyles.bodySmall.copyWith(
                    color: AppColors.textLight,
                  ),
                ),
                if (call['notes'] != null && call['notes'].isNotEmpty) ...[
                  const SizedBox(height: 6),
                  Text(
                    'Notes: ${call['notes']}',
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.bodySmall.copyWith(
                      color: AppColors.textHint,
                      fontStyle: FontStyle.italic,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
