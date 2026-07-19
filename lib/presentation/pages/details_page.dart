import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:onomatopoeia_app/core/themes/app_colors.dart';
import 'package:onomatopoeia_app/data/models/onomatopoeia_model.dart';
import 'package:onomatopoeia_app/data/providers/onomatopoeia_provider.dart';
import 'package:onomatopoeia_app/presentation/widgets/common/app_bar_custom.dart';
import 'package:onomatopoeia_app/presentation/widgets/common/loading_indicator.dart';
import 'package:onomatopoeia_app/presentation/widgets/common/cute_wallpaper_wrapper.dart';
import 'package:onomatopoeia_app/presentation/widgets/onomatopoeia/audio_player_widget.dart';
import 'package:onomatopoeia_app/presentation/widgets/onomatopoeia/flip_card_widget.dart';
import 'package:onomatopoeia_app/presentation/widgets/onomatopoeia/onomatopoeia_card.dart';
import 'package:onomatopoeia_app/core/utils/helpers/category_helper.dart';
import 'package:onomatopoeia_app/l10n/app_localizations.dart';

class DetailsPage extends StatefulWidget {
  final String onomatopoeiaId;
  const DetailsPage({super.key, required this.onomatopoeiaId});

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
    final found = provider.onomatopoeiaList.firstWhere((item) => item.id == widget.onomatopoeiaId, orElse: () => provider.onomatopoeiaList.first);
    setState(() { _onomatopoeia = found; _isFavorite = found.isFavorite; _isLoading = false; });
    provider.incrementViewCount(widget.onomatopoeiaId);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    
    if (_isLoading || _onomatopoeia == null) return const Scaffold(body: LoadingIndicator());

    final onomatopoeia = _onomatopoeia!;
    final color = CategoryHelper.getCategoryColor(onomatopoeia.category);

    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: AppBarCustom(
        title: l10n.details,
        showBackButton: true,
        actions: [
          IconButton(
            icon: Icon(_isFavorite ? Icons.favorite_rounded : Icons.favorite_border_rounded, color: AppColors.doraemonRed),
            onPressed: () {
              Provider.of<OnomatopoeiaProvider>(context, listen: false).toggleFavorite(onomatopoeia.id);
              setState(() => _isFavorite = !_isFavorite);
            },
          ),
        ],
      ),
      body: CuteWallpaperWrapper(
        child: Column(
          children: [
            // Cute Header Card
            Container(
              margin: const EdgeInsets.all(24),
              padding: const EdgeInsets.all(32),
              decoration: BoxDecoration(
                color: isDark ? const Color(0xFF1E1E1E) : Colors.white,
                borderRadius: BorderRadius.circular(40),
                border: Border.all(color: color.withValues(alpha: 0.4), width: 4),
                boxShadow: [BoxShadow(color: color.withValues(alpha: 0.15), blurRadius: 20, offset: const Offset(0, 10))],
              ),
              child: Column(
                children: [
                  Text(
                    onomatopoeia.japanese, 
                    style: TextStyle(
                      fontSize: 52, 
                      fontWeight: FontWeight.w900, 
                      color: isDark ? Colors.white : AppColors.textDark
                    )
                  ),
                  Text(
                    onomatopoeia.romaji, 
                    style: TextStyle(
                      fontSize: 20, 
                      color: isDark ? Colors.white70 : color, 
                      fontStyle: FontStyle.italic, 
                      fontWeight: FontWeight.bold
                    )
                  ),
                  const SizedBox(height: 20),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                    decoration: BoxDecoration(
                      color: isDark ? Colors.white.withValues(alpha: 0.05) : AppColors.bgSoftBlue, 
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: isDark ? Colors.white10 : AppColors.doraemonBlue.withValues(alpha: 0.1)),
                    ),
                    child: Text(
                      onomatopoeia.meaning, 
                      style: TextStyle(
                        fontWeight: FontWeight.w900, 
                        fontSize: 20, 
                        color: isDark ? Colors.white : AppColors.textDark
                      ), 
                      textAlign: TextAlign.center
                    ),
                  ),
                  const SizedBox(height: 24),
                  AudioPlayerWidget(soundPath: onomatopoeia.soundPath, color: color),
                ],
              ),
            ),

            TabBar(
              controller: _tabController,
              indicatorColor: AppColors.doraemonBlue,
              labelColor: isDark ? Colors.white : AppColors.textDark,
              unselectedLabelColor: Colors.grey,
              labelStyle: const TextStyle(fontWeight: FontWeight.w900, fontSize: 16),
              tabs: [Tab(text: l10n.details), Tab(text: l10n.usage), Tab(text: l10n.related)],
            ),

            Expanded(
              child: TabBarView(
                controller: _tabController,
                children: [
                  _buildDetailsTab(onomatopoeia, l10n, color, isDark),
                  _buildUsageTab(onomatopoeia, l10n, color, isDark),
                  _buildRelatedTab(onomatopoeia, l10n, color, isDark),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDetailsTab(Onomatopoeia item, AppLocalizations l10n, Color color, bool isDark) {
    return ListView(
      padding: const EdgeInsets.all(24),
      children: [
        _buildCuteInfoCard(Icons.format_quote_rounded, l10n.exampleSentence, item.exampleSentence, color, isDark),
        const SizedBox(height: 16),
        _buildCuteInfoCard(Icons.translate_rounded, l10n.translation, item.exampleTranslation, color, isDark),
      ],
    );
  }

  Widget _buildUsageTab(Onomatopoeia item, AppLocalizations l10n, Color color, bool isDark) {
    return ListView(
      padding: const EdgeInsets.all(24),
      children: [
        FlipCardWidget(
          frontText: item.japanese,
          backText: item.meaning,
          category: CategoryHelper.getLocalizedCategoryName(item.category, l10n),
        ),
      ],
    );
  }

  Widget _buildRelatedTab(Onomatopoeia item, AppLocalizations l10n, Color color, bool isDark) {
    final provider = Provider.of<OnomatopoeiaProvider>(context);
    final related = provider.onomatopoeiaList.where((w) => w.category == item.category && w.id != item.id).take(5).toList();
    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(24, 24, 24, 100),
      itemCount: related.length,
      itemBuilder: (context, i) => OnomatopoeiaCard(onomatopoeia: related[i]),
    );
  }

  Widget _buildCuteInfoCard(IconData icon, String title, String content, Color color, bool isDark) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1E1E1E) : Colors.white.withValues(alpha: 0.9),
        borderRadius: BorderRadius.circular(35),
        border: Border.all(color: color.withValues(alpha: 0.2), width: 2),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: color, size: 24),
              const SizedBox(width: 8),
              Text(title, style: TextStyle(fontWeight: FontWeight.w900, color: color, fontSize: 15)),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            content, 
            style: TextStyle(
              fontSize: 17, 
              fontWeight: FontWeight.w700, 
              height: 1.5, 
              color: isDark ? Colors.white : AppColors.textDark
            )
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }
}
