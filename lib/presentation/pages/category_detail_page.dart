import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:onomatopoeia_app/core/themes/app_colors.dart';
import 'package:onomatopoeia_app/data/providers/onomatopoeia_provider.dart';
import 'package:onomatopoeia_app/presentation/widgets/common/app_bar_custom.dart';
import 'package:onomatopoeia_app/presentation/widgets/onomatopoeia/onomatopoeia_card.dart';
import 'package:onomatopoeia_app/presentation/widgets/common/cute_wallpaper_wrapper.dart';
import 'package:onomatopoeia_app/core/utils/helpers/category_helper.dart';
import '../../data/models/onomatopoeia_model.dart';
import 'onomatopoeia_details_page.dart';
import 'package:onomatopoeia_app/l10n/app_localizations.dart';

class CategoryDetailPage extends StatefulWidget {
  final String categoryName;
  final Color categoryColor;

  const CategoryDetailPage({
    super.key,
    required this.categoryName,
    required this.categoryColor,
  });

  @override
  State<CategoryDetailPage> createState() => _CategoryDetailPageState();
}

class _CategoryDetailPageState extends State<CategoryDetailPage> {
  String _sortBy = 'default';
  String _searchQuery = '';

  List<Onomatopoeia> _getFilteredAndSortedItems(List<Onomatopoeia> items) {
    List<Onomatopoeia> result = items.where((item) =>
      item.japanese.toLowerCase().contains(_searchQuery.toLowerCase()) ||
      item.romaji.toLowerCase().contains(_searchQuery.toLowerCase()) ||
      item.meaning.toLowerCase().contains(_searchQuery.toLowerCase())
    ).toList();

    switch (_sortBy) {
      case 'japanese_asc': result.sort((a, b) => a.japanese.compareTo(b.japanese)); break;
      case 'difficulty_asc': result.sort((a, b) => a.difficulty.compareTo(b.difficulty)); break;
      case 'difficulty_desc': result.sort((a, b) => b.difficulty.compareTo(a.difficulty)); break;
      case 'popularity_desc': result.sort((a, b) => b.viewCount.compareTo(a.viewCount)); break;
    }
    return result;
  }

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<OnomatopoeiaProvider>(context);
    final l10n = AppLocalizations.of(context)!;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    
    final categoryItems = provider.onomatopoeiaList.where((item) => item.category == widget.categoryName).toList();
    final filteredItems = _getFilteredAndSortedItems(categoryItems);

    return Scaffold(
      backgroundColor: isDark ? const Color(0xFF121212) : AppColors.bgSoftBlue,
      appBar: AppBarCustom(
        title: CategoryHelper.getLocalizedCategoryName(widget.categoryName, l10n),
        showBackButton: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.search_rounded), 
            onPressed: () => _showSearchDialog(l10n),
            color: isDark ? Colors.white : AppColors.textDark,
          ),
        ],
      ),
      body: CuteWallpaperWrapper(
        child: Column(
          children: [
            // --- Cute Header Card ---
            Container(
              width: double.infinity,
              margin: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [widget.categoryColor, widget.categoryColor.withValues(alpha: 0.8)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(40),
                boxShadow: [
                  BoxShadow(
                    color: widget.categoryColor.withValues(alpha: 0.3), 
                    blurRadius: 20, 
                    offset: const Offset(0, 10)
                  )
                ],
              ),
              child: Column(
                children: [
                  Text(
                    CategoryHelper.getLocalizedCategoryName(widget.categoryName, l10n),
                    style: const TextStyle(color: Colors.white, fontSize: 32, fontWeight: FontWeight.w900),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${categoryItems.length} ${l10n.words}',
                    style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                ],
              ),
            ),

            if (_searchQuery.isNotEmpty)
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 0, 24, 16),
                child: Row(
                  children: [
                    Text(
                      '${l10n.results}: ${filteredItems.length}', 
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: isDark ? Colors.white70 : AppColors.textMedium
                      )
                    ),
                    const Spacer(),
                    ActionChip(
                      label: Text(_searchQuery),
                      onPressed: () => setState(() => _searchQuery = ''),
                      avatar: const Icon(Icons.close, size: 16),
                      backgroundColor: AppColors.candyPink.withValues(alpha: 0.2),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                    ),
                  ],
                ),
              ),

            Expanded(
              child: filteredItems.isEmpty
                  ? Center(
                      child: Opacity(
                        opacity: 0.3, 
                        child: Image.asset('assets/images/doraemon/doraemon.png', width: 120)
                      )
                    )
                  : ListView.builder(
                      padding: const EdgeInsets.fromLTRB(24, 0, 24, 100),
                      itemCount: filteredItems.length,
                      itemBuilder: (context, index) => OnomatopoeiaCard(onomatopoeia: filteredItems[index]),
                    ),
            ),
          ],
        ),
      ),
    );
  }

  void _showSearchDialog(AppLocalizations l10n) {
    showDialog(
      context: context,
      builder: (context) {
        String temp = _searchQuery;
        return AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(35)),
          title: Text(l10n.searchInCategory, style: const TextStyle(fontWeight: FontWeight.w900)),
          content: TextField(
            autofocus: true,
            decoration: InputDecoration(
              hintText: l10n.enterSearchTerms, 
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(20)),
              filled: true,
              fillColor: Colors.grey.shade50,
            ),
            onChanged: (v) => temp = v,
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context), child: Text(l10n.cancel)),
            ElevatedButton(
              onPressed: () { setState(() => _searchQuery = temp); Navigator.pop(context); }, 
              child: Text(l10n.search)
            ),
          ],
        );
      },
    );
  }
}
