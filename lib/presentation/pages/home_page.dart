import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:onomatopoeia_app/core/themes/app_colors.dart';
import 'package:onomatopoeia_app/data/providers/onomatopoeia_provider.dart';
import 'package:onomatopoeia_app/presentation/widgets/home/search_bar.dart';
import 'package:onomatopoeia_app/presentation/widgets/common/loading_indicator.dart';
import 'package:onomatopoeia_app/data/providers/user_provider.dart';
import 'package:onomatopoeia_app/presentation/widgets/home/featured_card.dart';
import 'package:onomatopoeia_app/data/models/onomatopoeia_model.dart';
import 'package:onomatopoeia_app/core/utils/helpers/category_helper.dart';
import 'package:onomatopoeia_app/l10n/app_localizations.dart';
import 'onomatopoeia_details_page.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  String _currentSort = 'default';
  int _selectedCategoryIndex = 0;
  List<String> _categories = ['All'];
  bool _categoriesLoaded = false;

  @override
  void initState() {
    super.initState();
    _loadCategories();
  }

  Future<void> _loadCategories() async {
    final provider = Provider.of<OnomatopoeiaProvider>(context, listen: false);
    final categories = await provider.getCategories();
    if (mounted) {
      setState(() {
        _categories = categories;
        _categoriesLoaded = true;
      });
    }
  }

  void _showSortOptions(BuildContext context, OnomatopoeiaProvider provider) {
    final l10n = AppLocalizations.of(context)!;
    final sortOptions = [
      {'title': l10n.japaneseAsc, 'subtitle': l10n.alphabetical, 'icon': Icons.sort_by_alpha, 'color': AppColors.doraemonBlue, 'value': 'japanese_asc'},
      {'title': l10n.japaneseDesc, 'subtitle': l10n.reverseAlphabetical, 'icon': Icons.sort_by_alpha, 'color': AppColors.candyPink, 'value': 'japanese_desc'},
      {'title': l10n.difficultyAsc, 'subtitle': l10n.lowestDifficulty, 'icon': Icons.trending_up, 'color': AppColors.success, 'value': 'difficulty_asc'},
      {'title': l10n.difficultyDesc, 'subtitle': l10n.highestDifficulty, 'icon': Icons.trending_down, 'color': AppColors.error, 'value': 'difficulty_desc'},
      {'title': l10n.popularityDesc, 'subtitle': l10n.mostViewed, 'icon': Icons.local_fire_department, 'color': AppColors.warning, 'value': 'popularity_desc'},
      {'title': l10n.recent, 'subtitle': l10n.newlyAdded, 'icon': Icons.access_time, 'color': AppColors.candyLavender, 'value': 'date_desc'},
    ];

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (context) => Container(
        decoration: BoxDecoration(
          color: Theme.of(context).cardColor,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(30)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(height: 12),
            Container(width: 40, height: 4, decoration: BoxDecoration(color: Colors.grey.shade300, borderRadius: BorderRadius.circular(2))),
            const SizedBox(height: 24),
            Text(l10n.sortOptions, style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Theme.of(context).colorScheme.onSurface)),
            const SizedBox(height: 16),
            Flexible(
              child: ListView.builder(
                shrinkWrap: true,
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 40),
                itemCount: sortOptions.length,
                itemBuilder: (context, index) {
                  final opt = sortOptions[index];
                  final isSel = _currentSort == opt['value'];
                  return GestureDetector(
                    onTap: () {
                      setState(() => _currentSort = opt['value'] as String);
                      provider.sortOnomatopoeia(opt['value'] as String);
                      Navigator.pop(context);
                    },
                    child: Container(
                      margin: const EdgeInsets.only(bottom: 12),
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: isSel ? (opt['color'] as Color).withValues(alpha: 0.1) : (Theme.of(context).brightness == Brightness.dark ? Colors.white.withValues(alpha: 0.05) : Colors.grey.shade50),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: isSel ? opt['color'] as Color : Colors.transparent, width: 2),
                      ),
                      child: Row(
                        children: [
                          Icon(opt['icon'] as IconData, color: opt['color'] as Color),
                          const SizedBox(width: 16),
                          Expanded(child: Text(opt['title'] as String, style: const TextStyle(fontWeight: FontWeight.bold))),
                          if (isSel) Icon(Icons.check_circle, color: opt['color'] as Color),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<OnomatopoeiaProvider>(context);
    final userProvider = Provider.of<UserProvider>(context);
    final onomatopoeiaProvider = Provider.of<OnomatopoeiaProvider>(context);
    final l10n = AppLocalizations.of(context)!;
    final topPadding = MediaQuery.of(context).padding.top;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: provider.isLoading
          ? const LoadingIndicator()
          : CustomScrollView(
              slivers: [
                SliverAppBar(
                  expandedHeight: 220, 
                  pinned: true,
                  elevation: 0,
                  backgroundColor: Colors.transparent,
                  flexibleSpace: FlexibleSpaceBar(
                    background: Stack(
                      children: [
                        Container(
                          decoration: const BoxDecoration(
                            gradient: AppColors.skyGradient,
                            borderRadius: BorderRadius.only(
                              bottomLeft: Radius.circular(50),
                              bottomRight: Radius.circular(50),
                            ),
                          ),
                        ),
                        Padding(
                          padding: EdgeInsets.fromLTRB(24, topPadding + 16, 24, 16), 
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisAlignment: MainAxisAlignment.center, 
                            children: [
                              Row(
                                children: [
                                  Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(l10n.welcomeBack, style: const TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.bold)),
                                      Text(userProvider.username, style: const TextStyle(color: Colors.white, fontSize: 28, fontWeight: FontWeight.w900)),
                                    ],
                                  ),
                                  const Spacer(),
                                  _buildDoraemonAvatar(),
                                ],
                              ),
                              const SizedBox(height: 16), 
                              SearchBarWidget(onSearchChanged: provider.searchOnomatopoeia),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildQuickStats(context, userProvider, onomatopoeiaProvider),
                        const SizedBox(height: 32),
                        _buildCategoriesScroll(context, provider),
                        const SizedBox(height: 32),
                        _buildFeaturedRow(context, provider),
                        const SizedBox(height: 24),
                        _buildResultsTitle(context, provider),
                      ],
                    ),
                  ),
                ),

                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(24, 0, 24, 120),
                  sliver: provider.filteredList.isEmpty
                      ? SliverToBoxAdapter(child: _buildEmpty(l10n, provider))
                      : SliverGrid(
                          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 2, 
                            crossAxisSpacing: 16, 
                            mainAxisSpacing: 16, 
                            childAspectRatio: 0.95, // Increased from 0.85 to reduce height
                          ),
                          delegate: SliverChildBuilderDelegate(
                            (context, index) => _buildCuteWordCard(provider.filteredList[index], isDark),
                            childCount: provider.filteredList.length,
                          ),
                        ),
                ),
              ],
            ),
    );
  }

  Widget _buildDoraemonAvatar() {
    return Container(
      padding: const EdgeInsets.all(2),
      decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle),
      child: const CircleAvatar(
        radius: 30,
        backgroundColor: AppColors.candySky,
        backgroundImage: AssetImage('assets/images/doraemon/doraemon.png'),
      ),
    );
  }

  Widget _buildQuickStats(BuildContext context, UserProvider userProvider, OnomatopoeiaProvider onomatopoeiaProvider) {
    final l10n = AppLocalizations.of(context)!;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final favoriteCount = onomatopoeiaProvider.getFavorites().length;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(30),
        boxShadow: [
          BoxShadow(
            color: AppColors.doraemonBlue.withValues(alpha: isDark ? 0.2 : 0.05), 
            blurRadius: 15, 
            offset: const Offset(0, 5)
          )
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _buildStat(context, userProvider.userLevel.toString(), l10n.level, AppColors.warning, Icons.stars_rounded),
          _buildStat(context, userProvider.learnedWords.toString(), l10n.words, AppColors.doraemonBlue, Icons.auto_stories_rounded),
          _buildStat(context, favoriteCount.toString(), l10n.favorites, AppColors.error, Icons.favorite_rounded),
        ],
      ),
    );
  }

  Widget _buildStat(BuildContext context, String val, String label, Color color, IconData icon) {
    return Column(
      children: [
        Icon(icon, color: color, size: 22),
        const SizedBox(height: 4),
        Text(
          val, 
          style: TextStyle(
            fontSize: 20, 
            fontWeight: FontWeight.bold, 
            color: Theme.of(context).colorScheme.onSurface
          )
        ),
        Text(
          label, 
          style: TextStyle(
            fontSize: 12, 
            fontWeight: FontWeight.w600, 
            color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.6)
          )
        ),
      ],
    );
  }

  Widget _buildCategoriesScroll(BuildContext context, OnomatopoeiaProvider provider) {
    if (!_categoriesLoaded) return const SizedBox.shrink();
    final l10n = AppLocalizations.of(context)!;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          l10n.categories, 
          style: TextStyle(
            fontSize: 18, 
            fontWeight: FontWeight.bold, 
            color: Theme.of(context).colorScheme.onSurface
          )
        ),
        const SizedBox(height: 12),
        SizedBox(
          height: 100,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            itemCount: _categories.length,
            itemBuilder: (context, index) {
              final cat = _categories[index];
              final isSel = _selectedCategoryIndex == index;
              final color = CategoryHelper.getCategoryColor(cat);
              return GestureDetector(
                onTap: () {
                  setState(() => _selectedCategoryIndex = index);
                  provider.filterByCategory(cat);
                },
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 300),
                  margin: const EdgeInsets.only(right: 12),
                  width: 85,
                  decoration: BoxDecoration(
                    color: isSel ? color : (isDark ? Colors.grey.shade900 : Colors.white),
                    borderRadius: BorderRadius.circular(25),
                    border: Border.all(
                      color: isSel ? color : color.withValues(alpha: 0.2), 
                      width: 3
                    ),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(CategoryHelper.getCategoryIcon(cat), color: isSel ? Colors.white : color, size: 28),
                      const SizedBox(height: 4),
                      Text(
                        CategoryHelper.getLocalizedCategoryName(cat, l10n),
                        style: TextStyle(
                          fontSize: 11, 
                          fontWeight: FontWeight.bold, 
                          color: isSel ? Colors.white : Theme.of(context).colorScheme.onSurface
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildFeaturedRow(BuildContext context, OnomatopoeiaProvider provider) {
    final featured = provider.onomatopoeiaList.where((item) => item.viewCount > 5).take(5).toList();
    if (featured.isEmpty) return const SizedBox.shrink();
    final l10n = AppLocalizations.of(context)!;
    
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          l10n.featuredToday, 
          style: TextStyle(
            fontSize: 18, 
            fontWeight: FontWeight.bold, 
            color: Theme.of(context).colorScheme.onSurface
          )
        ),
        const SizedBox(height: 12),
        SizedBox(height: 180, child: PageView.builder(itemCount: featured.length, itemBuilder: (context, i) => FeaturedCard(onomatopoeia: featured[i]))),
      ],
    );
  }

  Widget _buildResultsTitle(BuildContext context, OnomatopoeiaProvider provider) {
    final l10n = AppLocalizations.of(context)!;
    
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          '${provider.filteredList.length} ${l10n.results}', 
          style: TextStyle(
            fontSize: 18, 
            fontWeight: FontWeight.bold, 
            color: Theme.of(context).colorScheme.onSurface
          )
        ),
        GestureDetector(
          onTap: () => _showSortOptions(context, provider),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            decoration: BoxDecoration(
              color: Theme.of(context).brightness == Brightness.dark ? Colors.white.withValues(alpha: 0.1) : AppColors.candyPink.withValues(alpha: 0.2), 
              borderRadius: BorderRadius.circular(20)
            ),
            child: Row(
              children: [
                const Icon(Icons.sort_rounded, size: 18, color: AppColors.error),
                const SizedBox(width: 8),
                Text(
                  _getSortLabel(_currentSort, l10n), 
                  style: const TextStyle(fontWeight: FontWeight.bold, color: AppColors.error)
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  String _getSortLabel(String sortValue, AppLocalizations l10n) {
    switch (sortValue) {
      case 'japanese_asc': return l10n.japaneseAsc;
      case 'japanese_desc': return l10n.japaneseDesc;
      case 'difficulty_asc': return l10n.difficultyAsc;
      case 'difficulty_desc': return l10n.difficultyDesc;
      case 'popularity_desc': return l10n.popularityDesc;
      case 'date_desc': return l10n.recent;
      default: return l10n.defaultSort;
    }
  }

  Widget _buildCuteWordCard(Onomatopoeia item, bool isDark) {
    final color = CategoryHelper.getCategoryColor(item.category);
    return Container(
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(30),
        border: Border.all(color: color.withValues(alpha: 0.2), width: 2),
        boxShadow: [
          BoxShadow(
            color: color.withValues(alpha: isDark ? 0.2 : 0.1),
            blurRadius: 15,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: InkWell(
        onTap: () => Navigator.push(context, MaterialPageRoute(builder: (context) => OnomatopoeiaDetailsPage(onomatopoeia: item))),
        borderRadius: BorderRadius.circular(30),
        child: Padding(
          padding: const EdgeInsets.all(12), // Reduced from 16
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                item.japanese, 
                style: TextStyle(
                  fontSize: 20, // Reduced from 22
                  fontWeight: FontWeight.bold, 
                  color: Theme.of(context).colorScheme.onSurface
                ), 
                textAlign: TextAlign.center
              ),
              const SizedBox(height: 2),
              Text(
                item.romaji, 
                style: TextStyle(
                  fontSize: 11, // Reduced from 12
                  color: isDark ? Colors.white70 : color, 
                  fontStyle: FontStyle.italic
                )
              ),
              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.1), 
                  borderRadius: BorderRadius.circular(12)
                ),
                child: Text(
                  item.meaning, 
                  maxLines: 2, 
                  overflow: TextOverflow.ellipsis, 
                  style: TextStyle(
                    fontSize: 10, // Reduced from 11
                    fontWeight: FontWeight.w600, 
                    color: Theme.of(context).colorScheme.onSurface
                  ), 
                  textAlign: TextAlign.center
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildEmpty(AppLocalizations l10n, OnomatopoeiaProvider provider) {
    return Column(
      children: [
        const SizedBox(height: 60),
        Opacity(opacity: 0.3, child: Image.asset('assets/images/doraemon/doraemon.png', width: 140)),
        const SizedBox(height: 20),
        Text(l10n.noResults, style: TextStyle(fontSize: 18, color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.6), fontWeight: FontWeight.bold)),
        TextButton(onPressed: () => provider.clearAllFilters(), child: Text(l10n.clearFilters, style: const TextStyle(fontWeight: FontWeight.bold))),
      ],
    );
  }
}
