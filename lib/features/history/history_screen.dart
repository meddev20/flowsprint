import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../../providers/settings_provider.dart';
import '../../models/models.dart';

final historyProvider = FutureProvider<List<FocusSession>>((ref) {
  final storage = ref.watch(storageServiceProvider);
  return storage.getSessions();
});

class HistoryScreen extends ConsumerWidget {
  const HistoryScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final historyAsync = ref.watch(historyProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Focus History')),
      body: historyAsync.when(
        data: (sessions) {
          if (sessions.isEmpty) {
            return const Center(child: Text('No history yet. Start focusing!'));
          }

          final grouped = _groupSessionsByDate(sessions);
          final dates = grouped.keys.toList();

          return ListView.builder(
            itemCount: dates.length,
            itemBuilder: (context, index) {
              final date = dates[index];
              final dateSessions = grouped[date]!;
              
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 24, 16, 8),
                    child: Text(
                      _formatHeaderDate(date),
                      style: Theme.of(context).textTheme.titleSmall?.copyWith(
                            color: Theme.of(context).colorScheme.primary,
                            fontWeight: FontWeight.bold,
                          ),
                    ),
                  ),
                  ...dateSessions.map((s) => ListTile(
                        leading: CircleAvatar(
                          backgroundColor: s.type == SessionType.focus 
                              ? Theme.of(context).colorScheme.primaryContainer
                              : Colors.green.withOpacity(0.1),
                          child: Icon(
                            s.type == SessionType.focus ? Icons.timer : Icons.coffee,
                            size: 20,
                            color: s.type == SessionType.focus 
                                ? Theme.of(context).colorScheme.primary
                                : Colors.green,
                          ),
                        ),
                        title: Text(s.taskName ?? 'General Session'),
                        subtitle: Text(DateFormat('h:mm a').format(s.timestamp)),
                        trailing: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Text('${s.durationSeconds ~/ 60}m'),
                            if (s.tag != null)
                              Text(
                                s.tag!,
                                style: Theme.of(context).textTheme.labelSmall,
                              ),
                          ],
                        ),
                        onTap: s.note != null ? () => _showNote(context, s.note!) : null,
                      )),
                ],
              );
            },
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, stack) => Center(child: Text('Error: $err')),
      ),
    );
  }

  Map<DateTime, List<FocusSession>> _groupSessionsByDate(List<FocusSession> sessions) {
    final Map<DateTime, List<FocusSession>> grouped = {};
    for (var s in sessions) {
      final date = DateTime(s.timestamp.year, s.timestamp.month, s.timestamp.day);
      if (grouped[date] == null) grouped[date] = [];
      grouped[date]!.add(s);
    }
    return grouped;
  }

  String _formatHeaderDate(DateTime date) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final yesterday = today.subtract(const Duration(days: 1));

    if (date == today) return 'Today';
    if (date == yesterday) return 'Yesterday';
    return DateFormat('EEEE, MMM d').format(date);
  }

  void _showNote(BuildContext context, String note) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Session Note'),
        content: Text(note),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Close')),
        ],
      ),
    );
  }
}
