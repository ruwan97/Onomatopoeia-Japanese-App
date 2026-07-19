import 'package:flutter/material.dart';
import 'package:onomatopoeia_app/core/themes/app_colors.dart';

class CuteWallpaperWrapper extends StatelessWidget {
  final Widget child;
  const CuteWallpaperWrapper({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    
    return Container(
      color: isDark ? const Color(0xFF121212) : AppColors.bgSoftBlue,
      child: Stack(
        children: [
          // --- Irregular Floating Doraemon Wallpaper (Better distribution) ---
          
          // Top
          Positioned(top: 60, left: -20, child: _buildDoraemon(120, -0.3, isDark ? 0.05 : 0.09)),
          Positioned(top: 150, right: 10, child: _buildDoraemon(80, 0.4, isDark ? 0.04 : 0.07)),
          
          // Middle (Requested to see doraemon in middle)
          Positioned(top: 380, left: 120, child: _buildDoraemon(70, 0.8, isDark ? 0.05 : 0.1)),
          Positioned(top: 450, left: -30, child: _buildDoraemon(100, -0.5, isDark ? 0.04 : 0.08)),
          Positioned(top: 550, right: 30, child: _buildDoraemon(90, 0.2, isDark ? 0.06 : 0.09)),
          
          // Bottom
          Positioned(bottom: 180, left: 40, child: _buildDoraemon(110, 0.5, isDark ? 0.07 : 0.12)),
          Positioned(bottom: 80, right: -40, child: _buildDoraemon(180, -0.1, isDark ? 0.08 : 0.15)),
          Positioned(bottom: 300, right: 100, child: _buildDoraemon(60, 1.2, isDark ? 0.04 : 0.07)),
          Positioned(top: 250, left: 20, child: _buildDoraemon(50, -0.8, isDark ? 0.03 : 0.06)),

          // Main Content
          child,
        ],
      ),
    );
  }

  Widget _buildDoraemon(double size, double angle, double opacity) {
    return Opacity(
      opacity: opacity,
      child: Transform.rotate(
        angle: angle,
        child: Image.asset(
          'assets/images/doraemon/doraemon.png',
          width: size,
          fit: BoxFit.contain,
        ),
      ),
    );
  }
}
