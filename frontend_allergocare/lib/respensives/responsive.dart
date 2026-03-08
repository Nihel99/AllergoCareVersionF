import 'package:flutter/material.dart';

class Responsive {
  static double width(BuildContext context) => MediaQuery.of(context).size.width;
  static double height(BuildContext context) => MediaQuery.of(context).size.height;

  static bool isMobile(BuildContext context) => width(context) < 600;
  static bool isTablet(BuildContext context) => width(context) >= 600 && width(context) < 1100;
  static bool isDesktop(BuildContext context) => width(context) >= 1100;

  static double maxWidth(BuildContext context) {
    if (isDesktop(context)) return 500.0;
    if (isTablet(context)) return 450.0;
    return width(context);
  }

  static EdgeInsets paddingH(BuildContext context) {
    return EdgeInsets.symmetric(horizontal: isMobile(context) ? 25 : 0);
  }

  // Méthode pour les tailles de police responsives
  static double fontSize({
    required BuildContext context,
    required double mobile,
    double? tablet,
    double? desktop,
  }) {
    if (isDesktop(context) && desktop != null) return desktop;
    if (isTablet(context) && tablet != null) return tablet;
    return mobile;
  }
}