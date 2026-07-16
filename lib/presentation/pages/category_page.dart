import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:onomatopoeia_app/core/themes/app_text_styles.dart';
import 'package:onomatopoeia_app/data/providers/onomatopoeia_provider.dart';
import 'package:onomatopoeia_app/presentation/widgets/common/app_bar_custom.dart';
import 'package:onomatopoeia_app/presentation/widgets/common/loading_indicator.dart';
import 'package:onomatopoeia_app/presentation/pages/category_detail_page.dart';

import 'package:onomatopoeia_app/l10n/app_localizations.dart';
import 'package:onomatopoeia_app/core/utils/helpers/category_helper.dart';

class CategoryPage extends StatefulWidget {
  const CategoryPage({super.key});

  @override
  State<CategoryPage> createState() => _CategoryPageState();
}

class _CategoryPageState extends State<CategoryPage> {
  List<CategoryModel> _categories = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadCategories();
  }

  Future<void> _loadCategories() async {
    final provider = Provider.of<OnomatopoeiaProvider>(context, listen: false);
    final categoryNames = await provider.getCategories();

    // Remove 'All' from the category page list
    categoryNames.remove('All');

    final descriptions = await provider.getCategoryDescriptions();

    if (mounted) {
      setState(() {
        _categories = categoryNames.map((name) => CategoryModel(
          id: name.toLowerCase(),
          name: name,
          icon: CategoryHelper.getCategoryIcon(name),
          color: CategoryHelper.getCategoryColor(name),
          description: descriptions[name] ?? '',
        )).toList();
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<OnomatopoeiaProvider>(context);
    final l10n = AppLocalizations.of(context)!;

    final Map<String, int> categoryCounts = {};
    for (var category in _categories) {
      categoryCounts[category.name] = provider.onomatopoeiaList
          .where((item) => item.category == category.name)
          .length;
    }

    return Scaffold(
      appBar: AppBarCustom(
        title: l10n.categories,
        showBackButton: false,
      ),
      body: _isLoading
          ? const LoadingIndicator()
          : Padding(
              padding: const EdgeInsets.all(16),
              child: GridView.builder(
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  crossAxisSpacing: 16,
                  mainAxisSpacing: 16,
                  childAspectRatio: 0.85,
                ),
                itemCount: _categories.length,
                itemBuilder: (context, index) {
                  final category = _categories[index];
                  final count = categoryCounts[category.name] ?? 0;
                  return _buildCategoryCard(category, count, l10n);
                },
              ),
            ),
    );
  }

  Widget _buildCategoryCard(CategoryModel category, int count, AppLocalizations l10n) {
    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => CategoryDetailPage(
              categoryName: category.name,
              categoryColor: category.color,
            ),
          ),
        );
      },
      child: Hero(
        tag: 'category_${category.name}',
        child: Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: category.color.withValues(alpha: 0.2),
              width: 2,
            ),
            boxShadow: [
              BoxShadow(
                color: category.color.withValues(alpha: 0.1),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  width: 60,
                  height: 60,
                  decoration: BoxDecoration(
                    color: category.color.withValues(alpha: 0.1),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    category.icon,
                    size: 30,
                    color: category.color,
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  CategoryHelper.getLocalizedCategoryName(category.name, l10n),
                  style: AppTextStyles.bodyLarge.copyWith(
                    fontWeight: FontWeight.bold,
                    color: Colors.black87,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 4),
                Text(
                  '$count ${l10n.words}',
                  style: AppTextStyles.caption.copyWith(
                    color: category.color,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class CategoryModel {
  final String id;
  final String name;
  final IconData icon;
  final Color color;
  final String description;

  CategoryModel({
    required this.id,
    required this.name,
    required this.icon,
    required this.color,
    required this.description,
  });
}
