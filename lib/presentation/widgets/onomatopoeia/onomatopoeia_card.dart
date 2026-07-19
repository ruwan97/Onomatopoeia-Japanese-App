import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:like_button/like_button.dart';
import 'package:onomatopoeia_app/core/themes/app_colors.dart';
import 'package:onomatopoeia_app/data/models/onomatopoeia_model.dart';
import 'package:onomatopoeia_app/data/providers/onomatopoeia_provider.dart';
import 'package:onomatopoeia_app/presentation/pages/onomatopoeia_details_page.dart';
import 'package:onomatopoeia_app/presentation/widgets/onomatopoeia/audio_player_widget.dart';
import 'package:onomatopoeia_app/core/utils/helpers/category_helper.dart';

class OnomatopoeiaCard extends StatelessWidget {
  final Onomatopoeia onomatopoeia;

  const OnomatopoeiaCard({
    super.key,
    required this.onomatopoeia,
  });

  @override
  Widget build(BuildContext context) {
    final color = CategoryHelper.getCategoryColor(onomatopoeia.category);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1E1E1E) : Colors.white,
        borderRadius: BorderRadius.circular(40),
        border: Border.all(color: color.withValues(alpha: 0.3), width: 3),
        boxShadow: [
          BoxShadow(
            color: color.withValues(alpha: isDark ? 0.2 : 0.08),
            blurRadius: 15,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: InkWell(
        onTap: () => Navigator.push(
          context, 
          MaterialPageRoute(builder: (context) => OnomatopoeiaDetailsPage(onomatopoeia: onomatopoeia))
        ),
        borderRadius: BorderRadius.circular(40),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Row(
            children: [
              // Audio Button
              Container(
                width: 50, height: 50,
                decoration: BoxDecoration(color: color.withValues(alpha: 0.15), shape: BoxShape.circle),
                child: AudioPlayerWidget(
                  soundPath: onomatopoeia.soundPath, 
                  color: color,
                ),
              ),
              const SizedBox(width: 20),

              // Main Info
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      onomatopoeia.japanese,
                      style: TextStyle(
                        fontSize: 24, 
                        fontWeight: FontWeight.w900, 
                        color: isDark ? Colors.white : AppColors.textBlack
                      ),
                    ),
                    Text(
                      onomatopoeia.meaning,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 14, 
                        color: isDark ? Colors.white70 : AppColors.textMedium,
                        fontWeight: FontWeight.w700
                      ),
                    ),
                  ],
                ),
              ),

              // Favorite Button
              LikeButton(
                size: 32,
                isLiked: onomatopoeia.isFavorite,
                likeBuilder: (isLiked) => Icon(
                  isLiked ? Icons.favorite_rounded : Icons.favorite_border_rounded,
                  color: isLiked ? AppColors.doraemonRed : (isDark ? Colors.white24 : Colors.grey.shade300),
                  size: 32,
                ),
                onTap: (isLiked) async {
                  Provider.of<OnomatopoeiaProvider>(context, listen: false).toggleFavorite(onomatopoeia.id);
                  return !isLiked;
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
