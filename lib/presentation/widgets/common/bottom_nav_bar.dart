import 'package:flutter/material.dart';
import 'package:onomatopoeia_app/core/themes/app_colors.dart';
import 'package:onomatopoeia_app/l10n/app_localizations.dart';

class BottomNavBar extends StatelessWidget {
  final int currentIndex;
  final ValueChanged<int> onTabSelected;

  const BottomNavBar({
    super.key,
    required this.currentIndex,
    required this.onTabSelected,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final bottomPadding = MediaQuery.of(context).padding.bottom;
    
    return Container(
      // --- Floating Pill Style (Tuned for 3-button & gesture nav) ---
      margin: EdgeInsets.fromLTRB(
        20, 0, 20, 
        bottomPadding > 0 ? bottomPadding + 10 : 25
      ),
      height: 70,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(35),
        boxShadow: [
          BoxShadow(
            color: AppColors.doraemonBlue.withValues(alpha: 0.15),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(35),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            _buildNavItem(0, Icons.home_rounded, l10n.home),
            _buildNavItem(1, Icons.category_rounded, l10n.categories),
            _buildNavItem(2, Icons.library_books_rounded, l10n.library),
            _buildNavItem(3, Icons.quiz_rounded, l10n.quiz),
            _buildNavItem(4, Icons.person_rounded, l10n.profile),
          ],
        ),
      ),
    );
  }

  Widget _buildNavItem(int index, IconData icon, String label) {
    final isSel = currentIndex == index;
    return Expanded(
      child: GestureDetector(
        onTap: () => onTabSelected(index),
        behavior: HitTestBehavior.opaque,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            AnimatedContainer(
              duration: const Duration(milliseconds: 300),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              decoration: BoxDecoration(
                color: isSel ? AppColors.doraemonBlue.withValues(alpha: 0.1) : Colors.transparent,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Icon(
                icon,
                color: isSel ? AppColors.doraemonBlue : Colors.grey.shade400,
                size: 24,
              ),
            ),
            if (isSel) ...[
              const SizedBox(height: 2),
              Text(
                label,
                style: const TextStyle(
                  color: AppColors.doraemonBlue,
                  fontWeight: FontWeight.bold,
                  fontSize: 10,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
