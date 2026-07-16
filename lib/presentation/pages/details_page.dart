import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:onomatopoeia_app/core/themes/app_text_styles.dart';
import 'package:onomatopoeia_app/core/themes/app_colors.dart';
import 'package:onomatopoeia_app/core/utils/extensions/context_extensions.dart';
import 'package:onomatopoeia_app/data/models/onomatopoeia_model.dart';
import 'package:onomatopoeia_app/data/providers/onomatopoeia_provider.dart';
import 'package:onomatopoeia_app/presentation/widgets/common/app_bar_custom.dart';
import 'package:onomatopoeia_app/presentation/widgets/common/loading_indicator.dart';
import 'package:onomatopoeia_app/presentation/widgets/onomatopoeia/audio_player_widget.dart';
import 'package:onomatopoeia_app/presentation/widgets/onomatopoeia/flip_card_widget.dart';
import 'package:onomatopoeia_app/presentation/widgets/onomatopoeia/difficulty_badge.dart';
import 'package:onomatopoeia_app/presentation/animations/fade_animation.dart';
import 'package:onomatopoeia_app/presentation/animations/scale_animation.dart';

import 'package:onomatopoeia_app/core/utils/helpers/category_helper.dart';
import 'package:onomatopoeia_app/l10n/app_localizations.dart';

class DetailsPage extends StatefulWidget {
  final String onomatopoeiaId;

  const DetailsPage({
    super.key,
    required this.onomatopoeiaId,
  });

  @override
  State<DetailsPage> createState() => _DetailsPageState();
}

