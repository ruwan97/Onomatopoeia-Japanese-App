import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:onomatopoeia_app/core/themes/app_text_styles.dart';
import 'package:onomatopoeia_app/core/themes/app_colors.dart';
import 'package:onomatopoeia_app/data/providers/onomatopoeia_provider.dart';
import 'package:onomatopoeia_app/presentation/widgets/common/app_bar_custom.dart';
import 'package:onomatopoeia_app/presentation/widgets/common/loading_indicator.dart';
import '../../data/models/onomatopoeia_model.dart';

import 'package:onomatopoeia_app/core/utils/helpers/category_helper.dart';
import 'package:onomatopoeia_app/l10n/app_localizations.dart';
import 'details_page.dart';

class ExplorePage extends StatefulWidget {
  const ExplorePage({super.key});

  @override
  State<ExplorePage> createState() => _ExplorePageState();
}

class _ExplorePageState extends State<ExplorePage>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 5, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<OnomatopoeiaProvider>(context);
    final l10n = AppLocalizations.of(context)!;

    final categories = [
      l10n.all,
      l10n.popular,
      l10n.newest,
      l10n.difficult,
      l10n.easy
    ];

    return Scaffold(
      appBar: AppBarCustom(
        title: l10n.explore,
        showBackButton: false,
        actions: [
          IconButton(
            icon: const Icon(Icons.filter_alt),
            onPressed: () {
              _showFilterDialog(context, provider, l10n);
            },
          ),
        ],
      ),
      body: provider.isLoading
          ? const LoadingIndicator()
          : Column(
              children: [
                // Tab Bar
                Container(
                  decoration: BoxDecoration(
                    color: Theme.of(context).colorScheme.surface,
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.05),
                        blurRadius: 8,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: TabBar(
                    controller: _tabController,
                    tabs: categories
                        .map((category) => Tab(text: category))
                        .toList(),
                    labelColor: AppColors.doraemonBlue,
                    unselectedLabelColor: Theme.of(context)
                        .colorScheme
                        .onSurface
                        .withValues(alpha: 0.6),
                    indicatorSize: TabBarIndicatorSize.label,
                    indicatorPadding: const EdgeInsets.symmetric(horizontal: 4),
                    indicatorColor: AppColors.doraemonBlue,
                    isScrollable: true,
                  ),
                ),

                // Tab Views
                Expanded(
                  child: TabBarView(
                    controller: _tabController,
                    children: [
                      _buildCategoryView('All', provider, l10n),
                      _buildCategoryView('Popular', provider, l10n),
                      _buildCategoryView('New', provider, l10n),
                      _buildCategoryView('Difficult', provider, l10n),
                      _buildCategoryView('Easy', provider, l10n),
                    ],
                  ),
                ),
              ],
            ),
    );
  }

  Widget _buildCategoryView(String category, OnomatopoeiaProvider provider, AppLocalizations l10n) {
    List<Onomatopoeia> items = [];

    switch (category) {
      case 'All':
        items = provider.filteredList;
        break;
      case 'Popular':
        items = [...provider.onomatopoeiaList]
          ..sort((a, b) => b.viewCount.compareTo(a.viewCount));
        break;
      case 'New':
        items = [...provider.onomatopoeiaList]
          ..sort((a, b) => b.addedDate.compareTo(a.addedDate));
        break;
      case 'Difficult':
        items = provider.onomatopoeiaList
            .where((item) => item.difficulty >= 4)
            .toList();
        break;
      case 'Easy':
        items = provider.onomatopoeiaList
            .where((item) => item.difficulty <= 2)
            .toList();
        break;
    }

    if (items.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.explore_off,
              size: 80,
              color: Theme.of(context)
                  .colorScheme
                  .onSurface
                  .withValues(alpha: 0.3),
            ),
            const SizedBox(height: 16),
            Text(
              l10n.noItemsFound,
              style: AppTextStyles.headlineSmall.copyWith(
                color: Theme.of(context)
                    .colorScheme
                    .onSurface
                    .withValues(alpha: 0.6),
              ),
            ),
          ],
        ),
      );
    }

    return GridView.builder(
      padding: const EdgeInsets.all(16),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 16,
        mainAxisSpacing: 16,
        childAspectRatio: 0.8,
      ),
      itemCount: items.length,
      itemBuilder: (context, index) {
        return _buildExploreCard(items[index], l10n);
      },
    );
  }

  Widget _buildExploreCard(Onomatopoeia item, AppLocalizations l10n) {
    final categoryColor = _getCategoryColor(item.category);

    return GestureDetector(
      onTap: () {
        _navigateToDetails(item);
      },
      child: Card(
        elevation: 4,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
        child: Stack(
          children: [
            // Background Image/Color
            Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(20),
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    categoryColor.withValues(alpha: 0.2),
                    categoryColor.withValues(alpha: 0.5),
                  ],
                ),
              ),
            ),

            // Content
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  // Category Badge
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                    decoration: BoxDecoration(
                      color: categoryColor,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      CategoryHelper.getLocalizedCategoryName(item.category, l10n),
                      style: AppTextStyles.buttonSmall
                          .copyWith(color: Colors.white),
                    ),
                  ),

                  // Japanese Text
                  Center(
                    child: Text(
                      item.japanese,
                      style: AppTextStyles.japaneseMedium.copyWith(
                        color: Colors.white,
                        shadows: [
                          Shadow(
                            color: Colors.black.withValues(alpha: 0.3),
                            blurRadius: 4,
                            offset: const Offset(1, 1),
                          ),
                        ],
                      ),
                    ),
                  ),

                  // Meaning
                  Text(
                    item.meaning,
                    style: AppTextStyles.bodyMedium.copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.w500,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),

                  // Footer
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      // Difficulty
                      Row(
                        children: List.generate(5, (i) {
                          return Icon(
                            i < item.difficulty
                                ? Icons.star
                                : Icons.star_border,
                            size: 16,
                            color: Colors.white,
                          );
                        }),
                      ),

                      // Views
                      Row(
                        children: [
                          const Icon(Icons.visibility,
                              size: 16, color: Colors.white),
                          const SizedBox(width: 4),
                          Text(
                            '${item.viewCount}',
                            style: AppTextStyles.caption
                                .copyWith(color: Colors.white),
                          ),
                        ],
                      ),
                    ],
                  ),
                ],
              ),
            ),

            // Favorite Button
            Positioned(
              top: 8,
              right: 8,
              child: IconButton(
                icon: Icon(
                  item.isFavorite ? Icons.favorite : Icons.favorite_border,
                  color: item.isFavorite ? Colors.red : Colors.white,
                  size: 24,
                ),
                onPressed: () {
                  Provider.of<OnomatopoeiaProvider>(context, listen: false)
                      .toggleFavorite(item.id);
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _navigateToDetails(Onomatopoeia item) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => DetailsPage(onomatopoeiaId: item.id),
      ),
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

  void _showFilterDialog(BuildContext context, OnomatopoeiaProvider provider, AppLocalizations l10n) {
    Map<String, bool> difficultyFilters = {
      l10n.allLevels: true,
      l10n.beginnerLevel: false,
      l10n.intermediateLevel: false,
      l10n.advancedLevel: false,
    };

    Map<String, bool> soundTypeFilters = {
      l10n.allTypes: true,
      l10n.giongo: false,
      l10n.gitaigo: false,
    };

    Map<String, bool> sortByFilters = {
      l10n.defaultSort: true,
      l10n.popularityDesc: false,
      l10n.newest: false,
      l10n.alphabetical: false,
    };

    showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setState) {
            return AlertDialog(
              title: Text(l10n.filterOptions),
              content: SizedBox(
                width: double.maxFinite,
                child: ListView(
                  shrinkWrap: true,
                  children: [
                    _buildFilterSection(
                      l10n.difficulty,
                      difficultyFilters,
                      (entry) {
                        setState(() {
                          if (entry.value == true &&
                              entry.key != l10n.allLevels) {
                            difficultyFilters[l10n.allLevels] = false;
                          } else if (entry.key == l10n.allLevels &&
                              entry.value == true) {
                            difficultyFilters.forEach((key, _) {
                              difficultyFilters[key] = key == l10n.allLevels;
                            });
                          }
                          difficultyFilters[entry.key] = entry.value ?? false;
                        });
                      },
                    ),
                    const SizedBox(height: 16),
                    _buildFilterSection(
                      l10n.type,
                      soundTypeFilters,
                      (entry) {
                        setState(() {
                          if (entry.value == true && entry.key != l10n.allTypes) {
                            soundTypeFilters[l10n.allTypes] = false;
                          } else if (entry.key == l10n.allTypes &&
                              entry.value == true) {
                            soundTypeFilters.forEach((key, _) {
                              soundTypeFilters[key] = key == l10n.allTypes;
                            });
                          }
                          soundTypeFilters[entry.key] = entry.value ?? false;
                        });
                      },
                    ),
                    const SizedBox(height: 16),
                    _buildFilterSection(
                      l10n.sortBy,
                      sortByFilters,
                      (entry) {
                        setState(() {
                          if (entry.value == true) {
                            sortByFilters.forEach((key, _) {
                              sortByFilters[key] = key == entry.key;
                            });
                          }
                        });
                      },
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: Text(l10n.cancel),
                ),
                ElevatedButton(
                  onPressed: () {
                    _applyFilters(
                      difficultyFilters,
                      soundTypeFilters,
                      sortByFilters,
                      provider,
                      l10n,
                    );
                    Navigator.pop(context);
                  },
                  child: Text(l10n.apply),
                ),
              ],
            );
          },
        );
      },
    );
  }

  Widget _buildFilterSection(
    String title,
    Map<String, bool> options,
    void Function(MapEntry<String, bool?>) onChanged,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: AppTextStyles.bodyLarge.copyWith(fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 8),
        ...options.entries.map((entry) {
          return Padding(
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: Row(
              children: [
                Checkbox(
                  value: entry.value,
                  onChanged: (value) => onChanged(MapEntry(entry.key, value)),
                ),
                Text(entry.key),
              ],
            ),
          );
        }),
      ],
    );
  }

  void _applyFilters(
    Map<String, bool> difficultyFilters,
    Map<String, bool> soundTypeFilters,
    Map<String, bool> sortByFilters,
    OnomatopoeiaProvider provider,
    AppLocalizations l10n,
  ) {
    // Apply difficulty filter
    List<int> selectedDifficulties = [];
    if (difficultyFilters[l10n.beginnerLevel] == true) {
      selectedDifficulties.addAll([1, 2]);
    }
    if (difficultyFilters[l10n.intermediateLevel] == true) {
      selectedDifficulties.add(3);
    }
    if (difficultyFilters[l10n.advancedLevel] == true) {
      selectedDifficulties.addAll([4, 5]);
    }

    // Apply sound type filter
    List<String> selectedSoundTypes = [];
    if (soundTypeFilters[l10n.giongo] == true) {
      selectedSoundTypes.add('giongo');
    }
    if (soundTypeFilters[l10n.gitaigo] == true) {
      selectedSoundTypes.add('gitaigo');
    }

    // Apply sort
    String sortType = 'default';
    if (sortByFilters[l10n.popularityDesc] == true) {
      sortType = 'popularity_desc';
    } else if (sortByFilters[l10n.newest] == true) {
      sortType = 'date_desc';
    } else if (sortByFilters[l10n.alphabetical] == true) {
      sortType = 'japanese_asc';
    }

    // Apply filters to provider
    provider.applyFilters(
      difficulties:
          difficultyFilters[l10n.allLevels] == true ? [] : selectedDifficulties,
      soundTypes:
          soundTypeFilters[l10n.allTypes] == true ? [] : selectedSoundTypes,
      sortType: sortType,
    );

    // Show success message
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(l10n.filtersApplied),
        backgroundColor: Theme.of(context).colorScheme.primary,
      ),
    );
  }
}
