import 'package:flutter/material.dart';
import '../../../../../core/constants/Responsive_utils.dart';

class DocumentVerificationHeader extends StatelessWidget {
  final VoidCallback onBackPressed;

  const DocumentVerificationHeader({
    super.key,
    required this.onBackPressed,
  });

  @override
  Widget build(BuildContext context) {
    return Stack(
      clipBehavior: Clip.none,
      alignment: Alignment.center,
      children: [
        Container(
          height: ResponsiveUtils.height(context) * 0.25,
          width: double.infinity,
          color: const Color(0xFF40C4B8),
          child: SafeArea(
            child: Align(
              alignment: Alignment.topLeft,
              child: IconButton(
                icon: Icon(
                  Icons.arrow_back_ios,
                  color: Colors.black87,
                  size: ResponsiveUtils.iconSize(
                    context,
                    mobile: 20,
                    tablet: 22,
                    desktop: 24,
                  ),
                ),
                onPressed: onBackPressed,
              ),
            ),
          ),
        ),
        Positioned(
          bottom: ResponsiveUtils.isMobile(context) ? -50 : -60,
          child: Container(
            height: ResponsiveUtils.isDesktop(context)
                ? 160
                : ResponsiveUtils.isTablet(context)
                    ? 150
                    : 140,
            width: ResponsiveUtils.isDesktop(context)
                ? 160
                : ResponsiveUtils.isTablet(context)
                    ? 150
                    : 140,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(
                ResponsiveUtils.radius(
                  context,
                  mobile: 16,
                  tablet: 18,
                  desktop: 20,
                ),
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.12),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Padding(
              padding: EdgeInsets.all(
                ResponsiveUtils.isDesktop(context)
                    ? 20
                    : ResponsiveUtils.isTablet(context)
                        ? 18
                        : 16,
              ),
              child: Image.asset(
                'assets/images/common/logos/document_logo.jpg',
                fit: BoxFit.contain,
              ),
            ),
          ),
        ),
      ],
    );
  }
}
