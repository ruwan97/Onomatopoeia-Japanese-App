import 'package:flutter/material.dart';
import 'package:onomatopoeia_app/core/themes/app_colors.dart';
import 'package:onomatopoeia_app/data/models/onomatopoeia_model.dart';
import 'package:onomatopoeia_app/core/utils/helpers/category_helper.dart';
import 'package:onomatopoeia_app/l10n/app_localizations.dart';

class FeaturedCard extends StatelessWidget {
  final Onomatopoeia onomatopoeia;
  final VoidCallback? onTap;
  final VoidCallback? onFavoriteTap;
  final bool showCategory;

  const FeaturedCard({
    super.key,
    required this.onomatopoeia,
    this.onTap,
    this.onFavoriteTap,
    this.showCategory = true,
  });

  @override
  Widget build(BuildContext context) {
    final color = CategoryHelper.getCategoryColor(onomatopoeia.category);
    final l10n = AppLocalizations.of(context)!;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 4),
        decoration: BoxDecoration(
          color: isDark ? const Color(0xFF1E1E1E) : Colors.white,
          borderRadius: BorderRadius.circular(35),
          border: Border.all(color: color.withValues(alpha: 0.3), width: 4),
          boxShadow: [
            BoxShadow(
              color: color.withValues(alpha: 0.15),
              blurRadius: 15,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: Stack(
          children: [
            Positioned(
              right: -10, bottom: -10,
              child: Opacity(
                opacity: 0.12,
                child: Image.asset('assets/images/doraemon/doraemon.png', width: 120),
              ),
            ),
            
            Padding(
              padding: const EdgeInsets.all(20), // Reduced from 24
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (showCategory)
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                      decoration: BoxDecoration(
                        color: color.withValues(alpha: 0.15),
                        borderRadius: BorderRadius.circular(15),
                      ),
                      child: Text(
                        CategoryHelper.getLocalizedCategoryName(onomatopoeia.category, l10n),
                        style: TextStyle(color: color, fontWeight: FontWeight.bold, fontSize: 11),
                      ),
                    ),
                  const Spacer(),
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      onomatopoeia.japanese,
                      style: TextStyle(
                        fontSize: 28, // Reduced from 32
                        fontWeight: FontWeight.bold,
                        color: isDark ? Colors.white : AppColors.textDark,
                      ),
                    ),
                  ),
                  Text(
                    onomatopoeia.romaji,
                    style: TextStyle(
                      fontSize: 14, // Reduced from 16
                      fontStyle: FontStyle.italic,
                      color: color,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: AppColors.bgSoftBlue,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(
                      onomatopoeia.meaning,
                      style: const TextStyle(fontWeight: FontWeight.w600, color: AppColors.textDark, fontSize: 13),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
            ),

            Positioned(
              top: 15, right: 15,
              child: GestureDetector(
                onTap: onFavoriteTap,
                child: Container(
                  padding: const EdgeInsets.all(6),
                  decoration: const BoxDecoration(
                    color: Colors.white, 
                    shape: BoxShape.circle, 
                    boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 5)],
                  ),
                  child: Icon(
                    onomatopoeia.isFavorite ? Icons.favorite_rounded : Icons.favorite_border_rounded,
                    color: onomatopoeia.isFavorite ? AppColors.doraemonRed : Colors.grey.shade300,
                    size: 20,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
