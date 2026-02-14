// lib/presentation/features/patient_details/widgets/contact_info_card.dart

import 'package:doctor_app/core/constants/Responsive_utils.dart';
import 'package:flutter/material.dart';
import '../../../../core/theme/app_theme.dart';
import '../../patients/models/patient_model.dart';

class ContactInfoCard extends StatelessWidget {
  final UsersModel user;

  const ContactInfoCard({
    Key? key,
    required this.user,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    if (user.email == null && user.mobile == null) {
      return const SizedBox.shrink();
    }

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
            Text(
              'Contact Information',
              style: AppTextStyles.heading2.copyWith(
                fontSize: ResponsiveUtils.sp(context, 18, min: 16, max: 20),
                color: AppColors.textDark,
              ),
            ),
            SizedBox(height: ResponsiveUtils.hp(context, 1.5)),
            if (user.email != null)
              _ContactRow(
                icon: Icons.email_outlined,
                text: user.email!,
              ),
            if (user.email != null && user.mobile != null)
              SizedBox(height: ResponsiveUtils.hp(context, 1.5)),
            if (user.mobile != null)
              _ContactRow(
                icon: Icons.phone_outlined,
                text: user.mobile!,
              ),
          ],
        ),
      ),
    );
  }
}

class _ContactRow extends StatelessWidget {
  final IconData icon;
  final String text;

  const _ContactRow({
    required this.icon,
    required this.text,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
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
            icon,
            size: ResponsiveUtils.iconSize(context,
                mobile: 20, tablet: 22, desktop: 24),
            color: AppColors.loginGreen,
          ),
        ),
        SizedBox(width: ResponsiveUtils.wp(context, 3)),
        Expanded(
          child: Text(
            text,
            style: AppTextStyles.bodyMedium.copyWith(
              fontSize: ResponsiveUtils.sp(context, 14, min: 13, max: 16),
              color: AppColors.textDark,
            ),
          ),
        ),
      ],
    );
  }
}
// lib/presentation/features/patient_details/widgets/clinic_info_card.dart

//import 'package:flutter/material.dart';
//import '../../../../core/theme/app_theme.dart';
//import '../../../../core/utils/responsive_utils.dart';
//import '../../patients/models/patient_model.dart';

class ClinicInfoCard extends StatelessWidget {
  final ClinicModel clinic;

  const ClinicInfoCard({
    Key? key,
    required this.clinic,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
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
            Text(
              'Clinic Information',
              style: AppTextStyles.heading2.copyWith(
                fontSize: ResponsiveUtils.sp(context, 18, min: 16, max: 20),
                color: AppColors.textDark,
              ),
            ),
            SizedBox(height: ResponsiveUtils.hp(context, 1.5)),
            if (clinic.clinicName != null)
              _ClinicInfoRow(
                icon: Icons.local_hospital_outlined,
                text: clinic.clinicName!,
              ),
            if (clinic.clinicName != null &&
                (clinic.city != null || clinic.state != null))
              SizedBox(height: ResponsiveUtils.hp(context, 1.5)),
            if (clinic.city != null || clinic.state != null)
              _ClinicInfoRow(
                icon: Icons.location_on_outlined,
                text:
                    '${clinic.city ?? ''}${clinic.city != null && clinic.state != null ? ', ' : ''}${clinic.state ?? ''}',
              ),
            if (clinic.phone != null) ...[
              SizedBox(height: ResponsiveUtils.hp(context, 1.5)),
              _ClinicInfoRow(
                icon: Icons.phone_outlined,
                text: clinic.phone!,
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _ClinicInfoRow extends StatelessWidget {
  final IconData icon;
  final String text;

  const _ClinicInfoRow({
    required this.icon,
    required this.text,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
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
            icon,
            size: ResponsiveUtils.iconSize(context,
                mobile: 20, tablet: 22, desktop: 24),
            color: AppColors.loginGreen,
          ),
        ),
        SizedBox(width: ResponsiveUtils.wp(context, 3)),
        Expanded(
          child: Text(
            text,
            style: AppTextStyles.bodyMedium.copyWith(
              fontSize: ResponsiveUtils.sp(context, 14, min: 13, max: 16),
              color: AppColors.textDark,
            ),
          ),
        ),
      ],
    );
  }
}
// lib/presentation/features/patient_details/widgets/profile_info_card.dart

//import 'package:flutter/material.dart';
//import '../../../../core/theme/app_theme.dart';
//import '../../../../core/utils/responsive_utils.dart';
//import '../../patients/models/patient_model.dart';

class ProfileInfoCard extends StatelessWidget {
  final HealthCareProfessionalProfileModel profile;

  const ProfileInfoCard({
    Key? key,
    required this.profile,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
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
            Text(
              'Professional Details',
              style: AppTextStyles.heading2.copyWith(
                fontSize: ResponsiveUtils.sp(context, 18, min: 16, max: 20),
                color: AppColors.textDark,
              ),
            ),
            SizedBox(height: ResponsiveUtils.hp(context, 1.5)),
            if (profile.qualification != null)
              _InfoRow(label: 'Qualification', value: profile.qualification!),
            if (profile.experienceYears != null) ...[
              SizedBox(height: ResponsiveUtils.hp(context, 1)),
              _InfoRow(
                  label: 'Experience',
                  value: '${profile.experienceYears} years'),
            ],
            if (profile.consultationFee != null) ...[
              SizedBox(height: ResponsiveUtils.hp(context, 1)),
              _InfoRow(
                label: 'Consultation Fee',
                value: '₹${profile.consultationFee?.toStringAsFixed(0)}',
              ),
            ],
            if (profile.rating != null) ...[
              SizedBox(height: ResponsiveUtils.hp(context, 1)),
              _RatingRow(
                rating: profile.rating!,
                reviews: profile.totalReviews ?? 0,
              ),
            ],
            SizedBox(height: ResponsiveUtils.hp(context, 1)),
            _InfoRow(
              label: 'Profile Status',
              value: profile.isActive ? 'Active' : 'Inactive',
              valueColor: profile.isActive ? Colors.green : Colors.orange,
            ),
          ],
        ),
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  final String label;
  final String value;
  final Color? valueColor;

  const _InfoRow({
    required this.label,
    required this.value,
    this.valueColor,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: AppTextStyles.bodyMedium.copyWith(
            fontSize: ResponsiveUtils.sp(context, 14, min: 13, max: 16),
            color: AppColors.textLight,
          ),
        ),
        Flexible(
          child: Text(
            value,
            style: AppTextStyles.bodyMedium.copyWith(
              fontSize: ResponsiveUtils.sp(context, 14, min: 13, max: 16),
              fontWeight: FontWeight.w600,
              color: valueColor ?? AppColors.textDark,
            ),
            textAlign: TextAlign.end,
          ),
        ),
      ],
    );
  }
}

