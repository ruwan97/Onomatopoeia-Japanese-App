import 'package:flutter/material.dart';
import 'package:onomatopoeia_app/presentation/pages/quiz_page.dart';
import 'package:onomatopoeia_app/core/themes/app_text_styles.dart';
import 'package:onomatopoeia_app/core/themes/app_colors.dart';
import 'package:onomatopoeia_app/presentation/widgets/common/app_bar_custom.dart';
import 'package:onomatopoeia_app/presentation/animations/fade_animation.dart';

import 'package:onomatopoeia_app/l10n/app_localizations.dart';

class QuizMenuPage extends StatelessWidget {
  const QuizMenuPage({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      backgroundColor: Theme.of(context).colorScheme.surface,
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
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l10n.readyToTest,
                    style: AppTextStyles.headlineMedium.copyWith(
                      fontWeight: FontWeight.bold,
                      color: AppColors.doraemonDarkBlue,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    l10n.chooseMode,
                    style: AppTextStyles.bodyMedium.copyWith(
                      color: Colors.grey.shade600,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 32),
            
            _buildModeCard(
              context,
              title: l10n.quickBlitz,
              subtitle: l10n.quickBlitzSubtitle,
              icon: Icons.bolt_rounded,
              colors: [const Color(0xFFFF9800), const Color(0xFFFFC107)],
              delay: 200,
              onTap: () => Navigator.push(context, MaterialPageRoute(builder: (context) => const QuizPage())),
            ),
            
            _buildModeCard(
              context,
              title: l10n.categoryMaster,
              subtitle: l10n.categoryMasterSubtitle,
              icon: Icons.category_rounded,
              colors: [const Color(0xFF2196F3), const Color(0xFF00BCD4)],
              delay: 300,
              onTap: () => _showCategoryDialog(context),
            ),
            
            _buildModeCard(
              context,
              title: l10n.levelUp,
              subtitle: l10n.levelUpSubtitle,
              icon: Icons.trending_up_rounded,
              colors: [const Color(0xFF4CAF50), const Color(0xFF8BC34A)],
              delay: 400,
              onTap: () => _showDifficultyDialog(context),
            ),
            
            _buildModeCard(
              context,
              title: l10n.mixedChaos,
              subtitle: l10n.mixedChaosSubtitle,
              icon: Icons.shuffle_rounded,
              colors: [const Color(0xFF9C27B0), const Color(0xFFE91E63)],
              delay: 500,
              onTap: () => Navigator.push(context, MaterialPageRoute(builder: (context) => const QuizPage())),
            ),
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
        margin: const EdgeInsets.only(bottom: 20),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(24),
          boxShadow: [
            BoxShadow(
              color: colors[0].withValues(alpha: 0.3),
              blurRadius: 15,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(24),
            child: Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: colors,
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(24),
              ),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.2),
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
                          style: AppTextStyles.bodyLarge.copyWith(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                            fontSize: 20,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          subtitle,
                          style: AppTextStyles.bodySmall.copyWith(
                            color: Colors.white.withValues(alpha: 0.9),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const Icon(Icons.chevron_right_rounded, color: Colors.white, size: 30),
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
    
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
        title: Text(l10n.selectTopic, style: const TextStyle(fontWeight: FontWeight.bold)),
        content: SizedBox(
          width: double.maxFinite,
          child: ListView.separated(
            shrinkWrap: true,
            itemCount: categories.length,
            separatorBuilder: (c, i) => const Divider(height: 1),
            itemBuilder: (context, index) {
              final cat = categories[index];
              return ListTile(
                leading: const Icon(Icons.label_important_outline_rounded, color: AppColors.doraemonBlue),
                title: Text(cat, style: const TextStyle(fontWeight: FontWeight.w600)),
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
    final levels = [
      {'val': 1, 'name': l10n.beginner, 'color': Colors.green},
      {'val': 2, 'name': l10n.elementary, 'color': Colors.lightGreen},
      {'val': 3, 'name': l10n.intermediate, 'color': Colors.amber},
      {'val': 4, 'name': l10n.advanced, 'color': Colors.orange},
      {'val': 5, 'name': l10n.expert, 'color': Colors.red},
    ];

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
        title: Text(l10n.challengeLevel, style: const TextStyle(fontWeight: FontWeight.bold)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: levels.map((lvl) => ListTile(
            leading: Icon(Icons.stars_rounded, color: lvl['color'] as Color),
            title: Text(lvl['name'] as String, style: const TextStyle(fontWeight: FontWeight.w600)),
            trailing: Text('${l10n.level} ${lvl['val']}', style: TextStyle(color: Colors.grey.shade500)),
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
