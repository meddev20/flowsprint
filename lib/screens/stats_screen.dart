import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../providers/settings_provider.dart';
import '../models/models.dart';

final sessionHistoryProvider = FutureProvider<List<FocusSession>>((ref) {
  final storage = ref.watch(storageServiceProvider);
  return storage.getSessions();
});

class StatsScreen extends ConsumerWidget {
  const StatsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final historyAsync = ref.watch(sessionHistoryProvider);
    final color = Theme.of(context).colorScheme.primary;

    return Scaffold(
      appBar: AppBar(title: const Text('Statistics')),
      body: historyAsync.when(
        data: (sessions) {
          if (sessions.isEmpty) {
            return const Center(child: Text('No focus sessions recorded yet.'));
          }

          final today = DateTime.now();
          final todaySessions = sessions.where((s) => 
            s.timestamp.year == today.year && 
            s.timestamp.month == today.month && 
            s.timestamp.day == today.day &&
            s.type == SessionType.focus
          ).toList();

          final totalFocusSeconds = todaySessions.fold(0, (sum, s) => sum + s.durationSeconds);
          final focusMinutes = totalFocusSeconds ~/ 60;

          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    children: [
                      Text(
                        'Today',
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        '$focusMinutes',
                        style: Theme.of(context).textTheme.displayLarge?.copyWith(
                              color: color,
                              fontWeight: FontWeight.bold,
                            ),
                      ),
                      const Text('Minutes Focused'),
                      const SizedBox(height: 24),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceAround,
                        children: [
                          _StatItem(
                            label: 'Sessions',
                            value: todaySessions.length.toString(),
                          ),
                          _StatItem(
                            label: 'Goal',
                            value: '8', // Mock goal
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 24),
              Text(
                'Recent History',
                style: Theme.of(context).textTheme.titleSmall,
              ),
              const SizedBox(height: 8),
              ...sessions.take(10).map((s) => ListTile(
                    leading: Icon(
                      s.type == SessionType.focus ? Icons.timer : Icons.coffee,
                      color: s.type == SessionType.focus ? color : Colors.green,
                    ),
                    title: Text(s.type == SessionType.focus ? 'Focus Session' : 'Break'),
                    subtitle: Text(DateFormat('MMM d, h:mm a').format(s.timestamp)),
                    trailing: Text('${s.durationSeconds ~/ 60}m'),
                  )),
            ],
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, stack) => Center(child: Text('Error: $err')),
      ),
    );
  }
}

class _StatItem extends StatelessWidget {
  final String label;
  final String value;

  const _StatItem({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          value,
          style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.bold,
              ),
        ),
        Text(
          label,
          style: Theme.of(context).textTheme.bodySmall,
        ),
      ],
    );
  }
}
