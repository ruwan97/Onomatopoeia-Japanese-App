import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:onomatopoeia_app/core/themes/app_text_styles.dart';
import 'package:onomatopoeia_app/data/providers/user_provider.dart';
import 'package:onomatopoeia_app/presentation/widgets/common/app_bar_custom.dart';
import 'package:onomatopoeia_app/core/themes/app_colors.dart';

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

  void _selectLanguage(String languageCode) {
    setState(() {
      _selectedLanguage = languageCode;
    });
    Provider.of<UserProvider>(context, listen: false)
        .updatePreference('language', languageCode);
        
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Language preference updated to ${languages.firstWhere((l) => l['code'] == languageCode)['name']}'),
        duration: const Duration(seconds: 1),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    const doraemonBlue = AppColors.doraemonBlue;

    return Scaffold(
      appBar: const AppBarCustom(
        title: 'Language Settings',
        showBackButton: true,
      ),
      body: ListView.builder(
        padding: const EdgeInsets.symmetric(vertical: 16),
        itemCount: languages.length,
        itemBuilder: (context, index) {
          final language = languages[index];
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
                  color: isSelected ? doraemonBlue : doraemonBlue.withOpacity(0.1),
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
              onTap: () => _selectLanguage(language['code']!),
            ),
          );
        },
      ),
    );
  }
}
