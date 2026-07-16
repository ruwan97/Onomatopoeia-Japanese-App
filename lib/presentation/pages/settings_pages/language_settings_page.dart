import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:onomatopoeia_app/core/themes/app_text_styles.dart';
import 'package:onomatopoeia_app/data/providers/user_provider.dart';
import 'package:onomatopoeia_app/presentation/widgets/common/app_bar_custom.dart';
import 'package:onomatopoeia_app/core/themes/app_colors.dart';
import 'package:onomatopoeia_app/l10n/app_localizations.dart';

class LanguageSettingsPage extends StatefulWidget {
  const LanguageSettingsPage({super.key});

  @override
  State<LanguageSettingsPage> createState() => _LanguageSettingsPageState();
}

class _LanguageSettingsPageState extends State<LanguageSettingsPage> {
  String? _selectedLanguage;

  @override
  void initState() {
    super.initState();
    final userProvider = Provider.of<UserProvider>(context, listen: false);
    _selectedLanguage = userProvider.preferences['language'] ?? 'system';
  }

  final List<Map<String, String>> languages = [
    {'code': 'system', 'name': 'System Default', 'native': 'Follow device settings'},
    {'code': 'en', 'name': 'English', 'native': 'English'},
    {'code': 'ja', 'name': 'Japanese', 'native': '日本語'},
  ];

  void _selectLanguage(String languageCode, AppLocalizations l10n) {
    setState(() {
      _selectedLanguage = languageCode;
    });
    Provider.of<UserProvider>(context, listen: false)
        .updatePreference('language', languageCode);
        
    final langName = languageCode == 'system' 
        ? l10n.systemDefault 
        : (languageCode == 'en' ? l10n.english : l10n.japanese);

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(l10n.languageUpdated(langName)),
        duration: const Duration(seconds: 1),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    const doraemonBlue = AppColors.doraemonBlue;
    final l10n = AppLocalizations.of(context)!;

    final List<Map<String, String>> localizedLanguages = [
      {'code': 'system', 'name': l10n.systemDefault, 'native': l10n.followDeviceSettings},
      {'code': 'en', 'name': l10n.english, 'native': 'English'},
      {'code': 'ja', 'name': l10n.japanese, 'native': '日本語'},
    ];

    return Scaffold(
      appBar: AppBarCustom(
        title: l10n.languageSettings,
        showBackButton: true,
      ),
      body: ListView.builder(
        padding: const EdgeInsets.symmetric(vertical: 16),
        itemCount: localizedLanguages.length,
        itemBuilder: (context, index) {
          final language = localizedLanguages[index];
          final isSelected = _selectedLanguage == language['code'];

          return Card(
            margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            elevation: isSelected ? 4 : 1,
            child: ListTile(
              contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
              leading: Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: isSelected ? doraemonBlue : doraemonBlue.withValues(alpha: 0.1),
                  shape: BoxShape.circle,
                ),
                child: Center(
                  child: Text(
                    language['code'] == 'system' ? '🌐' : language['code']!.toUpperCase(),
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: isSelected ? Colors.white : doraemonBlue,
                    ),
                  ),
                ),
              ),
              title: Text(
                language['name']!,
                style: AppTextStyles.bodyLarge.copyWith(
                  fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                ),
              ),
              subtitle: Text(language['native']!),
              trailing: isSelected
                  ? const Icon(Icons.check_circle, color: doraemonBlue, size: 28)
                  : const Icon(Icons.circle_outlined, color: Colors.grey),
              onTap: () => _selectLanguage(language['code']!, l10n),
            ),
          );
        },
      ),
    );
  }
}
