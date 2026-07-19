import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:onomatopoeia_app/core/themes/app_colors.dart';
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
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: AppBarCustom(
        title: l10n.categories,
        showBackButton: false,
      ),
      body: _isLoading
          ? const LoadingIndicator()
          : Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: GridView.builder(
                padding: const EdgeInsets.only(top: 20, bottom: 120),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  crossAxisSpacing: 20,
                  mainAxisSpacing: 20,
                  childAspectRatio: 0.85,
                ),
                itemCount: _categories.length,
                itemBuilder: (context, index) {
                  final cat = _categories[index];
                  final count = provider.onomatopoeiaList.where((item) => item.category == cat.name).length;
                  return _buildBubblyCategoryCard(cat, count, l10n, isDark);
                },
              ),
            ),
    );
  }

  Widget _buildBubblyCategoryCard(CategoryModel category, int count, AppLocalizations l10n, bool isDark) {
    return GestureDetector(
      onTap: () => Navigator.push(context, MaterialPageRoute(builder: (context) => CategoryDetailPage(categoryName: category.name, categoryColor: category.color))),
      child: Container(
        decoration: BoxDecoration(
          color: isDark ? const Color(0xFF1E1E1E) : Colors.white.withValues(alpha: 0.95),
          borderRadius: BorderRadius.circular(40),
          border: Border.all(color: category.color.withValues(alpha: 0.5), width: 4),
          boxShadow: [
            BoxShadow(
              color: category.color.withValues(alpha: isDark ? 0.2 : 0.15),
              blurRadius: 15,
              offset: const Offset(0, 10),
            ),
          ],
        ),
        child: Stack(
          alignment: Alignment.center,
          children: [
            Positioned(
              right: -10, top: -10,
              child: Container(
                width: 50, height: 50,
                decoration: BoxDecoration(color: category.color.withValues(alpha: 0.1), shape: BoxShape.circle),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(color: category.color.withValues(alpha: 0.15), shape: BoxShape.circle),
                    child: Icon(category.icon, size: 36, color: category.color),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    CategoryHelper.getLocalizedCategoryName(category.name, l10n),
                    style: TextStyle(
                      fontWeight: FontWeight.w900, 
                      color: isDark ? Colors.white : AppColors.textBlack, 
                      fontSize: 16
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 4),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 2),
                    decoration: BoxDecoration(color: category.color.withValues(alpha: 0.2), borderRadius: BorderRadius.circular(10)),
                    child: Text(
                      '$count ${l10n.words}',
                      style: TextStyle(color: isDark ? Colors.white : category.color, fontWeight: FontWeight.w900, fontSize: 11),
                    ),
                  ),
                ],
              ),
            ),
          ],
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
