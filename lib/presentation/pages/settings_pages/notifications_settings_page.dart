import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:onomatopoeia_app/core/themes/app_text_styles.dart';
import 'package:onomatopoeia_app/data/providers/user_provider.dart';
import 'package:onomatopoeia_app/presentation/widgets/common/app_bar_custom.dart';

import 'package:onomatopoeia_app/l10n/app_localizations.dart';

class NotificationsSettingsPage extends StatefulWidget {
  const NotificationsSettingsPage({super.key});

  @override
  State<NotificationsSettingsPage> createState() =>
      _NotificationsSettingsPageState();
}

class _NotificationsSettingsPageState extends State<NotificationsSettingsPage> {
  late Map<String, dynamic> _preferences;

  @override
  void initState() {
    super.initState();
    final userProvider = Provider.of<UserProvider>(context, listen: false);
    _preferences = Map.from(userProvider.preferences);
  }

  void _updatePreference(String key, dynamic value) {
    setState(() {
      _preferences[key] = value;
    });
    Provider.of<UserProvider>(context, listen: false)
        .updatePreference(key, value);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      appBar: AppBarCustom(
        title: l10n.notificationSettings,
        showBackButton: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              l10n.pushNotifications,
              style: AppTextStyles.headlineSmall.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              l10n.notificationsDesc,
              style: AppTextStyles.bodyMedium.copyWith(
                color: Colors.grey[600],
              ),
            ),
            const SizedBox(height: 16),
            _buildNotificationSetting(
              title: l10n.dailyReminders,
              subtitle: l10n.dailyRemindersDesc,
              value: _preferences['notifications'] ?? true,
              onChanged: (value) => _updatePreference('notifications', value),
            ),
            const SizedBox(height: 8),
            _buildNotificationSetting(
              title: l10n.progressNotifications,
              subtitle: l10n.progressNotificationsDesc,
              value: _preferences['progressNotifications'] ?? true,
              onChanged: (value) =>
                  _updatePreference('progressNotifications', value),
            ),
            const SizedBox(height: 8),
            _buildNotificationSetting(
              title: l10n.achievementNotifications,
              subtitle: l10n.achievementNotificationsDesc,
              value: _preferences['achievementNotifications'] ?? true,
              onChanged: (value) =>
                  _updatePreference('achievementNotifications', value),
            ),
            const SizedBox(height: 8),
            _buildNotificationSetting(
              title: l10n.updateNotifications,
              subtitle: l10n.updateNotificationsDesc,
              value: _preferences['updateNotifications'] ?? true,
              onChanged: (value) =>
                  _updatePreference('updateNotifications', value),
            ),
            const SizedBox(height: 32),
            Text(
              l10n.notificationSchedule,
              style: AppTextStyles.headlineSmall.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            Card(
              child: ListTile(
                leading: const Icon(Icons.access_time),
                title: Text(l10n.reminderTime),
                subtitle: Text(l10n.setReminderTime),
                trailing: const Icon(Icons.chevron_right),
                onTap: () {
                  _selectReminderTime(context);
                },
              ),
            ),
            const SizedBox(height: 8),
            Card(
              child: ListTile(
                leading: const Icon(Icons.calendar_today),
                title: Text(l10n.daysOfWeek),
                subtitle: Text(l10n.selectDays),
                trailing: const Icon(Icons.chevron_right),
                onTap: () {
                  _selectDaysOfWeek(context, l10n);
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildNotificationSetting({
    required String title,
    required String subtitle,
    required bool value,
    required ValueChanged<bool> onChanged,
  }) {
    return Card(
      child: SwitchListTile(
        title: Text(title, style: AppTextStyles.bodyLarge),
        subtitle: Text(subtitle, style: AppTextStyles.bodySmall),
        value: value,
        onChanged: onChanged,
      ),
    );
  }

  void _selectReminderTime(BuildContext context) async {
    final initialTime = TimeOfDay.now();
    final selectedTime = await showTimePicker(
      context: context,
      initialTime: initialTime,
    );

    if (selectedTime != null) {
      // Save the selected time
      _updatePreference(
        'reminderTime',
        '${selectedTime.hour}:${selectedTime.minute}',
      );
    }
  }

  void _selectDaysOfWeek(BuildContext context, AppLocalizations l10n) {
    showDialog(
      context: context,
      builder: (context) {
        final selectedDays = List<bool>.filled(7, false);
        return AlertDialog(
          title: Text(l10n.selectDays),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _buildDayCheckbox(l10n.monday, 0, selectedDays),
              _buildDayCheckbox(l10n.tuesday, 1, selectedDays),
              _buildDayCheckbox(l10n.wednesday, 2, selectedDays),
              _buildDayCheckbox(l10n.thursday, 3, selectedDays),
              _buildDayCheckbox(l10n.friday, 4, selectedDays),
              _buildDayCheckbox(l10n.saturday, 5, selectedDays),
              _buildDayCheckbox(l10n.sunday, 6, selectedDays),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text(l10n.cancel),
            ),
            ElevatedButton(
              onPressed: () {
                // Save selected days
                final daysList = <String>[];
                for (int i = 0; i < selectedDays.length; i++) {
                  if (selectedDays[i]) {
                    daysList.add(_getDayName(i));
                  }
                }
                _updatePreference('reminderDays', daysList);
                Navigator.pop(context);
              },
              child: Text(l10n.save),
            ),
          ],
        );
      },
    );
  }

  Widget _buildDayCheckbox(String day, int index, List<bool> selectedDays) {
    return CheckboxListTile(
      title: Text(day),
      value: selectedDays[index],
      onChanged: (value) {
        selectedDays[index] = value ?? false;
      },
    );
  }

  String _getDayName(int index) {
    switch (index) {
      case 0:
        return 'Monday';
      case 1:
        return 'Tuesday';
      case 2:
        return 'Wednesday';
      case 3:
        return 'Thursday';
      case 4:
        return 'Friday';
      case 5:
        return 'Saturday';
      case 6:
        return 'Sunday';
      default:
        return '';
    }
  }
}
