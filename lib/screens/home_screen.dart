import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/timer_provider.dart';
import '../providers/task_provider.dart';
import '../providers/settings_provider.dart';
import '../widgets/widgets.dart';
import '../models/models.dart';
import 'dart:math' as math;

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final timerState = ref.watch(timerProvider);
    final selectedTask = ref.watch(selectedTaskProvider);
    final settings = ref.watch(settingsProvider);
    final color = Theme.of(context).colorScheme.primary;

    // Trigger note dialog when a focus session completes
    if (timerState.lastCompletedSessionId != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _showNotePrompt(context, ref));
    }

    if (timerState.isDeepFocus && timerState.isRunning) {
      return _buildDeepFocusUI(context, ref, timerState, color);
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('FocusFlow Pro'),
        actions: [
          IconButton(
            icon: Icon(timerState.isDeepFocus ? Icons.visibility_off : Icons.visibility),
            onPressed: () => ref.read(timerProvider.notifier).toggleDeepFocus(!timerState.isDeepFocus),
            tooltip: 'Deep Focus Mode',
          ),
        ],
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 40),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _buildGoalProgress(context, timerState, settings, color),
              const SizedBox(height: 40),
              if (selectedTask != null) _buildSelectedTaskChip(context, selectedTask, color),
              const SizedBox(height: 40),
              CircularTimer(
                progress: timerState.timeLeft / (settings.focusDuration * 60),
                time: _formatTime(timerState.timeLeft),
                label: _getLabel(timerState.currentType),
                color: color,
              ),
              const SizedBox(height: 40),
              _buildTagSelector(context, ref, timerState, color),
              const SizedBox(height: 40),
              _buildControls(ref, timerState, color),
              if (timerState.currentType != SessionType.focus) _buildBreakSuggestion(context),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildGoalProgress(BuildContext context, TimerState state, AppSettings settings, Color color) {
    final progress = math.min(1.0, state.completedFocusSessionsToday / settings.dailyGoalSessions);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 40),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('Daily Goal', style: TextStyle(fontWeight: FontWeight.bold)),
              Text('${state.completedFocusSessionsToday}/${settings.dailyGoalSessions}'),
            ],
          ),
          const SizedBox(height: 8),
          LinearProgressIndicator(
            value: progress,
            borderRadius: BorderRadius.circular(10),
            minHeight: 8,
          ),
          if (progress >= 1.0)
            const Padding(
              padding: EdgeInsets.only(top: 8),
              child: Text('🎉 Goal Reached!', style: TextStyle(color: Colors.green, fontWeight: FontWeight.bold, fontSize: 12)),
            ),
        ],
      ),
    );
  }

  Widget _buildSelectedTaskChip(BuildContext context, Task task, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(color: color.withOpacity(0.1), borderRadius: BorderRadius.circular(20)),
      child: Text(task.title, style: TextStyle(color: color, fontWeight: FontWeight.bold)),
    );
  }

  Widget _buildTagSelector(BuildContext context, WidgetRef ref, TimerState state, Color color) {
    final tags = ['Work', 'Study', 'Coding', 'Reading'];
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Wrap(
        spacing: 8,
        children: tags.map((t) => FilterChip(
          label: Text(t, style: const TextStyle(fontSize: 10)),
          selected: state.currentTag == t,
          onSelected: (selected) => ref.read(timerProvider.notifier).setTag(selected ? t : null),
          selectedColor: color.withOpacity(0.2),
          checkmarkColor: color,
        )).toList(),
      ),
    );
  }

  Widget _buildControls(WidgetRef ref, TimerState state, Color color) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        ActionButton(icon: Icons.refresh, onPressed: () => ref.read(timerProvider.notifier).resetTimer()),
        const SizedBox(width: 24),
        ActionButton(
          isLarge: true,
          icon: state.isRunning ? Icons.pause : Icons.play_arrow,
          onPressed: () => state.isRunning 
              ? ref.read(timerProvider.notifier).pauseTimer() 
              : ref.read(timerProvider.notifier).startTimer(),
          color: color,
        ),
        const SizedBox(width: 24),
        ActionButton(icon: Icons.skip_next, onPressed: () => {}), // TODO: Skip logic
      ],
    );
  }

  Widget _buildDeepFocusUI(BuildContext context, WidgetRef ref, TimerState state, Color color) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircularTimer(
              progress: state.timeLeft / (25 * 60),
              time: _formatTime(state.timeLeft),
              label: 'DEEP FOCUS',
              color: Colors.white,
            ),
            const SizedBox(height: 100),
            IconButton(
              onPressed: () => ref.read(timerProvider.notifier).toggleDeepFocus(false),
              icon: const Icon(Icons.close, color: Colors.white54),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBreakSuggestion(BuildContext context) {
    final suggestions = ['Stretch your body', 'Drink some water', 'Look away for 20s', 'Take 5 deep breaths'];
    final s = suggestions[math.Random().nextInt(suggestions.length)];
    return Padding(
      padding: const EdgeInsets.only(top: 40),
      child: Text(
        '💡 Tip: $s',
        style: Theme.of(context).textTheme.bodySmall?.copyWith(fontStyle: FontStyle.italic),
      ),
    );
  }

  String _formatTime(int seconds) {
    final mins = (seconds ~/ 60).toString().padLeft(2, '0');
    final secs = (seconds % 60).toString().padLeft(2, '0');
    return '$mins:$secs';
  }

  String _getLabel(SessionType type) {
    switch (type) {
      case SessionType.focus: return 'FOCUS';
      case SessionType.shortBreak: return 'SHORT BREAK';
      case SessionType.longBreak: return 'LONG BREAK';
    }
  }

  void _showNotePrompt(BuildContext context, WidgetRef ref) {
    final controller = TextEditingController();
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        title: const Text('Session Complete!'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Great job focusing. Add a short note about what you worked on:'),
            const SizedBox(height: 16),
            TextField(
              controller: controller,
              maxLines: 3,
              decoration: const InputDecoration(
                hintText: 'Worked on feature X...',
                border: OutlineInputBorder(),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () {
              ref.read(timerProvider.notifier).clearPendingNote();
              Navigator.pop(context);
            },
            child: const Text('Skip'),
          ),
          ElevatedButton(
            onPressed: () {
              ref.read(timerProvider.notifier).updateSessionNote(controller.text);
              Navigator.pop(context);
            },
            child: const Text('Save Note'),
          ),
        ],
      ),
    );
  }
}
