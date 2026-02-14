import 'dart:convert';
import 'package:doctor_app/core/theme/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/constants/Responsive_utils.dart';
import '../../profile/provider/profile_notifier.dart';

class DashboardHeaderCard extends ConsumerWidget {
  final String userName;
  final int profileCompletion;
  final bool isVerified;

  const DashboardHeaderCard({
    super.key,
    required this.userName,
    required this.profileCompletion,
    required this.isVerified,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final radius = ResponsiveUtils.radius(context);
    final avatarRadius = ResponsiveUtils.wp(context, 7);

    final profileAsync = ref.watch(profileProvider);

    return profileAsync.when(
      data: (profile) {
        // Compute full name from nested user
        final fullName =
            '${profile.user?.firstName ?? ''} ${profile.user?.lastName ?? ''}'
                .trim();
        final displayName = fullName.isNotEmpty ? fullName : userName;

        // Compute specialization
        final specialization =
            (profile.experienceYears != null && profile.experienceYears! > 0)
                ? '${profile.experienceYears} Years Experience'
                : 'Healthcare Professional';

        final profilePhoto =
            profile.profilePhoto ?? profile.user?.profilePictureBase64;

        Widget profileImage;

        if (profilePhoto != null && profilePhoto.isNotEmpty) {
          try {
            profileImage = CircleAvatar(
              radius: avatarRadius,
              backgroundImage: MemoryImage(base64Decode(profilePhoto)),
              backgroundColor: Colors.grey.shade200,
            );
          } catch (_) {
            profileImage = _initialAvatar(displayName, avatarRadius);
          }
        } else {
          profileImage = _initialAvatar(displayName, avatarRadius);
        }
        return _buildCard(
            context, radius, displayName, specialization, profileImage);
      },
      loading: () {
        final placeholderImage = CircleAvatar(
          radius: avatarRadius,
          backgroundImage: const AssetImage(
            'assets/images/common/placeholders/browdoctor_profilepic.png',
          ),
        );
        return _buildCard(context, radius, 'Dr. $userName',
            'Healthcare Professional', placeholderImage);
      },
      error: (_, __) {
        final placeholderImage = CircleAvatar(
          radius: avatarRadius,
          backgroundImage: const AssetImage(
            'assets/images/common/placeholders/browdoctor_profilepic.png',
          ),
        );
        return _buildCard(context, radius, 'Dr. $userName',
            'Healthcare Professional', placeholderImage);
      },
    );
  }

  Widget _buildCard(BuildContext context, double radius, String displayName,
      String specialization, Widget profileImage) {
    return Container(
      padding: ResponsiveUtils.symmetric(context, h: 4, v: 1.8),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border(
          bottom: BorderSide(color: Colors.grey.withOpacity(0.2)),
        ),
      ),
      child: Row(
        children: [
          Column(
            children: [
              Stack(
                alignment: Alignment.bottomCenter,
                children: [
                  profileImage,
                  if (profileCompletion < 100)
                    Positioned(
                      bottom: 0,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 6,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.loginGreen,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Text(
                          '$profileCompletion%',
                          style: const TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w600,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
              SizedBox(height: ResponsiveUtils.hp(context, 0.6)),
              if (profileCompletion < 100)
                Text(
                  'Complete Profile',
                  style: TextStyle(
                    fontSize: ResponsiveUtils.sp(context, 10, min: 8, max: 14),
                    fontWeight: FontWeight.w500,
                    color: AppColors.loginGreen,
                  ),
                ),
            ],
          ),
          SizedBox(width: ResponsiveUtils.wp(context, 3)),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  displayName,
                  style: TextStyle(
                    fontSize: ResponsiveUtils.sp(context, 16, min: 14, max: 22),
                    fontWeight: FontWeight.w600,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                SizedBox(height: ResponsiveUtils.hp(context, 0.3)),
                Text(
                  specialization,
                  style: TextStyle(
                    fontSize: ResponsiveUtils.sp(context, 13, min: 11, max: 18),
                    color: Colors.grey,
                  ),
                ),
                SizedBox(height: ResponsiveUtils.hp(context, 1)),
                Container(
                  padding: ResponsiveUtils.symmetric(context, h: 2.5, v: 0.6),
                  decoration: BoxDecoration(
                    color: isVerified
                        ? AppColors.dividerColor
                        : Colors.orange.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(radius * 2),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        isVerified ? Icons.verified : Icons.pending,
                        size: ResponsiveUtils.iconSize(
                          context,
                          mobile: 14,
                          tablet: 16,
                          desktop: 18,
                        ),
                        color:
                            isVerified ? AppColors.loginGreen : Colors.orange,
                      ),
                      SizedBox(width: ResponsiveUtils.wp(context, 1)),
                      Text(
                        isVerified ? 'Verified' : 'Pending Approval',
                        style: TextStyle(
                          fontSize:
                              ResponsiveUtils.sp(context, 12, min: 10, max: 16),
                          color:
                              isVerified ? AppColors.loginGreen : Colors.orange,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          if (isVerified)
            Row(
              children: [
                Text(
                  'Online',
                  style: TextStyle(
                    fontSize: ResponsiveUtils.sp(context, 13, min: 11, max: 18),
                    color: const Color(0xFF199A8E),
                    fontWeight: FontWeight.w500,
                  ),
                ),
                SizedBox(width: ResponsiveUtils.wp(context, 1.5)),
                const Switch(
                  value: true,
                  activeThumbColor: Color(0xFF199A8E),
                  materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  onChanged: null,
                ),
              ],
            ),
        ],
      ),
    );
  }

  Widget _initialAvatar(String name, double radius) {
    return Container(
      width: radius * 2,
      height: radius * 2,
      decoration: const BoxDecoration(
        shape: BoxShape.circle,
        gradient: LinearGradient(
          colors: [AppColors.greenbg, AppColors.loginGreen],
        ),
      ),
      child: Center(
        child: CircleAvatar(
          radius: radius / 1.25,
          backgroundColor: Colors.white,
          child: Text(
            _getInitials(name),
            style: TextStyle(
              fontSize: radius * 0.6,
              fontWeight: FontWeight.bold,
              color: AppColors.loginGreen,
            ),
          ),
        ),
      ),
    );
  }

  String _getInitials(String name) {
    final parts = name.trim().split(RegExp(r'\s+'));
    if (parts.isEmpty) return '';

    if (parts.length == 1) {
      return parts.first[0].toUpperCase();
    }

    return (parts[0][0] + parts[1][0]).toUpperCase();
  }
}