class _RatingRow extends StatelessWidget {
  final double rating;
  final int reviews;

  const _RatingRow({
    required this.rating,
    required this.reviews,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          'Rating',
          style: AppTextStyles.bodyMedium.copyWith(
            fontSize: ResponsiveUtils.sp(context, 14, min: 13, max: 16),
            color: AppColors.textLight,
          ),
        ),
        Row(
          children: [
            Icon(
              Icons.star,
              color: Colors.amber,
              size: ResponsiveUtils.iconSize(context,
                  mobile: 18, tablet: 20, desktop: 22),
            ),
            SizedBox(width: ResponsiveUtils.wp(context, 1)),
            Text(
              '$rating',
              style: AppTextStyles.bodyMedium.copyWith(
                fontSize: ResponsiveUtils.sp(context, 14, min: 13, max: 16),
                fontWeight: FontWeight.w600,
                color: AppColors.textDark,
              ),
            ),
            Text(
              ' ($reviews reviews)',
              style: AppTextStyles.bodySmall.copyWith(
                fontSize: ResponsiveUtils.sp(context, 12, min: 11, max: 14),
                color: AppColors.textLight,
              ),
            ),
          ],
        ),
      ],
    );
  }
}
// lib/presentation/features/patient_details/widgets/status_info_card.dart

//import 'package:flutter/material.dart';
//import '../../../../core/theme/app_theme.dart';
//import '../../../../core/utils/responsive_utils.dart';
//import '../../patients/models/patient_model.dart';

class StatusInfoCard extends StatelessWidget {
  final UserHealthcareMappingModel mapping;

  const StatusInfoCard({
    Key? key,
    required this.mapping,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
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
            Text(
              'Status Information',
              style: AppTextStyles.heading2.copyWith(
                fontSize: ResponsiveUtils.sp(context, 18, min: 16, max: 20),
                color: AppColors.textDark,
              ),
            ),
            SizedBox(height: ResponsiveUtils.hp(context, 1.5)),
            _InfoRow(
              label: 'Status',
              value: mapping.isActive ? 'Active' : 'Inactive',
              valueColor: mapping.isActive ? Colors.green : Colors.orange,
            ),
            SizedBox(height: ResponsiveUtils.hp(context, 1)),
            _InfoRow(
              label: 'Patient Since',
              value: _formatDate(DateTime.tryParse(mapping.createdOn)),
            ),
            SizedBox(height: ResponsiveUtils.hp(context, 1)),
            _InfoRow(label: 'Healthcare ID', value: '${mapping.healthcareId}'),
            if (mapping.clinicId != null) ...[
              SizedBox(height: ResponsiveUtils.hp(context, 1)),
              _InfoRow(label: 'Clinic ID', value: '${mapping.clinicId}'),
            ],
          ],
        ),
      ),
    );
  }

  String _formatDate(DateTime? date) {
    if (date == null) return 'Unknown';
    return '${date.day}/${date.month}/${date.year}';
  }
}

class ActionButtons extends StatelessWidget {
  final UsersModel user;

