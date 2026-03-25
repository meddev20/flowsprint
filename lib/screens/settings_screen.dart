import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/settings_provider.dart';
import '../features/history/history_screen.dart';
import '../services/export_service.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(settingsProvider);
    final notifier = ref.read(settingsProvider.notifier);
    final exportService = ExportService();

    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _buildSectionHeader(context, 'Timer Durations (minutes)'),
          _buildDurationTile(context, 'Focus', settings.focusDuration, (v) => notifier.updateSettings(settings.copyWith(focusDuration: v))),
          _buildDurationTile(context, 'Short Break', settings.shortBreakDuration, (v) => notifier.updateSettings(settings.copyWith(shortBreakDuration: v))),
          _buildDurationTile(context, 'Long Break', settings.longBreakDuration, (v) => notifier.updateSettings(settings.copyWith(longBreakDuration: v))),
          
          const Divider(height: 32),
          _buildSectionHeader(context, 'Daily Goals'),
          ListTile(
            title: const Text('Daily Focus Goal'),
            subtitle: Text('${settings.dailyGoalSessions} focus sessions per day'),
            trailing: DropdownButton<int>(
              value: settings.dailyGoalSessions,
              items: List.generate(10, (i) => i + 1).map((e) => DropdownMenuItem(value: e, child: Text(e.toString()))).toList(),
              onChanged: (v) => v != null ? notifier.updateSettings(settings.copyWith(dailyGoalSessions: v)) : null,
            ),
          ),

          const Divider(height: 32),
          _buildSectionHeader(context, 'Appearance & Sound'),
          SwitchListTile(
            title: const Text('Dark Mode'),
            value: settings.isDarkMode,
            onChanged: (_) => notifier.toggleDarkMode(),
          ),
          SwitchListTile(
            title: const Text('Sound Effects'),
            value: settings.soundEnabled,
            onChanged: (v) => notifier.updateSettings(settings.copyWith(soundEnabled: v)),
          ),

          const Divider(height: 32),
          _buildSectionHeader(context, 'Data Management'),
          ListTile(
            leading: const Icon(Icons.file_download_outlined),
            title: const Text('Export History as CSV'),
            onTap: () async {
              final sessions = await ref.read(historyProvider.future);
              await exportService.exportToCsv(sessions);
            },
          ),
          ListTile(
            leading: const Icon(Icons.code),
            title: const Text('Export History as JSON'),
            onTap: () async {
              final sessions = await ref.read(historyProvider.future);
              await exportService.exportToJson(sessions);
            },
          ),
          
          const SizedBox(height: 40),
          Center(
            child: Text(
              'FocusFlow Pro v2.0',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(color: Colors.grey),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(BuildContext context, String title) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Text(
        title,
        style: Theme.of(context).textTheme.labelLarge?.copyWith(
              color: Theme.of(context).colorScheme.primary,
              fontWeight: FontWeight.bold,
            ),
      ),
    );
  }

  Widget _buildDurationTile(BuildContext context, String label, int value, Function(int) onChanged) {
    return ListTile(
      title: Text(label),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          IconButton(icon: const Icon(Icons.remove), onPressed: () => value > 1 ? onChanged(value - 1) : null),
          Text('$value', style: const TextStyle(fontWeight: FontWeight.bold)),
          IconButton(icon: const Icon(Icons.add), onPressed: () => value < 60 ? onChanged(value + 1) : null),
        ],
      ),
    );
  }
}
