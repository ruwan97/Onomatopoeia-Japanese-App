import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:onomatopoeia_app/core/themes/app_text_styles.dart';
import 'package:onomatopoeia_app/core/themes/app_colors.dart';
import 'package:onomatopoeia_app/data/providers/onomatopoeia_provider.dart';
import 'package:onomatopoeia_app/presentation/widgets/home/search_bar.dart';
import 'package:onomatopoeia_app/presentation/widgets/common/loading_indicator.dart';
import 'package:onomatopoeia_app/data/providers/user_provider.dart';
import 'package:onomatopoeia_app/presentation/widgets/home/featured_card.dart';
import 'package:onomatopoeia_app/data/models/onomatopoeia_model.dart';
import 'onomatopoeia_details_page.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final ScrollController _scrollController = ScrollController();
  String _currentSort = 'default';
  int _selectedCategoryIndex = 0;
  List<String> _categories = ['All'];
  bool _categoriesLoaded = false;

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
    _loadCategories();
  }

  @override
  void dispose() {
    _scrollController.removeListener(_onScroll);
    _scrollController.dispose();
    super.dispose();
  }

  void _onScroll() {
    setState(() {});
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

  Color _getCategoryColor(String category) {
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

  IconData _getCategoryIcon(String category) {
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

  void _showSortOptions(BuildContext context, OnomatopoeiaProvider provider) {
    final sortOptions = [
      {'title': 'A-Z Japanese', 'subtitle': 'Alphabetical', 'icon': Icons.sort_by_alpha, 'color': Colors.blue, 'value': 'japanese_asc'},
      {'title': 'Z-A Japanese', 'subtitle': 'Reverse alphabetical', 'icon': Icons.sort_by_alpha, 'color': Colors.blue.shade300, 'value': 'japanese_desc'},
      {'title': 'Easy First', 'subtitle': 'Lowest difficulty', 'icon': Icons.trending_up, 'color': Colors.green, 'value': 'difficulty_asc'},
      {'title': 'Hard First', 'subtitle': 'Highest difficulty', 'icon': Icons.trending_down, 'color': Colors.red, 'value': 'difficulty_desc'},
      {'title': 'Popular', 'subtitle': 'Most viewed', 'icon': Icons.local_fire_department, 'color': Colors.orange, 'value': 'popularity_desc'},
      {'title': 'Recent', 'subtitle': 'Newly added', 'icon': Icons.access_time, 'color': Colors.purple, 'value': 'date_desc'},
    ];

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (context) {
        return Container(
          decoration: BoxDecoration(
            color: Theme.of(context).scaffoldBackgroundColor,
            borderRadius: const BorderRadius.only(topLeft: Radius.circular(24), topRight: Radius.circular(24)),
          ),
          child: SafeArea(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(margin: const EdgeInsets.only(top: 12, bottom: 16), width: 40, height: 4, decoration: BoxDecoration(color: Theme.of(context).dividerColor, borderRadius: BorderRadius.circular(2))),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  child: Row(
                    children: [
                      Icon(Icons.sort, color: Theme.of(context).colorScheme.primary, size: 24),
                      const SizedBox(width: 12),
                      Text('Sort Options', style: AppTextStyles.headlineSmall.copyWith(fontWeight: FontWeight.bold)),
                      const Spacer(),
                      IconButton(onPressed: () => Navigator.pop(context), icon: const Icon(Icons.close)),
                    ],
                  ),
                ),
                const SizedBox(height: 8),
                Container(
                  constraints: BoxConstraints(maxHeight: MediaQuery.of(context).size.height * 0.55),
                  child: ListView.separated(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                    shrinkWrap: true,
                    itemCount: sortOptions.length,
                    separatorBuilder: (context, index) => const SizedBox(height: 6),
                    itemBuilder: (context, index) {
                      final option = sortOptions[index];
                      return _buildSortOptionItem(
                        context: context,
                        title: option['title'] as String,
                        subtitle: option['subtitle'] as String,
                        icon: option['icon'] as IconData,
                        color: option['color'] as Color,
                        value: option['value'] as String,
                        isSelected: _currentSort == option['value'],
                        onTap: () {
                          setState(() => _currentSort = option['value'] as String);
                          provider.sortOnomatopoeia(option['value'] as String);
                          Navigator.pop(context);
                        },
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildSortOptionItem({required BuildContext context, required String title, required String subtitle, required IconData icon, required Color color, required String value, required bool isSelected, required VoidCallback onTap}) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.withOpacity(color, 0.12) : Theme.of(context).colorScheme.surface,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: isSelected ? color : Colors.transparent, width: isSelected ? 1.5 : 0),
        ),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        margin: const EdgeInsets.symmetric(vertical: 4),
        child: Row(
          children: [
            Container(
              width: 36, height: 36,
              decoration: BoxDecoration(color: AppColors.withOpacity(color, 0.08), borderRadius: BorderRadius.circular(10)),
              child: Icon(icon, color: isSelected ? color : AppColors.withOpacity(color, 0.7), size: 20),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: AppTextStyles.bodyMedium.copyWith(fontWeight: FontWeight.w600, color: isSelected ? color : null)),
                  Text(subtitle, style: AppTextStyles.caption.copyWith(color: Colors.grey)),
                ],
              ),
            ),
            if (isSelected) Icon(Icons.check_circle, color: color, size: 20),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<OnomatopoeiaProvider>(context);
    final userProvider = Provider.of<UserProvider>(context);
    final topPadding = MediaQuery.of(context).padding.top;

    return Scaffold(
      backgroundColor: Theme.of(context).colorScheme.surface,
      body: SafeArea(
        top: false,
        bottom: false,
        child: provider.isLoading
            ? const LoadingIndicator()
            : NestedScrollView(
                headerSliverBuilder: (context, innerBoxIsScrolled) => [
                  SliverAppBar(
                    expandedHeight: 200, // Reduced height to match other pages
                    pinned: true,
                    elevation: 0,
                    backgroundColor: AppColors.doraemonBlue,
                    title: innerBoxIsScrolled 
                      ? const Text('Home', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)) 
                      : null,
                    flexibleSpace: FlexibleSpaceBar(
                      background: Container(
                        decoration: const BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                            colors: [AppColors.doraemonLightBlue, AppColors.doraemonBlue],
                          ),
                        ),
                        child: Padding(
                          padding: EdgeInsets.fromLTRB(24, topPadding + 16, 24, 16), // Aligned with other pages
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.center,
                            children: [
                              Expanded(
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Text(
                                      'Welcome back,', 
                                      style: AppTextStyles.bodyLarge.copyWith(
                                        color: AppColors.withOpacity(Colors.white, 0.8), 
                                        fontSize: 14,
                                      ),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      userProvider.username, 
                                      style: AppTextStyles.headlineLarge.copyWith(
                                        color: Colors.white, 
                                        fontWeight: FontWeight.bold,
                                        fontSize: 28,
                                      ),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                    const SizedBox(height: 16),
                                    SearchBarWidget(onSearchChanged: provider.searchOnomatopoeia),
                                  ],
                                ),
                              ),
                              const SizedBox(width: 16),
                              _buildDoraemonImage(),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
                body: CustomScrollView(
                  controller: _scrollController,
                  slivers: [
                    SliverToBoxAdapter(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _buildQuickStats(context, userProvider.getUserStats()),
                            const SizedBox(height: 32),
                            _buildCategoriesSection(context, provider),
                            const SizedBox(height: 32),
                            if (provider.onomatopoeiaList.any((item) => item.viewCount > 10))
                              _buildFeaturedSection(context, provider),
                            _buildResultsHeader(context, provider),
                            const SizedBox(height: 16),
                          ],
                        ),
                      ),
                    ),
                    SliverPadding(
                      padding: const EdgeInsets.fromLTRB(24, 0, 24, 120),
                      sliver: provider.filteredList.isEmpty
                          ? SliverToBoxAdapter(child: _buildEmptyContent(context, provider))
                          : SliverGrid(
                              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                                crossAxisCount: 2, 
                                crossAxisSpacing: 16, 
                                mainAxisSpacing: 16, 
                                childAspectRatio: 0.85,
                              ),
                              delegate: SliverChildBuilderDelegate(
                                (context, index) => _buildCompactOnomatopoeiaCard(provider.filteredList[index], context, provider),
                                childCount: provider.filteredList.length,
                              ),
                            ),
                    ),
                  ],
                ),
              ),
      ),
    );
  }

  Widget _buildDoraemonImage() {
    return Container(
      width: 65, 
      height: 65,
      decoration: BoxDecoration(
        shape: BoxShape.circle, 
        border: Border.all(color: Colors.white, width: 2),
        boxShadow: [
          BoxShadow(
            color: AppColors.withOpacity(Colors.black, 0.15),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(32.5),
        child: Image.asset(
          'assets/images/doraemon/doraemon.png', 
          fit: BoxFit.cover, 
          errorBuilder: (c, e, s) => Container(
            color: AppColors.doraemonBlue,
            child: const Icon(Icons.pets, color: Colors.white, size: 30),
          ),
        ),
      ),
    );
  }

  Widget _buildQuickStats(BuildContext context, Map<String, dynamic> stats) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface, 
        borderRadius: BorderRadius.circular(24), 
        boxShadow: [
          BoxShadow(
            color: AppColors.withOpacity(Colors.black, 0.05), 
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          _buildStatItem(context: context, value: '${stats['level']}', label: 'Level', color: Colors.amber, icon: Icons.star),
          _buildStatItem(context: context, value: '${stats['learnedWords']}', label: 'Words', color: AppColors.doraemonBlue, icon: Icons.book),
          _buildStatItem(context: context, value: '${stats['streak']}', label: 'Days', color: Colors.red, icon: Icons.local_fire_department),
        ],
      ),
    );
  }

  Widget _buildStatItem({required BuildContext context, required String value, required String label, required Color color, required IconData icon}) {
    return Column(
      children: [
        Icon(icon, color: color, size: 20),
        const SizedBox(height: 4),
        Text(value, style: AppTextStyles.headlineSmall.copyWith(fontWeight: FontWeight.bold, fontSize: 18)),
        Text(label, style: AppTextStyles.caption.copyWith(color: Colors.grey)),
      ],
    );
  }

  Widget _buildCategoriesSection(BuildContext context, OnomatopoeiaProvider provider) {
    if (!_categoriesLoaded) return const Center(child: CircularProgressIndicator());
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Categories', style: AppTextStyles.headlineSmall.copyWith(fontWeight: FontWeight.bold, fontSize: 18)),
        const SizedBox(height: 16),
        SizedBox(
          height: 110,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            itemCount: _categories.length,
            itemBuilder: (context, index) {
              final cat = _categories[index];
              final isSelected = _selectedCategoryIndex == index;
              final categoryColor = _getCategoryColor(cat);
              
              return Padding(
                padding: const EdgeInsets.only(right: 16),
                child: GestureDetector(
                  onTap: () {
                    setState(() => _selectedCategoryIndex = index);
                    provider.filterByCategory(cat);
                  },
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 300),
                    width: 100,
                    decoration: BoxDecoration(
                      color: isSelected 
                          ? categoryColor 
                          : AppColors.withOpacity(categoryColor, 0.12),
                      borderRadius: BorderRadius.circular(24),
                      border: Border.all(
                        color: isSelected ? categoryColor : AppColors.withOpacity(categoryColor, 0.4),
                        width: 2,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: categoryColor.withOpacity(isSelected ? 0.3 : 0.05),
                          blurRadius: isSelected ? 15 : 5,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: isSelected ? Colors.white.withOpacity(0.2) : categoryColor.withOpacity(0.15),
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            _getCategoryIcon(cat), 
                            color: isSelected ? Colors.white : categoryColor,
                            size: 28,
                          ),
                        ),
                        const SizedBox(height: 10),
                        Text(
                          cat, 
                          style: AppTextStyles.bodySmall.copyWith(
                            fontWeight: isSelected ? FontWeight.bold : FontWeight.w600,
                            color: isSelected ? Colors.white : categoryColor,
                            fontSize: 13,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildFeaturedSection(BuildContext context, OnomatopoeiaProvider provider) {
    final featured = provider.onomatopoeiaList.where((item) => item.viewCount > 10).take(3).toList();
    if (featured.isEmpty) return const SizedBox.shrink();
    
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Featured Today', style: AppTextStyles.headlineSmall.copyWith(fontWeight: FontWeight.bold, fontSize: 18)),
        const SizedBox(height: 16),
        SizedBox(height: 180, child: PageView.builder(itemCount: featured.length, itemBuilder: (context, i) => FeaturedCard(onomatopoeia: featured[i]))),
        const SizedBox(height: 24),
      ],
    );
  }

  Widget _buildResultsHeader(BuildContext context, OnomatopoeiaProvider provider) {
    return Row(
      children: [
        Text('${provider.filteredList.length} Results', style: AppTextStyles.bodyLarge.copyWith(fontWeight: FontWeight.bold)),
        const Spacer(),
        TextButton.icon(
          onPressed: () => _showSortOptions(context, provider), 
          icon: const Icon(Icons.sort, size: 16), 
          label: Text(_getSortLabel(_currentSort)),
        ),
      ],
    );
  }

  String _getSortLabel(String sortValue) {
    switch (sortValue) {
      case 'japanese_asc': return 'A-Z';
      case 'japanese_desc': return 'Z-A';
      case 'difficulty_asc': return 'Easy';
      case 'difficulty_desc': return 'Hard';
      case 'popularity_desc': return 'Popular';
      case 'date_desc': return 'Recent';
      default: return 'Default';
    }
  }

  Widget _buildCompactOnomatopoeiaCard(Onomatopoeia item, BuildContext context, OnomatopoeiaProvider provider) {
    final categoryColor = _getCategoryColor(item.category);
    
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: () => Navigator.push(context, MaterialPageRoute(builder: (context) => OnomatopoeiaDetailsPage(onomatopoeia: item))),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: AppColors.withOpacity(categoryColor, 0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  item.category,
                  style: TextStyle(color: categoryColor, fontSize: 10, fontWeight: FontWeight.bold),
                ),
              ),
              const SizedBox(height: 8),
              Text(
                item.japanese, 
                style: AppTextStyles.japaneseMedium.copyWith(fontWeight: FontWeight.bold, fontSize: 18),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              Text(
                item.romaji, 
                style: AppTextStyles.bodySmall.copyWith(fontStyle: FontStyle.italic, color: Colors.grey),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              const Spacer(),
              Text(
                item.meaning, 
                maxLines: 2, 
                overflow: TextOverflow.ellipsis, 
                style: AppTextStyles.bodySmall.copyWith(height: 1.2),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildEmptyContent(BuildContext context, OnomatopoeiaProvider provider) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const SizedBox(height: 40),
          Icon(Icons.search_off, size: 80, color: AppColors.withOpacity(Colors.grey, 0.5)), 
          const SizedBox(height: 16),
          const Text('No results found', style: TextStyle(fontSize: 18, color: Colors.grey)), 
          TextButton(onPressed: () => provider.clearAllFilters(), child: const Text('Clear Filters')),
        ],
      ),
    );
  }
}