  const ActionButtons({
    Key? key,
    required this.user,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final isTabletOrDesktop =
        ResponsiveUtils.isTablet(context) || ResponsiveUtils.isDesktop(context);

    if (isTabletOrDesktop) {
      return Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          SizedBox(
            width: ResponsiveUtils.wp(context, 30),
            child: _ScheduleButton(),
          ),
          SizedBox(width: ResponsiveUtils.wp(context, 3)),
          SizedBox(
            width: ResponsiveUtils.wp(context, 30),
            child: _CallButton(mobile: user.mobile),
          ),
        ],
      );
    }

    return Row(
      children: [
        Expanded(child: _ScheduleButton()),
        SizedBox(width: ResponsiveUtils.wp(context, 3)),
        Expanded(child: _CallButton(mobile: user.mobile)),
      ],
    );
  }
}

class _ScheduleButton extends StatelessWidget {
  const _ScheduleButton();

  @override
  Widget build(BuildContext context) {
    return ElevatedButton.icon(
      onPressed: () {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Schedule appointment - Coming soon')),
        );
      },
      icon: Icon(
        Icons.calendar_today,
        size: ResponsiveUtils.iconSize(context,
            mobile: 18, tablet: 20, desktop: 22),
      ),
      label: Text(
        'Schedule',
        style: TextStyle(
          fontSize: ResponsiveUtils.sp(context, 14, min: 13, max: 16),
        ),
      ),
      style: ElevatedButton.styleFrom(
        backgroundColor: AppColors.loginGreen,
        foregroundColor: Colors.white,
        padding: EdgeInsets.symmetric(
          vertical: ResponsiveUtils.hp(context, 1.8),
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(
            ResponsiveUtils.radius(context,
                mobile: 12, tablet: 14, desktop: 16),
          ),
        ),
        elevation: 2,
      ),
    );
  }
}

class _CallButton extends StatelessWidget {
  final String? mobile;

  const _CallButton({required this.mobile});

  @override
  Widget build(BuildContext context) {
    return OutlinedButton.icon(
      onPressed: mobile != null
          ? () {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('Calling $mobile')),
              );
            }
          : null,
      icon: Icon(
        Icons.phone,
        size: ResponsiveUtils.iconSize(context,
            mobile: 18, tablet: 20, desktop: 22),
      ),
      label: Text(
        'Call',
        style: TextStyle(
          fontSize: ResponsiveUtils.sp(context, 14, min: 13, max: 16),
        ),
      ),
      style: OutlinedButton.styleFrom(
        foregroundColor: AppColors.loginGreen,
        side: const BorderSide(color: AppColors.loginGreen, width: 2),
        padding: EdgeInsets.symmetric(
          vertical: ResponsiveUtils.hp(context, 1.8),
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(
            ResponsiveUtils.radius(context,
                mobile: 12, tablet: 14, desktop: 16),
          ),
        ),
      ),
    );
  }
} // lib/presentation/features/patient_details/widgets/error_state.dart

class ErrorState extends StatelessWidget {
  final String? error;
  final VoidCallback onRetry;
  final VoidCallback onGoBack;

  const ErrorState({
    Key? key,
    this.error,
    required this.onRetry,
    required this.onGoBack,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: ResponsiveUtils.all(context, 4),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.error_outline,
              size: ResponsiveUtils.iconSize(context,
                  mobile: 64, tablet: 72, desktop: 80),
              color: Colors.grey,
            ),
            SizedBox(height: ResponsiveUtils.hp(context, 2)),
            Text(
              'Patient not found',
              style: TextStyle(
                fontSize: ResponsiveUtils.sp(context, 18, min: 16, max: 20),
                fontWeight: FontWeight.w600,
              ),
            ),
            SizedBox(height: ResponsiveUtils.hp(context, 1)),
            Padding(
              padding: ResponsiveUtils.symmetric(context, h: 8),
              child: Text(
                error ?? 'Unable to load patient details',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: ResponsiveUtils.sp(context, 14, min: 13, max: 16),
                  color: Colors.grey[600],
                ),
              ),
            ),
            SizedBox(height: ResponsiveUtils.hp(context, 3)),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                ElevatedButton(
                  onPressed: onGoBack,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.grey,
                    foregroundColor: Colors.white,
                    padding: EdgeInsets.symmetric(
                      horizontal: ResponsiveUtils.wp(context, 6),
                      vertical: ResponsiveUtils.hp(context, 1.5),
                    ),
                  ),
                  child: Text(
                    'Go Back',
                    style: TextStyle(
                      fontSize:
                          ResponsiveUtils.sp(context, 14, min: 13, max: 16),
                    ),
                  ),
                ),
                SizedBox(width: ResponsiveUtils.wp(context, 3)),
                ElevatedButton(
                  onPressed: onRetry,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.loginGreen,
                    foregroundColor: Colors.white,
                    padding: EdgeInsets.symmetric(
                      horizontal: ResponsiveUtils.wp(context, 6),
                      vertical: ResponsiveUtils.hp(context, 1.5),
                    ),
                  ),
                  child: Text(
                    'Retry',
                    style: TextStyle(
                      fontSize:
                          ResponsiveUtils.sp(context, 14, min: 13, max: 16),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
