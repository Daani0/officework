import 'package:flutter/material.dart';
import '../../../../core/constants/Responsive_utils.dart';
import '../../../../core/theme/app_theme.dart';

class PatientdetailsBasicInfoCard extends StatelessWidget {
  final String patientName;
  final int patientAge;
  final String patientGender;
  final String patientCondition;
  final int totalVisits;
  final String lastVisit;
  final String photoUrl;

  const PatientdetailsBasicInfoCard({
    Key? key,
    required this.patientName,
    required this.patientAge,
    required this.patientGender,
    required this.patientCondition,
    required this.totalVisits,
    required this.lastVisit,
    required this.photoUrl,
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
          children: [
            _buildHeaderSection(context, isTabletOrDesktop),
            SizedBox(height: ResponsiveUtils.hp(context, 2)),
            Divider(
              color: AppColors.borderColor,
              height: 1,
            ),
            SizedBox(height: ResponsiveUtils.hp(context, 1.5)),
            _buildStatsSection(context, isTabletOrDesktop),
          ],
        ),
      ),
    );
  }

  Widget _buildHeaderSection(BuildContext context, bool isTabletOrDesktop) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Patient Photo
        Container(
          width: isTabletOrDesktop ? 100 : 80,
          height: isTabletOrDesktop ? 100 : 80,
          decoration: BoxDecoration(
            color: AppColors.greenbg.withOpacity(0.2),
            borderRadius: BorderRadius.circular(
              ResponsiveUtils.radius(context,
                  mobile: 40, tablet: 50, desktop: 50),
            ),
            image: photoUrl.isNotEmpty
                ? DecorationImage(
                    image: NetworkImage(photoUrl),
                    fit: BoxFit.cover,
                  )
                : null,
          ),
          child: photoUrl.isEmpty
              ? Icon(
                  Icons.person,
                  size: ResponsiveUtils.iconSize(context,
                      mobile: 40, tablet: 50, desktop: 50),
                  color: AppColors.loginGreen,
                )
              : null,
        ),
        SizedBox(width: ResponsiveUtils.wp(context, 4)),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                patientName,
                style: AppTextStyles.heading2.copyWith(
                  fontSize: ResponsiveUtils.sp(context, 20, min: 18, max: 24),
                  color: AppColors.textDark,
                ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              SizedBox(height: ResponsiveUtils.hp(context, 0.5)),
              Text(
                '$patientAge years • $patientGender',
                style: AppTextStyles.bodyMedium.copyWith(
                  fontSize: ResponsiveUtils.sp(context, 14, min: 13, max: 16),
                  color: AppColors.textLight,
                ),
              ),
              SizedBox(height: ResponsiveUtils.hp(context, 1)),
              Container(
                padding: EdgeInsets.symmetric(
                  horizontal: ResponsiveUtils.wp(context, 3),
                  vertical: ResponsiveUtils.hp(context, 0.5),
                ),
                decoration: BoxDecoration(
                  color: AppColors.greenbg.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(
                    ResponsiveUtils.radius(context,
                        mobile: 20, tablet: 22, desktop: 24),
                  ),
                  border: Border.all(
                    color: AppColors.loginGreen,
                    width: 1,
                  ),
                ),
                child: Text(
                  patientCondition,
                  style: AppTextStyles.bodySmall.copyWith(
                    fontSize: ResponsiveUtils.sp(context, 12, min: 11, max: 14),
                    color: AppColors.loginGreen,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildStatsSection(BuildContext context, bool isTabletOrDesktop) {
    if (isTabletOrDesktop) {
      return Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          Expanded(
              child: _buildInfoItem(context, Icons.medical_services,
                  'Total Visits', '$totalVisits')),
          Container(width: 1, height: 50, color: AppColors.borderColor),
          Expanded(
              child: _buildInfoItem(
                  context, Icons.calendar_today, 'Last Visit', lastVisit)),
        ],
      );
    }

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceAround,
      children: [
        _buildInfoItem(
            context, Icons.medical_services, 'Total Visits', '$totalVisits'),
        Container(width: 1, height: 40, color: AppColors.borderColor),
        _buildInfoItem(context, Icons.calendar_today, 'Last Visit', lastVisit),
      ],
    );
  }

  Widget _buildInfoItem(
    BuildContext context,
    IconData icon,
    String label,
    String value,
  ) {
    return Column(
      children: [
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              size: ResponsiveUtils.iconSize(context,
                  mobile: 16, tablet: 18, desktop: 20),
              color: AppColors.loginGreen,
            ),
            SizedBox(width: ResponsiveUtils.wp(context, 1)),
            Flexible(
              child: Text(
                label,
                style: AppTextStyles.bodySmall.copyWith(
                  fontSize: ResponsiveUtils.sp(context, 12, min: 11, max: 14),
                  color: AppColors.textLight,
                ),
                textAlign: TextAlign.center,
              ),
            ),
          ],
        ),
        SizedBox(height: ResponsiveUtils.hp(context, 0.5)),
        Text(
          value,
          style: AppTextStyles.bodyMedium.copyWith(
            fontSize: ResponsiveUtils.sp(context, 14, min: 13, max: 16),
            fontWeight: FontWeight.w600,
            color: AppColors.textDark,
          ),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }
}
