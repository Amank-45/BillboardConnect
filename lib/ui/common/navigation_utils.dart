import 'package:flutter/material.dart';

class NavigationUtils {
  // Simple navigate to any screen
  static void navigateToScreen(BuildContext context, Widget screen) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => screen),
    );
  }

  // Navigate and remove previous screen
  static void navigateAndReplace(BuildContext context, Widget screen) {
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (context) => screen),
    );
  }

  // Pop current screen and navigate back
  static void navigateBack(BuildContext context) {
    Navigator.pop(context);
  }
}
