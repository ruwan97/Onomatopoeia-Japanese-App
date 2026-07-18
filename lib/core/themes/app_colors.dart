import 'package:flutter/material.dart';

class AppColors {
  // --- Doraemon Signature Colors ---
  static const Color doraemonBlue = Color(0xFF2196F3);
  static const Color doraemonLightBlue = Color(0xFF81D4FA);
  static const Color doraemonDarkBlue = Color(0xFF0D47A1);
  static const Color doraemonRed = Color(0xFFF44336);
  static const Color doraemonYellow = Color(0xFFFFEB3B);
  
  // --- Candy Pastel Palette ---
  static const Color candyPink = Color(0xFFFFB7CE);
  static const Color candyLavender = Color(0xFFE1BEE7);
  static const Color candyPeach = Color(0xFFFFE0B2);
  static const Color candyMint = Color(0xFFB9F6CA);
  static const Color candyLemon = Color(0xFFFFF9C4);
  static const Color candySky = Color(0xFFE1F5FE);

  // --- Standard Text Colors ---
  static const Color textDark = Color(0xFF2C3E50);
  static const Color textMedium = Color(0xFF7F8C8D);
  static const Color textBlack = Color(0xFF000000);

  // --- Theme Backgrounds ---
  static const Color bgSoftBlue = Color(0xFFF5F9FF);
  static const Color bgCloudWhite = Color(0xFFFFFFFF);

  // --- Semantic Colors ---
  static const Color success = Color(0xFF4CAF50);
  static const Color warning = Color(0xFFFF9800);
  static const Color error = Color(0xFFF44336);
  static const Color info = Color(0xFF2196F3);

  // --- Gradients ---
  static const LinearGradient primaryGradient = LinearGradient(
    colors: [doraemonLightBlue, doraemonBlue],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient skyGradient = primaryGradient;

  // --- Category Colors (Deepened for contrast but kept cute) ---
  static const Color animalColor = Color(0xFFE67E22);
  static const Color natureColor = Color(0xFF27AE60);
  static const Color weatherColor = Color(0xFF2980B9);
  static const Color humanColor = Color(0xFF8E44AD);
  static const Color emotionColor = Color(0xFFE91E63);
  static const Color objectColor = Color(0xFF16A085);
  static const Color foodColor = Color(0xFFF39C12);
  static const Color vehicleColor = Color(0xFF7F8C8D);
  static const Color musicColor = Color(0xFF3F51B5);
  static const Color technologyColor = Color(0xFF00BCD4);
  static const Color sportsColor = Color(0xFF8BC34A);
  static const Color workColor = Color(0xFF795548);
  static const Color magicColor = Color(0xFFFFC107);

  static Color withValues({required Color color, required double alpha}) {
    return color.withValues(alpha: alpha);
  }

  static Color withOpacity(Color color, double opacity) {
    return color.withValues(alpha: opacity);
  }
  
  static const Color primary = doraemonBlue;
  static const Color primaryDark = doraemonDarkBlue;
  static const Color primaryLight = doraemonLightBlue;
  static const Color secondary = candyPink;
  static const Color cutePink = candyPink; 
}
