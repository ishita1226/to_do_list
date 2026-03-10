import 'package:flutter/material.dart';

class Responsive {
  static bool isMobile(BuildContext context) =>
      MediaQuery.of(context).size.width < 600;

  static bool isTablet(BuildContext context) =>
      MediaQuery.of(context).size.width >= 600 &&
      MediaQuery.of(context).size.width < 1200;

  static bool isDesktop(BuildContext context) =>
      MediaQuery.of(context).size.width >= 1200;

  static double screenWidth(BuildContext context) =>
      MediaQuery.of(context).size.width;

  static double screenHeight(BuildContext context) =>
      MediaQuery.of(context).size.height;

  static EdgeInsets pagePadding(BuildContext context) {
    if (isDesktop(context)) {
      return const EdgeInsets.symmetric(horizontal: 120, vertical: 24);
    } else if (isTablet(context)) {
      return const EdgeInsets.symmetric(horizontal: 48, vertical: 20);
    }
    return const EdgeInsets.symmetric(horizontal: 20, vertical: 16);
  }

  static double cardWidth(BuildContext context) {
    if (isDesktop(context)) return screenWidth(context) * 0.5;
    if (isTablet(context)) return screenWidth(context) * 0.7;
    return screenWidth(context);
  }

  static double authFormWidth(BuildContext context) {
    if (isDesktop(context)) return 480;
    if (isTablet(context)) return 440;
    return screenWidth(context);
  }

  static double fontSize(BuildContext context, double mobile,
      {double? tablet, double? desktop}) {
    if (isDesktop(context)) return desktop ?? mobile + 4;
    if (isTablet(context)) return tablet ?? mobile + 2;
    return mobile;
  }
}
