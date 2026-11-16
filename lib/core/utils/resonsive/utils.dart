
import 'package:flutter/material.dart';

class Responsive {
  static double width(BuildContext context) =>
      MediaQuery.sizeOf(context).width;

  static double height(BuildContext context) =>
      MediaQuery.sizeOf(context).height;

  static bool isTablet(BuildContext context) =>
      width(context) >= 600;

  static bool isSmallMobile(BuildContext context) =>
      width(context) < 360;

  static double horizontalPadding(BuildContext context) =>
      isSmallMobile(context) ? 16 : 20;

  static double contentMaxWidth(BuildContext context) =>
      isTablet(context) ? 500 : double.infinity;

  static double fontSize(BuildContext context, double size) {
    final screenWidth = width(context);
    return ((screenWidth / 375 * size) * 0.92)
        .clamp(size * 0.8, size * 1.25)
        .toDouble();
  }

  static double buttonHeight(BuildContext context) =>
      isSmallMobile(context) ? 48 : 52;

  static double inputHeight(BuildContext context) =>
      isSmallMobile(context) ? 46 : 50;

  static double wp(BuildContext context, double percent) =>
      width(context) * percent / 100;

  static double hp(BuildContext context, double percent) =>
      height(context) * percent / 100;
}
 