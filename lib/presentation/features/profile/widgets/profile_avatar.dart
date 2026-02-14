import 'package:flutter/material.dart';
import '../../../../core/constants/Responsive_utils.dart';
import '../../../../core/theme/app_theme.dart';
import '../models/user_profile_model.dart';
import '../provider/profile_notifier.dart';

class ProfileAvatarHeader extends StatelessWidget {
  final UserProfileModel user;
  final bool showEmail;
  final double? avatarScale;

  const ProfileAvatarHeader({
    super.key,
    required this.user,
    this.showEmail = false,
    this.avatarScale,
  });

  @override
  Widget build(BuildContext context) {
    final avatarSize = avatarScale ?? ResponsiveUtils.wp(context, 28);

    final doctorUser = user.user;

    final imageProvider = ProfilePictureHelper.getImageProvider(
      doctorUser?.profilePictureBase64,
    );

    final fullName =
        "${doctorUser?.firstName ?? ''} ${doctorUser?.lastName ?? ''}".trim();

    return Column(
      children: [
        Container(
          width: avatarSize,
          height: avatarSize,
          decoration: const BoxDecoration(
            shape: BoxShape.circle,
            gradient: LinearGradient(
              colors: [AppColors.greenbg, AppColors.loginGreen],
            ),
          ),
          child: Center(
            child: CircleAvatar(
              radius: avatarSize / 2.2,
              backgroundColor: Colors.white,
              backgroundImage: imageProvider,
              child: imageProvider == null
                  ? Text(
                      ProfilePictureHelper.getInitials(fullName),
                      style: TextStyle(
                        fontSize: avatarSize / 3,
                        fontWeight: FontWeight.bold,
                        color: AppColors.loginGreen,
                      ),
                    )
                  : null,
            ),
          ),
        ),
        SizedBox(height: ResponsiveUtils.hp(context, 1.5)),
        Text(
          fullName,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: AppTextStyles.heading1
              .copyWith(fontSize: ResponsiveUtils.sp(context, 20, max: 26)),
        ),
        if (showEmail) ...[
          SizedBox(height: ResponsiveUtils.hp(context, 0.5)),
          Text(
            doctorUser?.email ?? "",
            style:
                AppTextStyles.bodyMedium.copyWith(color: AppColors.textLight),
          ),
        ],
      ],
    );
  }
}
