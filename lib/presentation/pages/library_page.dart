import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:onomatopoeia_app/core/themes/app_text_styles.dart';
import 'package:onomatopoeia_app/data/providers/onomatopoeia_provider.dart';
import 'package:onomatopoeia_app/data/providers/user_provider.dart';
import 'package:onomatopoeia_app/presentation/widgets/common/app_bar_custom.dart';
import 'package:onomatopoeia_app/presentation/widgets/common/loading_indicator.dart';
import 'package:onomatopoeia_app/core/themes/app_colors.dart';
import 'package:onomatopoeia_app/data/models/onomatopoeia_model.dart';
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

    final tabs = [
      l10n.favorites,
      l10n.history,
      l10n.practice,
      l10n.mastered,
    ];

    return Scaffold(
      appBar: AppBarCustom(title: l10n.myLibrary, showBackButton: false),
      body: onomatopoeiaProvider.isLoading
          ? const LoadingIndicator()
          : Column(
              children: [
                _buildUserStatsCard(userProvider),
                Container(
                  decoration: BoxDecoration(
                    color: Theme.of(context).colorScheme.surface,
                    border: Border(bottom: BorderSide(color: Theme.of(context).dividerColor)),
                  ),
                  child: TabBar(
                    controller: _tabController,
                    tabs: tabs.map((tab) => Tab(text: tab)).toList(),
                    labelColor: AppColors.doraemonBlue,
                    indicatorColor: AppColors.doraemonBlue,
                    isScrollable: true,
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

  Widget _buildUserStatsCard(UserProvider userProvider) {
    final l10n = AppLocalizations.of(context)!;
    return Container(
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(colors: [AppColors.doraemonLightBlue, AppColors.doraemonBlue]),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(l10n.learningProgress, style: const TextStyle(color: Colors.white)),
                  Text('${l10n.level} ${userProvider.userLevel}', style: AppTextStyles.headlineMedium.copyWith(color: Colors.white, fontWeight: FontWeight.bold)),
                ],
              ),
              CircleAvatar(
                radius: 30,
                backgroundColor: Colors.white,
                child: Text('${userProvider.totalMastery.round()}%', style: const TextStyle(color: AppColors.doraemonBlue, fontWeight: FontWeight.bold)),
              ),
            ],
          ),
          const SizedBox(height: 16),
          LinearProgressIndicator(
            value: userProvider.totalMastery / 100,
            backgroundColor: Colors.white.withAlpha(50),
            color: Colors.white,
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _buildStatItem(l10n.words, '${userProvider.learnedWords}', Icons.book),
              _buildStatItem(l10n.favorites, '${userProvider.favoriteCount}', Icons.favorite),
              _buildStatItem(l10n.streak, '${userProvider.streakDays}', Icons.local_fire_department),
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
        Text(value, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        Text(label, style: TextStyle(color: Colors.white.withAlpha(200), fontSize: 12)),
      ],
    );
  }

  Widget _buildFavoritesTab(OnomatopoeiaProvider provider) {
    final favorites = provider.getFavorites();
    final l10n = AppLocalizations.of(context)!;
    if (favorites.isEmpty) return _buildEmptyState(l10n.noFavorites, Icons.favorite_border);
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: favorites.length,
      itemBuilder: (context, index) => _buildLibraryItem(favorites[index], provider),
    );
  }

  Widget _buildHistoryTab(OnomatopoeiaProvider provider) {
    final history = provider.onomatopoeiaList.where((item) => item.viewCount > 0).toList()..sort((a, b) => b.viewCount.compareTo(a.viewCount));
    final l10n = AppLocalizations.of(context)!;
    if (history.isEmpty) return _buildEmptyState(l10n.noHistory, Icons.history);
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: history.length,
      itemBuilder: (context, index) => _buildLibraryItem(history[index], provider),
    );
  }

  Widget _buildPracticeTab(OnomatopoeiaProvider provider) {
    final practice = provider.getPracticeHistory();
    final l10n = AppLocalizations.of(context)!;
    if (practice.isEmpty) return _buildEmptyState(l10n.noPractice, Icons.school);
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: practice.length,
      itemBuilder: (context, index) => _buildLibraryItem(practice[index], provider),
    );
  }

  Widget _buildMasteredTab(OnomatopoeiaProvider provider) {
    final mastered = provider.getMasteredWords();
    final l10n = AppLocalizations.of(context)!;
    if (mastered.isEmpty) return _buildEmptyState(l10n.noMastered, Icons.emoji_events);
    return GridView.builder(
      padding: const EdgeInsets.all(16),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 2, crossAxisSpacing: 16, mainAxisSpacing: 16),
      itemCount: mastered.length,
      itemBuilder: (context, index) => _buildMasteredCard(mastered[index]),
    );
  }

  Widget _buildLibraryItem(Onomatopoeia item, OnomatopoeiaProvider provider) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        title: Text(item.japanese, style: const TextStyle(fontWeight: FontWeight.bold)),
        subtitle: Text(item.meaning),
        trailing: const Icon(Icons.chevron_right),
        onTap: () => Navigator.push(context, MaterialPageRoute(builder: (context) => OnomatopoeiaDetailsPage(onomatopoeia: item))),
      ),
    );
  }

  Widget _buildMasteredCard(Onomatopoeia item) {
    return Card(
      color: Colors.green.withAlpha(20),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.check_circle, color: Colors.green),
          Text(item.japanese, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
          Text(item.meaning, textAlign: TextAlign.center, maxLines: 1),
        ],
      ),
    );
  }

  Widget _buildEmptyState(String message, IconData icon) {
    return Center(child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [Icon(icon, size: 64, color: Colors.grey), Text(message)]));
  }
}
