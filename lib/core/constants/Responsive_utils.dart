import 'package:flutter/material.dart';

class ResponsiveUtils {
  ResponsiveUtils._();

  static const double tabletMinWidth = 600;
  static const double desktopMinWidth = 1000;

  static Size size(BuildContext context) => MediaQuery.sizeOf(context);

  static double width(BuildContext context) => size(context).width;
  static double height(BuildContext context) => size(context).height;

  static bool isMobile(BuildContext context) => width(context) < tabletMinWidth;

  static bool isTablet(BuildContext context) =>
      width(context) >= tabletMinWidth && width(context) < desktopMinWidth;

  static bool isDesktop(BuildContext context) =>
      width(context) >= desktopMinWidth;

  static bool isPortrait(BuildContext context) =>
      MediaQuery.orientationOf(context) == Orientation.portrait;

  static bool isLandscape(BuildContext context) =>
      MediaQuery.orientationOf(context) == Orientation.landscape;

  static double wp(BuildContext context, double percent) =>
      width(context) * (percent / 100);

  static double hp(BuildContext context, double percent) =>
      height(context) * (percent / 100);

  static double sp(
    BuildContext context,
    double size, {
    double min = 10,
    double max = 26,
  }) {
    double scaleFactor = isDesktop(context)
        ? 1.2
        : isTablet(context)
            ? 1.1
            : 1.0;

    return (size * scaleFactor).clamp(min, max);
  }

  static double appBarHeight(BuildContext context) {
    if (isDesktop(context)) return 72;
    if (isTablet(context)) return 64;
    return kToolbarHeight;
  }

  static double iconSize(
    BuildContext context, {
    double mobile = 24,
    double tablet = 28,
    double desktop = 32,
  }) {
    if (isDesktop(context)) return desktop;
    if (isTablet(context)) return tablet;
    return mobile;
  }

  static double radius(
    BuildContext context, {
    double mobile = 10,
    double tablet = 14,
    double desktop = 18,
  }) {
    if (isDesktop(context)) return desktop;
    if (isTablet(context)) return tablet;
    return mobile;
  }

  static EdgeInsets all(BuildContext context, double percent) =>
      EdgeInsets.all(wp(context, percent));

  static EdgeInsets symmetric(
    BuildContext context, {
    double h = 0,
    double v = 0,
  }) =>
      EdgeInsets.symmetric(
        horizontal: wp(context, h),
        vertical: hp(context, v),
      );

  static EdgeInsets only(
    BuildContext context, {
    double left = 0,
    double top = 0,
    double right = 0,
    double bottom = 0,
  }) =>
      EdgeInsets.only(
        left: wp(context, left),
        right: wp(context, right),
        top: hp(context, top),
        bottom: hp(context, bottom),
      );

  static int gridCount(BuildContext context) {
    if (isDesktop(context)) return 4;
    if (isTablet(context)) return 3;
    return 2;
  }
}
