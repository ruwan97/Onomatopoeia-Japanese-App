import 'package:flutter/material.dart';
import 'package:onomatopoeia_app/presentation/pages/quiz_page.dart';
import 'package:onomatopoeia_app/core/themes/app_text_styles.dart';
import 'package:onomatopoeia_app/core/themes/app_colors.dart';
import 'package:onomatopoeia_app/presentation/widgets/common/app_bar_custom.dart';
import 'package:onomatopoeia_app/presentation/animations/fade_animation.dart';
import 'package:onomatopoeia_app/core/utils/helpers/category_helper.dart';
import 'package:onomatopoeia_app/l10n/app_localizations.dart';

class QuizMenuPage extends StatelessWidget {
  const QuizMenuPage({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    
    return Scaffold(
      backgroundColor: Colors.transparent, 
      appBar: AppBarCustom(
        title: l10n.challengeCenter,
        showBackButton: false,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            FadeAnimation(
              delay: 100,
              child: Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: isDark ? const Color(0xFF1E1E1E) : Colors.white.withValues(alpha: 0.95),
                  borderRadius: BorderRadius.circular(32),
                  border: Border.all(color: AppColors.doraemonBlue.withValues(alpha: 0.1)),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.doraemonBlue.withValues(alpha: isDark ? 0.2 : 0.05),
                      blurRadius: 20,
                      offset: const Offset(0, 10),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            l10n.readyToTest,
                            style: TextStyle(
                              fontWeight: FontWeight.w900,
                              color: isDark ? Colors.white : AppColors.textDark,
                              fontSize: 24,
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Image.asset('assets/images/doraemon/doraemon.png', width: 50),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Text(
                      l10n.chooseMode,
                      style: TextStyle(
                        color: isDark ? Colors.white70 : AppColors.textMedium,
                        fontWeight: FontWeight.bold,
                        fontSize: 14,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 32),
            
            _buildModeCard(
              context,
              title: l10n.quickBlitz,
              subtitle: l10n.quickBlitzSubtitle,
              icon: Icons.bolt_rounded,
              colors: [AppColors.warning, const Color(0xFFFFD180)],
              delay: 200,
              onTap: () => Navigator.push(context, MaterialPageRoute(builder: (context) => const QuizPage())),
            ),
            
            _buildModeCard(
              context,
              title: l10n.categoryMaster,
              subtitle: l10n.categoryMasterSubtitle,
              icon: Icons.category_rounded,
              colors: [AppColors.doraemonBlue, AppColors.doraemonLightBlue],
              delay: 300,
              onTap: () => _showCategoryDialog(context),
            ),
            
            _buildModeCard(
              context,
              title: l10n.levelUp,
              subtitle: l10n.levelUpSubtitle,
              icon: Icons.trending_up_rounded,
              colors: [AppColors.success, const Color(0xFFA5D6A7)],
              delay: 400,
              onTap: () => _showDifficultyDialog(context),
            ),
            
            _buildModeCard(
              context,
              title: l10n.mixedChaos,
              subtitle: l10n.mixedChaosSubtitle,
              icon: Icons.shuffle_rounded,
              colors: [const Color(0xFF9C27B0), AppColors.candyPink],
              delay: 500,
              onTap: () => Navigator.push(context, MaterialPageRoute(builder: (context) => const QuizPage())),
            ),
            
            const SizedBox(height: 120), 
          ],
        ),
      ),
    );
  }

  Widget _buildModeCard(
    BuildContext context, {
    required String title,
    required String subtitle,
    required IconData icon,
    required List<Color> colors,
    required int delay,
    required VoidCallback onTap,
  }) {
    return FadeAnimation(
      delay: delay,
      child: Container(
        margin: const EdgeInsets.only(bottom: 24),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(35),
          boxShadow: [
            BoxShadow(
              color: colors[0].withValues(alpha: 0.25),
              blurRadius: 15,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(35),
            child: Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: colors,
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(35),
                border: Border.all(color: Colors.white.withValues(alpha: 0.3), width: 3),
              ),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.25),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(icon, color: Colors.white, size: 32),
                  ),
                  const SizedBox(width: 20),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          title,
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w900,
                            fontSize: 22,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          subtitle,
                          style: TextStyle(
                            color: Colors.white.withValues(alpha: 0.9),
                            fontSize: 13,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const Icon(Icons.arrow_forward_ios_rounded, color: Colors.white, size: 20),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  void _showCategoryDialog(BuildContext context) {
    final categories = ['Animal', 'Nature', 'Human', 'Emotions', 'Object', 'Food', 'Vehicle', 'Music', 'Technology', 'Sports', 'Work', 'Magic'];
    final l10n = AppLocalizations.of(context)!;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: isDark ? const Color(0xFF1E1E1E) : Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(35)),
        title: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(l10n.selectTopic, style: TextStyle(fontWeight: FontWeight.w900, color: isDark ? Colors.white : AppColors.textDark)),
            IconButton(
              icon: const Icon(Icons.close_rounded),
              onPressed: () => Navigator.pop(context),
              padding: EdgeInsets.zero,
              constraints: const BoxConstraints(),
            ),
          ],
        ),
        content: SizedBox(
          width: double.maxFinite,
          child: ListView.separated(
            shrinkWrap: true,
            itemCount: categories.length,
            separatorBuilder: (c, i) => Divider(height: 1, color: Colors.grey.withValues(alpha: 0.2)),
            itemBuilder: (context, index) {
              final cat = categories[index];
              return ListTile(
                leading: const Icon(Icons.stars_rounded, color: AppColors.doraemonBlue),
                title: Text(
                  CategoryHelper.getLocalizedCategoryName(cat, l10n), 
                  style: TextStyle(fontWeight: FontWeight.bold, color: isDark ? Colors.white : AppColors.textDark)
                ),
                onTap: () {
                  Navigator.pop(context);
                  Navigator.push(context, MaterialPageRoute(builder: (context) => QuizPage(category: cat)));
                },
              );
            },
          ),
        ),
      ),
    );
  }

  void _showDifficultyDialog(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final levels = [
      {'val': 1, 'name': l10n.beginner, 'color': AppColors.success},
      {'val': 2, 'name': l10n.elementary, 'color': Colors.lightGreen},
      {'val': 3, 'name': l10n.intermediate, 'color': AppColors.warning},
      {'val': 4, 'name': l10n.advanced, 'color': Colors.orange},
      {'val': 5, 'name': l10n.expert, 'color': AppColors.error},
    ];

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: isDark ? const Color(0xFF1E1E1E) : Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(35)),
        title: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(l10n.challengeLevel, style: TextStyle(fontWeight: FontWeight.w900, color: isDark ? Colors.white : AppColors.textDark)),
            IconButton(
              icon: const Icon(Icons.close_rounded),
              onPressed: () => Navigator.pop(context),
              padding: EdgeInsets.zero,
              constraints: const BoxConstraints(),
            ),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: levels.map((lvl) => ListTile(
            leading: Icon(Icons.emoji_events_rounded, color: lvl['color'] as Color),
            title: Text(lvl['name'] as String, style: TextStyle(fontWeight: FontWeight.bold, color: isDark ? Colors.white : AppColors.textDark)),
            trailing: Text('${l10n.level} ${lvl['val']}', style: TextStyle(color: isDark ? Colors.white70 : AppColors.textMedium, fontWeight: FontWeight.w900)),
            onTap: () {
              Navigator.pop(context);
              Navigator.push(context, MaterialPageRoute(builder: (context) => QuizPage(difficulty: lvl['val'] as int)));
            },
          )).toList(),
        ),
      ),
    );
  }
}
