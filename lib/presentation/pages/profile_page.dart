import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:onomatopoeia_app/core/themes/app_text_styles.dart';
import 'package:onomatopoeia_app/data/providers/user_provider.dart';
import 'package:onomatopoeia_app/presentation/widgets/common/app_bar_custom.dart';
import 'package:onomatopoeia_app/presentation/pages/edit_profile_page.dart';
import 'package:onomatopoeia_app/presentation/pages/settings_pages/notifications_settings_page.dart';
import 'package:onomatopoeia_app/presentation/pages/settings_pages/language_settings_page.dart';
import 'package:onomatopoeia_app/presentation/pages/settings_pages/theme_settings_page.dart';
import 'package:onomatopoeia_app/app.dart';
import 'package:onomatopoeia_app/services/navigation_service.dart';

import 'package:onomatopoeia_app/l10n/app_localizations.dart';
import '../../core/themes/app_colors.dart';

class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      appBar: AppBarCustom(
        title: l10n.profile,
        showBackButton: false,
      ),
      body: Consumer<UserProvider>(
        builder: (context, userProvider, child) {
          return _buildProfileContent(context, userProvider);
        },
      ),
    );
  }

  Widget _buildProfileContent(BuildContext context, UserProvider userProvider) {
    return SingleChildScrollView(
      child: Column(
        children: [
          // Profile Header
          _buildProfileHeader(context, userProvider),

          // Stats Section
          _buildStatsSection(context, userProvider),

          // Settings Section
          _buildSettingsSection(context, userProvider),

          // About Section
          _buildAboutSection(context),

          const SizedBox(height: 32),
        ],
      ),
    );
  }

  Widget _buildProfileHeader(BuildContext context, UserProvider userProvider) {
    const doraemonLightBlue = AppColors.doraemonLightBlue;
    const doraemonBlue = AppColors.doraemonBlue;
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;
    final l10n = AppLocalizations.of(context)!;

    final Color startColor = isDarkMode
        ? Color.alphaBlend(doraemonLightBlue.withAlpha(204), Colors.transparent)
        : doraemonLightBlue;

    final Color endColor = isDarkMode
        ? Color.alphaBlend(doraemonBlue.withAlpha(153), Colors.transparent)
        : Color.alphaBlend(Colors.white.withAlpha(51), doraemonBlue);

    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [startColor, endColor],
        ),
      ),
      child: Column(
        children: [
          Stack(
            children: [
              CircleAvatar(
                radius: 50,
                backgroundColor: Colors.white,
                child: Text(
                  userProvider.username.isNotEmpty 
                      ? userProvider.username.substring(0, 1).toUpperCase() 
                      : 'L',
                  style: AppTextStyles.headlineLarge.copyWith(
                    color: doraemonLightBlue,
                    fontSize: 32,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              Positioned(
                bottom: 0,
                right: 0,
                child: Container(
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    color: Colors.amber,
                    shape: BoxShape.circle,
                    border: Border.all(color: Colors.white, width: 2),
                  ),
                  child: Text(
                    'Lv${userProvider.userLevel}',
                    style: const TextStyle(
                      color: Colors.black,
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),

          Text(
            userProvider.username,
            style: AppTextStyles.headlineMedium.copyWith(
              color: Colors.white,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 4),

          Text(
            userProvider.email,
            style: AppTextStyles.bodyMedium.copyWith(
              color: Colors.white.withAlpha(204),
            ),
          ),
          const SizedBox(height: 12),

          // Level and Progress
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              color: Colors.white.withAlpha(25),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      '${l10n.level} ${userProvider.userLevel}',
                      style: AppTextStyles.bodySmall.copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      '${userProvider.experience} / ${userProvider.userLevel * 1000} XP',
                      style: AppTextStyles.caption.copyWith(
                        color: Colors.white.withAlpha(180),
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                ClipRRect(
                  borderRadius: BorderRadius.circular(4),
                  child: LinearProgressIndicator(
                    value: userProvider.levelProgress,
                    backgroundColor: Colors.white.withAlpha(51),
                    color: Colors.amber,
                    minHeight: 8,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),

          OutlinedButton(
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const EditProfilePage(),
                ),
              );
            },
            style: OutlinedButton.styleFrom(
              foregroundColor: Colors.white,
              side: const BorderSide(color: Colors.white, width: 1.5),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(24),
              ),
              padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 12),
            ),
            child: Text(l10n.editProfile, style: const TextStyle(fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }

  Widget _buildStatsSection(BuildContext context, UserProvider userProvider) {
    final stats = userProvider.getUserStats();
    final l10n = AppLocalizations.of(context)!;

    return Container(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(left: 4, bottom: 16),
            child: Text(
              l10n.learningStatistics,
              style: AppTextStyles.headlineSmall.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
          ),

          GridView.count(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            crossAxisCount: 2,
            crossAxisSpacing: 12,
            mainAxisSpacing: 12,
            childAspectRatio: 1.8,
            children: [
              _buildStatCard(context, l10n.level, '${stats['level']}', Icons.stars_rounded, Colors.amber),
              _buildStatCard(context, l10n.mastered, '${stats['learnedWords']}', Icons.auto_stories_rounded, Colors.blue),
              _buildStatCard(context, l10n.favorites, '${stats['favorites']}', Icons.favorite_rounded, Colors.red),
              _buildStatCard(context, l10n.streak, '${stats['streak']} ${l10n.days}', Icons.local_fire_department_rounded, Colors.orange),
            ],
          ),

          const SizedBox(height: 20),

          Card(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
            elevation: 2,
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        l10n.totalMastery,
                        style: AppTextStyles.bodyLarge.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                        decoration: BoxDecoration(
                          color: _getMasteryColor(stats['mastery']).withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(color: _getMasteryColor(stats['mastery']).withValues(alpha: 0.3)),
                        ),
                        child: Text(
                          '${(stats['mastery']).toStringAsFixed(1)}%',
                          style: AppTextStyles.caption.copyWith(
                            color: _getMasteryColor(stats['mastery']),
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(10),
                    child: LinearProgressIndicator(
                      value: stats['mastery'] / 100,
                      backgroundColor: Colors.grey.shade100,
                      color: _getMasteryColor(stats['mastery']),
                      minHeight: 12,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatCard(BuildContext context, String title, String value, IconData icon, Color color) {
    return Card(
      elevation: 1,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Colors.white, color.withValues(alpha: 0.03)],
          ),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, size: 18, color: color),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      value,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                  ),
                  Text(
                    title,
                    style: TextStyle(
                      color: Colors.grey.shade600,
                      fontSize: 10,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Color _getMasteryColor(dynamic mastery) {
    final value = mastery is num ? mastery.toDouble() : 0.0;
    if (value < 30) return Colors.red;
    if (value < 60) return Colors.orange;
    if (value < 90) return Colors.blue;
    return Colors.green;
  }

  Widget _buildSettingsSection(BuildContext context, UserProvider userProvider) {
    final l10n = AppLocalizations.of(context)!;
    return Container(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(left: 4, bottom: 16),
            child: Text(
              l10n.appSettings,
              style: AppTextStyles.headlineSmall.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          Card(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
            elevation: 1,
            child: Column(
              children: [
                _buildSettingItem(
                  context: context,
                  icon: Icons.palette_outlined,
                  title: l10n.themeSettings,
                  onTap: () => Navigator.push(context, MaterialPageRoute(builder: (context) => const ThemeSettingsPage())),
                ),
                const Divider(height: 0, indent: 72),
                _buildSettingItem(
                  context: context,
                  icon: Icons.notifications_none_outlined,
                  title: l10n.notificationSettings,
                  onTap: () => Navigator.push(context, MaterialPageRoute(builder: (context) => const NotificationsSettingsPage())),
                ),
                const Divider(height: 0, indent: 72),
                _buildSettingItem(
                  context: context,
                  icon: Icons.language_outlined,
                  title: l10n.languageSettings,
                  onTap: () => Navigator.push(context, MaterialPageRoute(builder: (context) => const LanguageSettingsPage())),
                ),
                const Divider(height: 0, indent: 72),
                _buildSettingItem(
                  context: context,
                  icon: Icons.favorite_outline,
                  title: l10n.myFavorites,
                  onTap: () {
                    MainNavigationScreen.of(context)?.setIndex(2); 
                  },
                ),
                const Divider(height: 0, indent: 72),
                _buildSettingItemWithSwitch(
                  context: context,
                  icon: Icons.auto_awesome_outlined,
                  title: l10n.autoPlay,
                  value: userProvider.preferences['autoPlay'] ?? false,
                  onChanged: (value) => userProvider.updatePreference('autoPlay', value),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSettingItem({required BuildContext context, required IconData icon, required String title, required VoidCallback onTap}) {
    return ListTile(
      leading: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: AppColors.doraemonBlue.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Icon(icon, color: AppColors.doraemonBlue, size: 22),
      ),
      title: Text(title, style: const TextStyle(fontWeight: FontWeight.w500)),
      trailing: const Icon(Icons.chevron_right_rounded, size: 20),
      onTap: onTap,
    );
  }

  Widget _buildSettingItemWithSwitch({required BuildContext context, required IconData icon, required String title, required bool value, required ValueChanged<bool> onChanged}) {
    return ListTile(
      leading: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: AppColors.doraemonBlue.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Icon(icon, color: AppColors.doraemonBlue, size: 22),
      ),
      title: Text(title, style: const TextStyle(fontWeight: FontWeight.w500)),
      trailing: Switch(
        value: value, 
        onChanged: onChanged,
        activeTrackColor: AppColors.doraemonBlue,
      ),
    );
  }

  Widget _buildAboutSection(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Container(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(left: 4, bottom: 16),
            child: Text(l10n.support, style: AppTextStyles.headlineSmall.copyWith(fontWeight: FontWeight.bold)),
          ),
          Card(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
            elevation: 1,
            child: Column(
              children: [
                _buildAboutItem(context: context, icon: Icons.share_outlined, title: l10n.shareApp, onTap: () => _shareApp(context, l10n)),
                const Divider(height: 0, indent: 72),
                ListTile(
                  leading: Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: AppColors.doraemonBlue.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Icon(Icons.info_outline, color: AppColors.doraemonBlue, size: 22),
                  ),
                  title: Text(l10n.version, style: const TextStyle(fontWeight: FontWeight.w500)),
                  trailing: Text('1.0.0', style: AppTextStyles.bodySmall.copyWith(color: Colors.grey)),
                ),
              ],
            ),
          ),
          const SizedBox(height: 32),
          Center(
            child: TextButton.icon(
              onPressed: () => _showResetDataDialog(context, l10n),
              icon: const Icon(Icons.delete_sweep_outlined, size: 20),
              label: Text(l10n.resetProgress),
              style: TextButton.styleFrom(
                foregroundColor: Theme.of(context).colorScheme.error,
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAboutItem({required BuildContext context, required IconData icon, required String title, required VoidCallback onTap}) {
    return ListTile(
      leading: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: AppColors.doraemonBlue.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Icon(icon, color: AppColors.doraemonBlue, size: 22),
      ),
      title: Text(title, style: const TextStyle(fontWeight: FontWeight.w500)),
      trailing: const Icon(Icons.chevron_right_rounded, size: 20),
      onTap: onTap,
    );
  }

  Future<void> _showResetDataDialog(BuildContext context, AppLocalizations l10n) async {
    final userProvider = Provider.of<UserProvider>(context, listen: false);
    final navigationService = Provider.of<NavigationService>(context, listen: false);

    await navigationService.showConfirmationDialog(
      title: l10n.resetAllData,
      content: l10n.resetDataConfirmation,
      confirmText: l10n.resetEverything,
      cancelText: l10n.cancel,
      onConfirm: () async {
        await userProvider.resetData();
        navigationService.showSnackBar(l10n.allDataReset);
      },
    );
  }

  Future<void> _shareApp(BuildContext context, AppLocalizations l10n) async {
    await Share.share('Check out this Japanese Onomatopoeia learning app! Master sounds like a pro. 🇯🇵', subject: l10n.appTitle);
  }
}
