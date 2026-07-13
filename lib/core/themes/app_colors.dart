import 'package:flutter/material.dart';

class AppColors {
  // Primary Colors with gradients
  static const Color primary = Color(0xFF6C63FF);
  static const Color primaryDark = Color(0xFF5248E5);
  static const Color primaryLight = Color(0xFF8A84FF);

  // Secondary Colors
  static const Color secondary = Color(0xFFFF6584);
  static const Color secondaryDark = Color(0xFFE64A6A);
  static const Color secondaryLight = Color(0xFFFF8AA4);

  // Semantic Colors
  static const Color success = Color(0xFF4CAF50);
  static const Color warning = Color(0xFFFF9800);
  static const Color error = Color(0xFFF44336);
  static const Color info = Color(0xFF2196F3);

  // Category Colors - Each highly unique and professional
  static const Color animalColor = Color(0xFFFF9100);     // Vibrant Orange
  static const Color natureColor = Color(0xFF2E7D32);     // Forest Green
  static const Color weatherColor = Color(0xFF00B0FF);    // Sky Blue
  static const Color humanColor = Color(0xFF1565C0);      // Royal Blue
  static const Color emotionColor = Color(0xFFD81B60);    // Crimson Pink
  static const Color objectColor = Color(0xFF009688);     // Teal
  static const Color foodColor = Color(0xFFE64A19);      // Deep Orange/Red
  static const Color vehicleColor = Color(0xFF455A64);    // Slate Blue Grey
  static const Color musicColor = Color(0xFF3949AB);      // Indigo
  static const Color technologyColor = Color(0xFF00ACC1); // Cyan
  static const Color sportsColor = Color(0xFF9E9D24);     // Olive/Lime Green
  static const Color workColor = Color(0xFF5D4037);       // Coffee Brown
  static const Color magicColor = Color(0xFF5E35B1);      // Deep Purple

  // Doraemon Theme Colors
  static const Color doraemonBlue = Color(0xFF2196F3);
  static const Color doraemonLightBlue = Color(0xFF4FC3F7);
  static const Color doraemonDarkBlue = Color(0xFF0D47A1);

  // Neutral Colors
  static const Color black = Color(0xFF1A1A1A);
  static const Color white = Color(0xFFFFFFFF);
  static const Color grey = Color(0xFF9E9E9E);
  
  // Gradients
  static const LinearGradient primaryGradient = LinearGradient(
    colors: [primary, primaryLight],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  // Helper method to create a color with opacity using modern API
  static Color withOpacity(Color color, double opacity) {
    return color.withValues(alpha: opacity);
  }
}
