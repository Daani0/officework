import 'package:flutter/material.dart';

import '../../../../core/theme/app_theme.dart';

class PatientAvatar extends StatelessWidget {
  final String name;
  final String imageUrl;
  final double size;
  final bool showActiveDot;
  final bool isActive;
  final Color primaryColor;

  const PatientAvatar({
    super.key,
    required this.name,
    required this.imageUrl,
    this.size = 50,
    this.showActiveDot = false,
    this.isActive = true,
    required this.primaryColor,
  });

  @override
  Widget build(BuildContext context) {
    final String initial = name.isNotEmpty ? name.trim()[0].toUpperCase() : '';

    return Stack(
      children: [
        Container(
          width: size,
          height: size,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(
              color: isActive
                  ? primaryColor.withOpacity(0.3)
                  : Colors.grey.withOpacity(0.3),
              width: 2,
            ),
          ),
          child: ClipOval(
            child: imageUrl.isNotEmpty
                ? Image.network(
                    imageUrl,
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) {
                      return _initialAvatar(initial);
                    },
                  )
                : _initialAvatar(initial),
          ),
        ),
        if (showActiveDot && isActive)
          Positioned(
            right: 0,
            bottom: 0,
            child: Container(
              width: size * 0.24,
              height: size * 0.24,
              decoration: BoxDecoration(
                color: Colors.green,
                shape: BoxShape.circle,
                border: Border.all(
                  color: Colors.white,
                  width: 2,
                ),
              ),
            ),
          ),
      ],
    );
  }

  Widget _initialAvatar(String initial) {
    return Container(
      alignment: Alignment.center,
      color: primaryColor.withOpacity(0.15),
      child: Text(
        initial,
        style: TextStyle(
          fontSize: size * 0.45,
          fontWeight: FontWeight.w700,
          color: primaryColor,
        ),
      ),
    );
  }
}

class UserAvatar extends StatelessWidget {
  final String userName;
  final String imageUrl;
  final double radius;

  const UserAvatar({
    super.key,
    required this.userName,
    required this.imageUrl,
    this.radius = 40,
  });

  @override
  Widget build(BuildContext context) {
    final String initial =
        userName.isNotEmpty ? userName.trim()[0].toUpperCase() : '';

    return CircleAvatar(
      radius: radius,
      backgroundColor: AppColors.greenbg.withOpacity(0.2),
      child: ClipOval(
        child: imageUrl.isNotEmpty
            ? Image.network(
                imageUrl,
                width: radius * 2,
                height: radius * 2,
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) {
                  return _initialAvatar(initial);
                },
              )
            : _initialAvatar(initial),
      ),
    );
  }

  Widget _initialAvatar(String initial) {
    return Center(
      child: Text(
        initial,
        style: AppTextStyles.heading2.copyWith(
          fontSize: radius * 0.7,
          fontWeight: FontWeight.bold,
          color: AppColors.loginGreen,
        ),
      ),
    );
  }
}
