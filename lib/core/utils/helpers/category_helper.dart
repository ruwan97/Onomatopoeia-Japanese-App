import 'package:flutter/material.dart';
import 'package:onomatopoeia_app/core/themes/app_colors.dart';

class CategoryHelper {
  static Color getCategoryColor(String category) {
    switch (category) {
      case 'All': return AppColors.doraemonBlue;
      case 'Animal': return AppColors.animalColor;
      case 'Nature': return AppColors.natureColor;
      case 'Weather': return AppColors.weatherColor;
      case 'Human': return AppColors.humanColor;
      case 'Emotions': return AppColors.emotionColor;
      case 'Object': return AppColors.objectColor;
      case 'Food': return AppColors.foodColor;
      case 'Vehicle': return AppColors.vehicleColor;
      case 'Music': return AppColors.musicColor;
      case 'Technology': return AppColors.technologyColor;
      case 'Sports': return AppColors.sportsColor;
      case 'Work': return AppColors.workColor;
      case 'Magic': return AppColors.magicColor;
      default: return AppColors.doraemonBlue;
    }
  }

  static IconData getCategoryIcon(String category) {
    switch (category) {
      case 'All': return Icons.category;
      case 'Animal': return Icons.pets;
      case 'Nature': return Icons.park;
      case 'Weather': return Icons.wb_sunny;
      case 'Human': return Icons.person;
      case 'Emotions': return Icons.sentiment_satisfied;
      case 'Object': return Icons.category_outlined;
      case 'Food': return Icons.restaurant;
      case 'Vehicle': return Icons.directions_car;
      case 'Music': return Icons.music_note;
      case 'Technology': return Icons.computer;
      case 'Sports': return Icons.sports_soccer;
      case 'Work': return Icons.work;
      case 'Magic': return Icons.auto_awesome;
      default: return Icons.category;
    }
  }
}
