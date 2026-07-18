import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:share_plus/share_plus.dart';
import 'dart:io';
import 'package:onomatopoeia_app/data/providers/user_provider.dart';
import 'package:onomatopoeia_app/data/providers/onomatopoeia_provider.dart';
import 'package:onomatopoeia_app/presentation/widgets/common/app_bar_custom.dart';
import 'package:onomatopoeia_app/presentation/pages/edit_profile_page.dart';
import 'package:onomatopoeia_app/presentation/pages/settings_pages/notifications_settings_page.dart';
import 'package:onomatopoeia_app/presentation/pages/settings_pages/language_settings_page.dart';
import 'package:onomatopoeia_app/presentation/pages/settings_pages/theme_settings_page.dart';
import 'package:onomatopoeia_app/core/themes/app_colors.dart';
import 'package:onomatopoeia_app/l10n/app_localizations.dart';

class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      backgroundColor: Colors.transparent, 
      appBar: AppBarCustom(title: l10n.profile, showBackButton: false),
      body: Consumer2<UserProvider, OnomatopoeiaProvider>(
        builder: (context, userProvider, onomatopoeiaProvider, child) {
          return SingleChildScrollView(
            padding: const EdgeInsets.only(bottom: 120),
            child: Column(
              children: [
                _buildProfileHeader(context, userProvider),
                _buildStatsSection(context, userProvider, onomatopoeiaProvider),
                _buildSettingsSection(context, userProvider),
                _buildAboutSection(context),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildProfileHeader(BuildContext context, UserProvider userProvider) {
    final l10n = AppLocalizations.of(context)!;
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: AppColors.skyGradient,
        borderRadius: BorderRadius.circular(40),
        boxShadow: [BoxShadow(color: AppColors.doraemonBlue.withValues(alpha: 0.3), blurRadius: 20, offset: const Offset(0, 10))],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(40),
        child: Stack(
          children: [
            Positioned(
              right: -20, bottom: -20,
              child: Opacity(
                opacity: 0.15,
                child: Image.asset('assets/images/doraemon/doraemon.png', width: 120),
              ),
            ),
            
            Padding(
              padding: const EdgeInsets.all(32),
              child: Column(
                children: [
                  Stack(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(4),
                        decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle),
                        child: CircleAvatar(
                          radius: 50,
                          backgroundColor: AppColors.candySky,
                          backgroundImage: userProvider.user?.profileImageUrl != null
                              ? FileImage(File(userProvider.user!.profileImageUrl!))
                              : null,
                          child: userProvider.user?.profileImageUrl == null
                              ? Text(
                                  userProvider.username.isNotEmpty ? userProvider.username[0].toUpperCase() : 'L',
                                  style: const TextStyle(fontSize: 40, fontWeight: FontWeight.w900, color: AppColors.doraemonBlue),
                                )
                              : null,
                        ),
                      ),
                      Positioned(
                        bottom: 0, right: 0,
                        child: Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(color: AppColors.doraemonYellow, shape: BoxShape.circle, border: Border.all(color: Colors.white, width: 3)),
                          child: Text('Lv${userProvider.userLevel}', style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 12, color: AppColors.textDark)),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  Text(userProvider.username, style: const TextStyle(color: Colors.white, fontSize: 28, fontWeight: FontWeight.w900)),
                  Text(userProvider.email, style: TextStyle(color: Colors.white.withValues(alpha: 0.8), fontSize: 14, fontWeight: FontWeight.w500)),
                  const SizedBox(height: 24),
                  
                  Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text('${l10n.level} ${userProvider.userLevel}', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 14)),
                          Text('${userProvider.experience} XP', style: TextStyle(color: Colors.white.withValues(alpha: 0.8), fontSize: 12, fontWeight: FontWeight.bold)),
                        ],
                      ),
                      const SizedBox(height: 8),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(10),
                        child: LinearProgressIndicator(
                          value: userProvider.levelProgress,
                          minHeight: 10,
                          backgroundColor: Colors.white.withValues(alpha: 0.2),
                          valueColor: const AlwaysStoppedAnimation<Color>(Colors.white),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),
                  
                  ElevatedButton(
                    onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (context) => const EditProfilePage())),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.white,
                      foregroundColor: AppColors.doraemonBlue,
                      padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 12),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                    ),
                    child: Text(l10n.editProfile, style: const TextStyle(fontWeight: FontWeight.w900)),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatsSection(BuildContext context, UserProvider userProvider, OnomatopoeiaProvider onomatopoeiaProvider) {
    final l10n = AppLocalizations.of(context)!;
    final stats = userProvider.getUserStats();
    final favoriteCount = onomatopoeiaProvider.getFavorites().length;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(l10n.learningStatistics, style: TextStyle(fontSize: 20, fontWeight: FontWeight.w900, color: Theme.of(context).colorScheme.onSurface)),
          const SizedBox(height: 16),
          GridView.count(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            crossAxisCount: 2,
            crossAxisSpacing: 16,
            mainAxisSpacing: 16,
            childAspectRatio: 1.8, 
            children: [
              _buildCuteStatCard(context, l10n.level, '${stats['level']}', Icons.stars_rounded, AppColors.warning),
              _buildCuteStatCard(context, l10n.words, '${stats['learnedWords']}', Icons.auto_stories_rounded, AppColors.doraemonBlue),
              _buildCuteStatCard(context, l10n.favorites, '$favoriteCount', Icons.favorite_rounded, AppColors.error),
              _buildCuteStatCard(context, l10n.streak, '${stats['streak']}', Icons.local_fire_department_rounded, AppColors.success),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildCuteStatCard(BuildContext context, String title, String value, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(30),
        border: Border.all(color: color.withValues(alpha: 0.2), width: 3),
      ),
      child: Row( 
        children: [
          Icon(icon, color: color, size: 24),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(value, style: TextStyle(fontSize: 18, fontWeight: FontWeight.w900, color: Theme.of(context).colorScheme.onSurface)),
                ),
                Text(
                  title, 
                  style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.6)), 
                  maxLines: 1, 
                  overflow: TextOverflow.ellipsis
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSettingsSection(BuildContext context, UserProvider userProvider) {
    final l10n = AppLocalizations.of(context)!;
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(l10n.appSettings, style: TextStyle(fontSize: 20, fontWeight: FontWeight.w900, color: Theme.of(context).colorScheme.onSurface)),
          const SizedBox(height: 16),
          Container(
            decoration: BoxDecoration(
              color: Theme.of(context).cardColor,
              borderRadius: BorderRadius.circular(35),
              border: Border.all(color: AppColors.doraemonBlue.withValues(alpha: 0.1), width: 2),
            ),
            child: Column(
              children: [
                _buildSettingItem(context, Icons.palette_rounded, l10n.themeSettings, () => Navigator.push(context, MaterialPageRoute(builder: (c) => const ThemeSettingsPage()))),
                _buildSettingItem(context, Icons.language_rounded, l10n.languageSettings, () => Navigator.push(context, MaterialPageRoute(builder: (c) => const LanguageSettingsPage()))),
                _buildSettingItem(context, Icons.notifications_rounded, l10n.notificationSettings, () => Navigator.push(context, MaterialPageRoute(builder: (c) => const NotificationsSettingsPage()))),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSettingItem(BuildContext context, IconData icon, String title, VoidCallback onTap) {
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 4),
      leading: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(color: AppColors.doraemonBlue.withValues(alpha: 0.1), shape: BoxShape.circle),
        child: Icon(icon, color: AppColors.doraemonBlue, size: 20),
      ),
      title: Text(title, style: TextStyle(fontWeight: FontWeight.bold, color: Theme.of(context).colorScheme.onSurface)),
      trailing: const Icon(Icons.arrow_forward_ios_rounded, size: 14),
      onTap: onTap,
    );
  }

  Widget _buildAboutSection(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(l10n.support, style: TextStyle(fontSize: 20, fontWeight: FontWeight.w900, color: Theme.of(context).colorScheme.onSurface)),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(color: Theme.of(context).cardColor, borderRadius: BorderRadius.circular(35)),
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.share_rounded, color: AppColors.doraemonBlue),
                  title: Text(l10n.shareApp, style: TextStyle(fontWeight: FontWeight.bold, color: Theme.of(context).colorScheme.onSurface)),
                  onTap: () => Share.share('Check out this cute Onomatopoeia learning app! 🇯🇵'),
                ),
                ListTile(
                  leading: const Icon(Icons.info_rounded, color: AppColors.doraemonBlue),
                  title: Text(l10n.version, style: TextStyle(fontWeight: FontWeight.bold, color: Theme.of(context).colorScheme.onSurface)),
                  trailing: const Text('1.0.0', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.grey)),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
