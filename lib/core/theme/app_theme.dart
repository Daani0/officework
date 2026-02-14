import 'package:flutter/material.dart';

class AppColors {
  // Primary Colors
  static const Color primaryBlue = Color(0xFF2D89EF); // Blue buttons
  static const Color loginGreen = Color(0xFF199A8E); // Login button color
  // Background Colors
  static const Color background = Color(0xFFFFFFFF); // White background

  // Text Colors
  static const Color textDark = Color(0xFF000000); // Black text
  static const Color textLight = Color(0xFF666666); // Light text
  static const Color textHint = Color(0xFF999999); // Hint text

  // Border & Divider Colors
  static const Color borderColor = Color(0xFFE0E0E0); // Input borders
  static const Color dividerColor = Color(0xFFF0F0F0); // Divider lines

  // Button Colors
  static const Color googleButton = Color(0xFF4285F4); // Google blue

  // State Colors
  static const Color error = Color(0xFFF44336); // Error red

  // Link Color
  static const Color linkBlue = Color(0xFF2196F3); // Link/CTA blue

  //profile screen color

  static const Color greenbg = Color(0xFF66DED4);
  static const Color uploadbuttoncolor = Color(0xFF4285F4);
  static const Color inputfieldbordercolor = Color(0xFF000000);
}

class AppTextStyles {
  static const TextStyle heading1 = TextStyle(
    fontSize: 24,
    fontWeight: FontWeight.w700,
    color: AppColors.textDark,
    height: 1.3,
  );

  static const TextStyle heading2 = TextStyle(
    fontSize: 20,
    fontWeight: FontWeight.w600,
    color: AppColors.textDark,
    height: 1.3,
  );

  static const TextStyle bodyLarge = TextStyle(
    fontSize: 16,
    fontWeight: FontWeight.w400,
    color: AppColors.textLight,
    height: 1.5,
  );

  static const TextStyle bodyMedium = TextStyle(
    fontSize: 14,
    fontWeight: FontWeight.w400,
    color: AppColors.textLight,
    height: 1.5,
  );

  static const TextStyle bodySmall = TextStyle(
    fontSize: 12,
    fontWeight: FontWeight.w400,
    color: AppColors.textHint,
    height: 1.5,
  );

  static const TextStyle buttonLarge = TextStyle(
    fontSize: 16,
    fontWeight: FontWeight.w600,
    color: Colors.white,
    height: 1.5,
  );

  static const TextStyle buttonMedium = TextStyle(
    fontSize: 14,
    fontWeight: FontWeight.w500,
    color: Colors.white,
    height: 1.5,
  );

  static const TextStyle linkText = TextStyle(
    fontSize: 14,
    fontWeight: FontWeight.w500,
    color: AppColors.linkBlue,
    height: 1.5,
  );

  static const TextStyle textFieldLabel = TextStyle(
    fontSize: 14,
    fontWeight: FontWeight.w500,
    color: AppColors.textDark,
    height: 1.5,
  );

  static const TextStyle textFieldHint = TextStyle(
    fontSize: 16,
    fontWeight: FontWeight.w400,
    color: AppColors.textHint,
    height: 1.5,
  );
}
