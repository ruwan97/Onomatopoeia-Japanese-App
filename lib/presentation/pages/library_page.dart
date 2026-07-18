import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:onomatopoeia_app/data/providers/onomatopoeia_provider.dart';
import 'package:onomatopoeia_app/data/providers/user_provider.dart';
import 'package:onomatopoeia_app/presentation/widgets/common/app_bar_custom.dart';
import 'package:onomatopoeia_app/presentation/widgets/common/loading_indicator.dart';
import 'package:onomatopoeia_app/core/themes/app_colors.dart';
import 'package:onomatopoeia_app/data/models/onomatopoeia_model.dart';
import 'package:onomatopoeia_app/core/utils/helpers/category_helper.dart';
import 'package:onomatopoeia_app/l10n/app_localizations.dart';
import 'onomatopoeia_details_page.dart';

class LibraryPage extends StatefulWidget {
  const LibraryPage({super.key});

  @override
  State<LibraryPage> createState() => _LibraryPageState();
}

class _LibraryPageState extends State<LibraryPage> with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final onomatopoeiaProvider = Provider.of<OnomatopoeiaProvider>(context);
    final userProvider = Provider.of<UserProvider>(context);
    final l10n = AppLocalizations.of(context)!;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final tabs = [
      l10n.favorites,
      l10n.history,
      l10n.practice,
      l10n.mastered,
    ];

    return Scaffold(
      backgroundColor: Colors.transparent, 
      appBar: AppBarCustom(title: l10n.myLibrary, showBackButton: false),
      body: onomatopoeiaProvider.isLoading
          ? const LoadingIndicator()
          : Column(
              children: [
                _buildUserStatsCard(userProvider, onomatopoeiaProvider),
                Container(
                  margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                  decoration: BoxDecoration(
                    color: isDark ? Colors.grey.shade900 : Colors.white.withValues(alpha: 0.9),
                    borderRadius: BorderRadius.circular(25),
                    boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.03), blurRadius: 10)],
                  ),
                  child: TabBar(
                    controller: _tabController,
                    tabs: tabs.map((tab) => Tab(text: tab)).toList(),
                    labelColor: AppColors.doraemonBlue,
                    indicatorColor: AppColors.doraemonBlue,
                    indicatorSize: TabBarIndicatorSize.label,
                    isScrollable: false, 
                    labelPadding: EdgeInsets.zero,
                    labelStyle: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12),
                    unselectedLabelColor: Colors.grey,
                  ),
                ),
                Expanded(
                  child: TabBarView(
                    controller: _tabController,
                    children: [
                      _buildFavoritesTab(onomatopoeiaProvider),
                      _buildHistoryTab(onomatopoeiaProvider),
                      _buildPracticeTab(onomatopoeiaProvider),
                      _buildMasteredTab(onomatopoeiaProvider),
                    ],
                  ),
                ),
              ],
            ),
    );
  }

  Widget _buildUserStatsCard(UserProvider userProvider, OnomatopoeiaProvider onomatopoeiaProvider) {
    final l10n = AppLocalizations.of(context)!;
    final favoriteCount = onomatopoeiaProvider.getFavorites().length; 

    return Container(
      margin: const EdgeInsets.fromLTRB(24, 0, 24, 16),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: AppColors.skyGradient,
        borderRadius: BorderRadius.circular(35),
        boxShadow: [BoxShadow(color: AppColors.doraemonBlue.withValues(alpha: 0.2), blurRadius: 15, offset: const Offset(0, 5))],
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(l10n.learningProgress, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 12)),
                  Text('${l10n.level} ${userProvider.userLevel}', style: const TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.w900)),
                ],
              ),
              Container(
                width: 50, height: 50,
                decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle),
                alignment: Alignment.center,
                child: Text('${userProvider.totalMastery.round()}%', style: const TextStyle(color: AppColors.doraemonBlue, fontWeight: FontWeight.w900, fontSize: 14)),
              ),
            ],
          ),
          const SizedBox(height: 12),
          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: LinearProgressIndicator(
              value: userProvider.totalMastery / 100,
              minHeight: 6,
              backgroundColor: Colors.white.withValues(alpha: 0.2),
              valueColor: const AlwaysStoppedAnimation<Color>(Colors.white),
            ),
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _buildStatItem(l10n.words, '${userProvider.learnedWords}', Icons.auto_stories_rounded),
              _buildStatItem(l10n.favorites, '$favoriteCount', Icons.favorite_rounded),
              _buildStatItem(l10n.streak, '${userProvider.streakDays}', Icons.stars_rounded),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStatItem(String label, String value, IconData icon) {
    return Column(
      children: [
        Icon(icon, color: Colors.white, size: 20),
        const SizedBox(height: 2),
        Text(value, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 16)),
        Text(label, style: TextStyle(color: Colors.white.withValues(alpha: 0.8), fontSize: 10, fontWeight: FontWeight.bold)),
      ],
    );
  }

  Widget _buildFavoritesTab(OnomatopoeiaProvider provider) {
    final favorites = provider.getFavorites();
    final l10n = AppLocalizations.of(context)!;
    if (favorites.isEmpty) return _buildEmptyState(l10n.noFavorites, Icons.favorite_border);
    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 100),
      itemCount: favorites.length,
      itemBuilder: (context, index) => _buildLibraryItem(favorites[index]),
    );
  }

  Widget _buildHistoryTab(OnomatopoeiaProvider provider) {
    final history = provider.onomatopoeiaList.where((item) => item.viewCount > 0).toList()..sort((a, b) => b.viewCount.compareTo(a.viewCount));
    final l10n = AppLocalizations.of(context)!;
    if (history.isEmpty) return _buildEmptyState(l10n.noHistory, Icons.history_rounded);
    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 100),
      itemCount: history.length,
      itemBuilder: (context, index) => _buildLibraryItem(history[index]),
    );
  }

  Widget _buildPracticeTab(OnomatopoeiaProvider provider) {
    final practice = provider.getPracticeHistory();
    final l10n = AppLocalizations.of(context)!;
    if (practice.isEmpty) return _buildEmptyState(l10n.noPractice, Icons.school_rounded);
    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 100),
      itemCount: practice.length,
      itemBuilder: (context, index) => _buildLibraryItem(practice[index]),
    );
  }

  Widget _buildMasteredTab(OnomatopoeiaProvider provider) {
    final mastered = provider.getMasteredWords();
    final l10n = AppLocalizations.of(context)!;
    if (mastered.isEmpty) return _buildEmptyState(l10n.noMastered, Icons.emoji_events_rounded);
    return GridView.builder(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 100),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2, 
        crossAxisSpacing: 16, 
        mainAxisSpacing: 16, 
        childAspectRatio: 0.9, // Improved ratio
      ),
      itemCount: mastered.length,
      itemBuilder: (context, index) => _buildMasteredCard(mastered[index]),
    );
  }

  Widget _buildLibraryItem(Onomatopoeia item) {
    final color = CategoryHelper.getCategoryColor(item.category);
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.9),
        borderRadius: BorderRadius.circular(25),
        border: Border.all(color: color.withValues(alpha: 0.15), width: 2),
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
        leading: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(color: color.withValues(alpha: 0.1), shape: BoxShape.circle),
          child: Icon(CategoryHelper.getCategoryIcon(item.category), color: color, size: 18),
        ),
        title: Text(item.japanese, style: const TextStyle(fontWeight: FontWeight.bold, color: AppColors.textDark, fontSize: 16)),
        subtitle: Text(item.meaning, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 12)),
        trailing: const Icon(Icons.arrow_forward_ios_rounded, size: 12, color: Colors.grey),
        onTap: () => Navigator.push(context, MaterialPageRoute(builder: (context) => OnomatopoeiaDetailsPage(onomatopoeia: item))),
      ),
    );
  }

  Widget _buildMasteredCard(Onomatopoeia item) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.9),
        borderRadius: BorderRadius.circular(30),
        border: Border.all(color: AppColors.success.withValues(alpha: 0.3), width: 3),
        boxShadow: [BoxShadow(color: AppColors.success.withValues(alpha: 0.05), blurRadius: 10)],
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.check_circle_rounded, color: AppColors.success, size: 28),
          const SizedBox(height: 8),
          Text(item.japanese, style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 18, color: AppColors.textDark), textAlign: TextAlign.center),
          const SizedBox(height: 4),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(item.meaning, textAlign: TextAlign.center, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: AppColors.textMedium)),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState(String message, IconData icon) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center, 
        children: [
          Icon(icon, size: 60, color: AppColors.doraemonBlue.withValues(alpha: 0.15)), 
          const SizedBox(height: 12),
          Text(message, style: const TextStyle(fontWeight: FontWeight.bold, color: AppColors.textMedium, fontSize: 14))
        ]
      )
    );
  }
}
