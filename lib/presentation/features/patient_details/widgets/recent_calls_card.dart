import 'package:flutter/material.dart';
import '../../../../core/constants/Responsive_utils.dart';
import '../../../../core/theme/app_theme.dart';

class RecentCallsCard extends StatelessWidget {
  final List<Map<String, dynamic>> recentCalls;
  final String patientName;
  final VoidCallback onViewAll;

  const RecentCallsCard({
    Key? key,
    required this.recentCalls,
    required this.patientName,
    required this.onViewAll,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final isTabletOrDesktop =
        ResponsiveUtils.isTablet(context) || ResponsiveUtils.isDesktop(context);

    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(
          ResponsiveUtils.radius(context, mobile: 12, tablet: 14, desktop: 16),
        ),
      ),
      child: Padding(
        padding: ResponsiveUtils.all(context, 4),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildHeader(context),
            SizedBox(height: ResponsiveUtils.hp(context, 1.5)),
            if (recentCalls.isEmpty)
              _buildEmptyState(context)
            else
              Column(
                children: recentCalls.take(2).map((call) {
                  return _buildCallItem(context, call, isTabletOrDesktop);
                }).toList(),
              ),
            SizedBox(height: ResponsiveUtils.hp(context, 1)),
            Text(
              'Latest call: ${recentCalls.isNotEmpty ? recentCalls.first['date'] : 'N/A'}',
              style: AppTextStyles.bodySmall.copyWith(
                fontSize: ResponsiveUtils.sp(context, 12, min: 11, max: 13),
                color: AppColors.textHint,
                fontStyle: FontStyle.italic,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Expanded(
          child: Text(
            'Recent Calls with $patientName',
            style: AppTextStyles.heading2.copyWith(
              fontSize: ResponsiveUtils.sp(context, 18, min: 16, max: 20),
              color: AppColors.textDark,
            ),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
        ),
        if (recentCalls.length > 2)
          TextButton(
            onPressed: onViewAll,
            child: Text(
              'View All',
              style: AppTextStyles.linkText.copyWith(
                fontSize: ResponsiveUtils.sp(context, 14, min: 13, max: 15),
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildEmptyState(BuildContext context) {
    return Padding(
      padding: ResponsiveUtils.symmetric(context, v: 3),
      child: Column(
        children: [
          Icon(
            Icons.phone_disabled,
            size: ResponsiveUtils.iconSize(context,
                mobile: 48, tablet: 56, desktop: 64),
            color: AppColors.textHint,
          ),
          SizedBox(height: ResponsiveUtils.hp(context, 1.5)),
          Text(
            'No recent calls found',
            style: AppTextStyles.bodyMedium.copyWith(
              fontSize: ResponsiveUtils.sp(context, 14, min: 13, max: 16),
              color: AppColors.textLight,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCallItem(
      BuildContext context, Map<String, dynamic> call, bool isTabletOrDesktop) {
    return Container(
      margin: EdgeInsets.only(bottom: ResponsiveUtils.hp(context, 1.5)),
      padding: ResponsiveUtils.all(context, 3),
      decoration: BoxDecoration(
        color: AppColors.greenbg.withOpacity(0.05),
        borderRadius: BorderRadius.circular(
          ResponsiveUtils.radius(context, mobile: 8, tablet: 10, desktop: 12),
        ),
        border: Border.all(
          color: AppColors.borderColor,
          width: 1,
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: EdgeInsets.all(ResponsiveUtils.wp(context, 2)),
            decoration: BoxDecoration(
              color: AppColors.greenbg.withOpacity(0.1),
              borderRadius: BorderRadius.circular(
                ResponsiveUtils.radius(context,
                    mobile: 8, tablet: 10, desktop: 12),
              ),
            ),
            child: Icon(
              Icons.phone,
              color: AppColors.loginGreen,
              size: ResponsiveUtils.iconSize(context,
                  mobile: 20, tablet: 24, desktop: 28),
            ),
          ),
          SizedBox(width: ResponsiveUtils.wp(context, 3)),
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
                          fontSize:
                              ResponsiveUtils.sp(context, 14, min: 13, max: 16),
                          fontWeight: FontWeight.w600,
                          color: AppColors.textDark,
                        ),
                      ),
                    ),
                    Container(
                      padding: EdgeInsets.symmetric(
                        horizontal: ResponsiveUtils.wp(context, 2),
                        vertical: ResponsiveUtils.hp(context, 0.3),
                      ),
                      decoration: BoxDecoration(
                        color: call['status'] == 'Completed'
                            ? Colors.green.withOpacity(0.1)
                            : Colors.orange.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(
                          ResponsiveUtils.radius(context,
                              mobile: 4, tablet: 5, desktop: 6),
                        ),
                      ),
                      child: Text(
                        call['status'],
                        style: AppTextStyles.bodySmall.copyWith(
                          fontSize:
                              ResponsiveUtils.sp(context, 11, min: 10, max: 13),
                          color: call['status'] == 'Completed'
                              ? Colors.green
                              : Colors.orange,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ],
                ),
                SizedBox(height: ResponsiveUtils.hp(context, 0.5)),
                Text(
                  '${call['type']} • ${call['duration']}',
                  style: AppTextStyles.bodySmall.copyWith(
                    fontSize: ResponsiveUtils.sp(context, 12, min: 11, max: 14),
                    color: AppColors.textLight,
                  ),
                ),
                if (call['notes'] != null && call['notes'].isNotEmpty) ...[
                  SizedBox(height: ResponsiveUtils.hp(context, 0.5)),
                  Text(
                    'Notes: ${call['notes']}',
                    style: AppTextStyles.bodySmall.copyWith(
                      fontSize:
                          ResponsiveUtils.sp(context, 11, min: 10, max: 13),
                      color: AppColors.textHint,
                      fontStyle: FontStyle.italic,
                    ),
                    maxLines: isTabletOrDesktop ? 3 : 2,
                    overflow: TextOverflow.ellipsis,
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