class _DetailsPageState extends State<DetailsPage> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  bool _isFavorite = false;
  bool _isLoading = true;
  Onomatopoeia? _onomatopoeia;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _loadOnomatopoeia();
  }

  Future<void> _loadOnomatopoeia() async {
    final provider = Provider.of<OnomatopoeiaProvider>(context, listen: false);
    final found = provider.onomatopoeiaList.firstWhere(
          (item) => item.id == widget.onomatopoeiaId,
      orElse: () => provider.onomatopoeiaList.first,
    );

    setState(() {
      _onomatopoeia = found;
      _isFavorite = found.isFavorite;
      _isLoading = false;
    });

    // Increment view count
    provider.incrementViewCount(widget.onomatopoeiaId);
  }

  void _toggleFavorite(AppLocalizations l10n) {
    if (_onomatopoeia != null) {
      final provider = Provider.of<OnomatopoeiaProvider>(context, listen: false);
      provider.toggleFavorite(_onomatopoeia!.id);
      setState(() {
        _isFavorite = !_isFavorite;
      });

      if (mounted) {
        context.showSuccessSnackbar(
          _isFavorite ? l10n.addedToFavorites : l10n.removedFromFavorites,
        );
      }
    }
  }

  void _shareOnomatopoeia() {
    if (_onomatopoeia != null) {
      Share.share(
        'Learn Japanese Onomatopoeia!\n\n'
            '${_onomatopoeia!.japanese} (${_onomatopoeia!.romaji})\n'
            'Meaning: ${_onomatopoeia!.meaning}\n\n'
            'Example: ${_onomatopoeia!.exampleSentence}\n'
            'Translation: ${_onomatopoeia!.exampleTranslation}\n\n'
            'Download Onomatopoeia app to learn more!',
      );
    }
  }

  Future<void> _searchOnWeb() async {
    if (_onomatopoeia != null) {
      final query = Uri.encodeComponent('${_onomatopoeia!.japanese} onomatopoeia');
      final url = 'https://www.google.com/search?q=$query';

      try {
        if (await canLaunchUrl(Uri.parse(url))) {
          await launchUrl(Uri.parse(url));
        } else {
          if (mounted) {
            context.showErrorSnackbar('Could not launch browser');
          }
        }
      } catch (e) {
        if (mounted) {
          context.showErrorSnackbar('Error: ${e.toString()}');
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    if (_isLoading) {
      return Scaffold(
        appBar: AppBarCustom(
          title: l10n.loading,
          showBackButton: true,
        ),
        body: const LoadingIndicator(),
      );
    }

    if (_onomatopoeia == null) {
      return Scaffold(
        appBar: AppBarCustom(
          title: l10n.notFound,
          showBackButton: true,
        ),
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.error_outline,
                size: 80,
                color: Theme.of(context).colorScheme.error,
              ),
              const SizedBox(height: 16),
              Text(
                l10n.noResults, // OR "Onomatopoeia not found"
                style: AppTextStyles.headlineSmall,
              ),
            ],
          ),
        ),
      );
    }

    final onomatopoeia = _onomatopoeia!;

    return Scaffold(
      appBar: AppBarCustom(
        title: l10n.details,
        showBackButton: true,
        actions: [
          IconButton(
            icon: Icon(_isFavorite ? Icons.favorite : Icons.favorite_border),
            onPressed: () => _toggleFavorite(l10n),
          ),
          IconButton(
            icon: const Icon(Icons.share),
            onPressed: _shareOnomatopoeia,
          ),
        ],
      ),
      body: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(
            child: Column(
              children: [
                // Header Section
                _buildHeaderSection(onomatopoeia),

                // Stats Section
                _buildStatsSection(onomatopoeia, l10n),

                // Tabs
                Container(
                  decoration: BoxDecoration(
                    color: Theme.of(context).colorScheme.surface,
                    border: Border(
                      bottom: BorderSide(
                        color: Theme.of(context).dividerColor,
                        width: 1,
                      ),
                    ),
                  ),
                  child: TabBar(
                    controller: _tabController,
                    tabs: [
                      Tab(text: l10n.details),
                      Tab(text: l10n.usage),
                      Tab(text: l10n.related),
                    ],
                    labelColor: Theme.of(context).colorScheme.primary,
                    unselectedLabelColor: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.6),
                    indicatorColor: Theme.of(context).colorScheme.primary,
                    indicatorSize: TabBarIndicatorSize.label,
                  ),
                ),
              ],
            ),
          ),

          // Tab Content
          SliverFillRemaining(
            child: TabBarView(
              controller: _tabController,
              children: [
                _buildDetailsTab(onomatopoeia, l10n),
                _buildUsageTab(onomatopoeia, l10n),
                _buildRelatedTab(onomatopoeia, l10n),
              ],
            ),
          ),
        ],
      ),
      bottomNavigationBar: _buildBottomBar(onomatopoeia, l10n),
    );
  }

  Widget _buildHeaderSection(Onomatopoeia onomatopoeia) {
    final categoryColor = _getCategoryColor(onomatopoeia.category);

    return ScaleAnimation(
      child: Container(
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              categoryColor.withValues(alpha: 0.2),
              categoryColor.withValues(alpha: 0.4),
            ],
          ),
        ),
        child: Column(
          children: [
            // Japanese Text
            FadeAnimation(
              delay: 100,
              child: Text(
                onomatopoeia.japanese,
                style: AppTextStyles.japaneseLarge.copyWith(
                  fontSize: 48,
                  fontWeight: FontWeight.bold,
                  color: Theme.of(context).colorScheme.primary,
                ),
                textAlign: TextAlign.center,
              ),
            ),

            const SizedBox(height: 8),

            // Romaji
            FadeAnimation(
              delay: 200,
              child: Text(
                onomatopoeia.romaji,
                style: AppTextStyles.bodyLarge.copyWith(
                  fontStyle: FontStyle.italic,
                  color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.7),
                ),
              ),
            ),

            const SizedBox(height: 16),

            // Meaning
            FadeAnimation(
              delay: 300,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.surface,
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.1),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Text(
                  onomatopoeia.meaning,
                  style: AppTextStyles.headlineSmall.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                  textAlign: TextAlign.center,
                ),
              ),
            ),

            const SizedBox(height: 24),

            // Audio Player
            FadeAnimation(
              delay: 400,
              child: AudioPlayerWidget(soundPath: onomatopoeia.soundPath),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatsSection(Onomatopoeia onomatopoeia, AppLocalizations l10n) {
    final categoryColor = _getCategoryColor(onomatopoeia.category);
    final localizedCategory = CategoryHelper.getLocalizedCategoryName(onomatopoeia.category, l10n);
    final isGiongo = onomatopoeia.soundType == 'giongo';

    return FadeAnimation(
      delay: 500,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            // Category
            Column(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: categoryColor.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    localizedCategory,
                    style: AppTextStyles.buttonSmall.copyWith(
                      color: categoryColor,
                    ),
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  l10n.category,
                  style: AppTextStyles.caption,
                ),
              ],
            ),

            // Difficulty
            Column(
              children: [
                DifficultyBadge(difficulty: onomatopoeia.difficulty),
                const SizedBox(height: 4),
                Text(
                  l10n.difficulty,
                  style: AppTextStyles.caption,
                ),
              ],
            ),

            // Sound Type
            Column(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: isGiongo
                        ? Colors.blue.withValues(alpha: 0.1)
                        : Colors.purple.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    isGiongo ? l10n.giongoShort : l10n.gitaigoShort,
                    style: AppTextStyles.buttonSmall.copyWith(
                      color: isGiongo
                          ? Colors.blue
                          : Colors.purple,
                    ),
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  l10n.type,
                  style: AppTextStyles.caption,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDetailsTab(Onomatopoeia onomatopoeia, AppLocalizations l10n) {
    return ListView(
      padding: const EdgeInsets.all(24),
      children: [
        // Example Sentence
        _buildInfoCard(
          icon: Icons.format_quote,
          title: l10n.exampleSentence,
          content: onomatopoeia.exampleSentence,
        ),

        const SizedBox(height: 16),

        // Translation
        _buildInfoCard(
          icon: Icons.translate,
          title: l10n.translation,
          content: onomatopoeia.exampleTranslation,
        ),

        const SizedBox(height: 16),

        // Usage Context
        if (onomatopoeia.usageContext.isNotEmpty)
          Column(
            children: [
              _buildInfoCard(
                icon: Icons.info,
                title: l10n.usageContext,
                content: onomatopoeia.usageContext,
              ),
              const SizedBox(height: 16),
            ],
          ),

        // Subcategory
        if (onomatopoeia.subCategory.isNotEmpty)
          Column(
            children: [
              _buildInfoCard(
                icon: Icons.category,
                title: l10n.subcategory,
                content: onomatopoeia.subCategory,
              ),
              const SizedBox(height: 16),
            ],
          ),

        // Tags
        if (onomatopoeia.tags.isNotEmpty)
          Column(
            children: [
              _buildInfoCard(
                icon: Icons.tag,
                title: l10n.tags,
                content: onomatopoeia.tags.join(', '),
              ),
            ],
          ),
      ],
    );
  }

  Widget _buildUsageTab(Onomatopoeia onomatopoeia, AppLocalizations l10n) {
    return ListView(
      padding: const EdgeInsets.all(24),
      children: [
        // Flip Card for Practice
        Center(
          child: FlipCardWidget(
            frontText: onomatopoeia.japanese,
            backText: '${onomatopoeia.romaji}\n\n${onomatopoeia.meaning}',
            category: CategoryHelper.getLocalizedCategoryName(onomatopoeia.category, l10n),
          ),
        ),

        const SizedBox(height: 32),

        // Usage Tips
        _buildInfoCard(
          icon: Icons.lightbulb,
          title: l10n.usageTips,
          content: _getUsageTips(onomatopoeia, l10n),
        ),

        const SizedBox(height: 16),

        // Common Mistakes
        _buildInfoCard(
          icon: Icons.warning,
          title: l10n.commonMistakes,
          content: _getCommonMistakes(onomatopoeia, l10n),
        ),

        const SizedBox(height: 16),

        // Cultural Notes
        _buildInfoCard(
          icon: Icons.public,
          title: l10n.culturalNotes,
          content: _getCulturalNotes(onomatopoeia, l10n),
        ),
      ],
    );
  }

  Widget _buildRelatedTab(Onomatopoeia onomatopoeia, AppLocalizations l10n) {
    final provider = Provider.of<OnomatopoeiaProvider>(context);
    final relatedWords = provider.onomatopoeiaList
        .where((item) =>
    item.category == onomatopoeia.category &&
        item.id != onomatopoeia.id)
        .take(10)
        .toList();

    final similarWords = provider.onomatopoeiaList
        .where((item) =>
    onomatopoeia.similarWords.contains(item.japanese) ||
        onomatopoeia.tags.any((tag) => item.tags.contains(tag)))
        .where((item) => item.id != onomatopoeia.id)
        .take(10)
        .toList();

    return ListView(
      padding: const EdgeInsets.all(24),
      children: [
        // Similar Words
        if (onomatopoeia.similarWords.isNotEmpty)
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                l10n.similarWords,
                style: AppTextStyles.headlineSmall.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: onomatopoeia.similarWords.map((word) {
                  return Chip(
                    label: Text(word),
                    backgroundColor: Theme.of(context).colorScheme.primary.withValues(alpha: 0.1),
                  );
                }).toList(),
              ),
              const SizedBox(height: 24),
            ],
          ),

        // Related in Same Category
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              l10n.moreCategoryWords(CategoryHelper.getLocalizedCategoryName(onomatopoeia.category, l10n)),
              style: AppTextStyles.headlineSmall.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),
            ...relatedWords.map((item) {
              return _buildRelatedItem(item, l10n);
            }),
          ],
        ),

        const SizedBox(height: 24),

        // Similar Words List
        if (similarWords.isNotEmpty)
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                l10n.similarSounds,
                style: AppTextStyles.headlineSmall.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 12),
              ...similarWords.map((item) {
                return _buildRelatedItem(item, l10n);
              }),
            ],
          ),
      ],
    );
  }

  Widget _buildRelatedItem(Onomatopoeia item, AppLocalizations l10n) {
    final categoryColor = _getCategoryColor(item.category);

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: categoryColor.withValues(alpha: 0.1),
          child: Text(
            item.japanese[0],
            style: TextStyle(
              color: categoryColor,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        title: Text(item.japanese),
        subtitle: Text(item.meaning),
        trailing: const Icon(Icons.chevron_right),
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => DetailsPage(onomatopoeiaId: item.id),
            ),
          );
        },
      ),
    );
  }

  Widget _buildInfoCard({
    required IconData icon,
    required String title,
    required String content,
  }) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, color: Theme.of(context).colorScheme.primary),
                const SizedBox(width: 12),
                Text(
                  title,
                  style: AppTextStyles.bodyLarge.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              content,
              style: AppTextStyles.bodyMedium,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBottomBar(Onomatopoeia onomatopoeia, AppLocalizations l10n) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        border: Border(
          top: BorderSide(
            color: Theme.of(context).dividerColor,
            width: 1,
          ),
        ),
      ),
      child: Row(
        children: [
          // Practice Button
          Expanded(
            child: ElevatedButton.icon(
              onPressed: () {
                // Navigate to practice/quiz
                _showPracticeOptions(l10n);
              },
              icon: const Icon(Icons.school),
              label: Text(l10n.practice),
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 16),
              ),
            ),
          ),

          const SizedBox(width: 12),

          // Search Web Button
          IconButton(
            onPressed: () {
              _searchOnWeb();
            },
            icon: const Icon(Icons.public),
            style: IconButton.styleFrom(
              backgroundColor: Theme.of(context).colorScheme.surfaceContainerHighest,
              padding: const EdgeInsets.all(16),
            ),
          ),
        ],
      ),
    );
  }

  void _showPracticeOptions(AppLocalizations l10n) {
    if (!mounted) return;

    showModalBottomSheet(
      context: context,
      builder: (context) {
        return Container(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                leading: const Icon(Icons.auto_stories),
                title: Text(l10n.flashcards),
                onTap: () {
                  Navigator.pop(context);
                  // Navigate to flashcards
                },
              ),
              ListTile(
                leading: const Icon(Icons.quiz),
                title: Text(l10n.quiz),
                onTap: () {
                  Navigator.pop(context);
                  // Navigate to quiz
                },
              ),
              ListTile(
                leading: const Icon(Icons.mic),
                title: Text(l10n.pronunciationPractice),
                onTap: () {
                  Navigator.pop(context);
                  // Navigate to pronunciation practice
                },
              ),
            ],
          ),
        );
      },
    );
  }

  Color _getCategoryColor(String category) {
    switch (category) {
      case 'Animal':
        return AppColors.animalColor;
      case 'Nature':
        return AppColors.natureColor;
      case 'Human':
        return AppColors.humanColor;
      case 'Object':
        return AppColors.objectColor;
      case 'Food':
        return AppColors.foodColor;
      case 'Vehicle':
        return AppColors.vehicleColor;
      case 'Music':
        return AppColors.musicColor;
      case 'Technology':
        return AppColors.technologyColor;
      default:
        return AppColors.primary;
    }
  }

  String _getUsageTips(Onomatopoeia onomatopoeia, AppLocalizations l10n) {
    switch (onomatopoeia.category) {
      case 'Animal':
        return l10n.usageTipAnimal(onomatopoeia.japanese);
      case 'Nature':
        return l10n.usageTipNature(onomatopoeia.japanese);
      case 'Human':
        return l10n.usageTipHuman;
      case 'Food':
        return l10n.usageTipFood(onomatopoeia.japanese);
      default:
        return l10n.usageTipDefault;
    }
  }

  String _getCommonMistakes(Onomatopoeia onomatopoeia, AppLocalizations l10n) {
    switch (onomatopoeia.soundType) {
      case 'giongo':
        return l10n.mistakeGiongo;
      case 'gitaigo':
        return l10n.mistakeGitaigo;
      default:
        return l10n.mistakeDefault;
    }
  }

  String _getCulturalNotes(Onomatopoeia onomatopoeia, AppLocalizations l10n) {
    if (onomatopoeia.category == 'Food' && onomatopoeia.japanese.contains('ネバネバ')) {
      return l10n.culturalNoteFood;
    }

    if (onomatopoeia.category == 'Animal' && onomatopoeia.japanese == 'ワンワン') {
      return l10n.culturalNoteAnimal;
    }

    return l10n.culturalNoteDefault;
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }
}