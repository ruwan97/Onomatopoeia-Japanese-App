import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:onomatopoeia_app/core/themes/theme_provider.dart';
import 'package:onomatopoeia_app/core/themes/app_text_styles.dart';
import 'package:onomatopoeia_app/presentation/widgets/common/app_bar_custom.dart';
import 'package:onomatopoeia_app/core/themes/app_colors.dart';

import 'package:onomatopoeia_app/l10n/app_localizations.dart';

class ThemeSettingsPage extends StatelessWidget {
  const ThemeSettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context);
    final l10n = AppLocalizations.of(context)!;

    return Scaffold(
      appBar: AppBarCustom(
        title: l10n.themeSettings,
        showBackButton: true,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _buildThemeOption(
            context,
            title: l10n.systemDefault,
            subtitle: l10n.followDeviceSettings,
            icon: Icons.brightness_auto,
            mode: ThemeMode.system,
            currentMode: themeProvider.themeMode,
            onTap: () => themeProvider.setTheme(ThemeMode.system),
          ),
          const SizedBox(height: 12),
          _buildThemeOption(
            context,
            title: l10n.lightMode,
            subtitle: l10n.classicBrightLook,
            icon: Icons.light_mode,
            mode: ThemeMode.light,
            currentMode: themeProvider.themeMode,
            onTap: () => themeProvider.setTheme(ThemeMode.light),
          ),
          const SizedBox(height: 12),
          _buildThemeOption(
            context,
            title: l10n.darkMode,
            subtitle: l10n.easyOnTheEyes,
            icon: Icons.dark_mode,
            mode: ThemeMode.dark,
            currentMode: themeProvider.themeMode,
            onTap: () => themeProvider.setTheme(ThemeMode.dark),
          ),
        ],
      ),
    );
  }

  Widget _buildThemeOption(
    BuildContext context, {
    required String title,
    required String subtitle,
    required IconData icon,
    required ThemeMode mode,
    required ThemeMode currentMode,
    required VoidCallback onTap,
  }) {
    final isSelected = mode == currentMode;
    final color = isSelected ? AppColors.doraemonBlue : Colors.grey;

    return Card(
      elevation: isSelected ? 4 : 1,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(
          color: isSelected ? AppColors.doraemonBlue : Colors.transparent,
          width: 2,
        ),
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
        leading: Icon(icon, color: color, size: 30),
        title: Text(
          title,
          style: AppTextStyles.bodyLarge.copyWith(
            fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
          ),
        ),
        subtitle: Text(subtitle),
        trailing: isSelected
            ? const Icon(Icons.check_circle, color: AppColors.doraemonBlue)
            : const Icon(Icons.circle_outlined, color: Colors.grey),
        onTap: onTap,
      ),
    );
  }
}
