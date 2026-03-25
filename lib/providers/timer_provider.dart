import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/models.dart';
import 'settings_provider.dart';
import 'task_provider.dart';
import '../services/storage_service.dart';

final timerProvider = StateNotifierProvider<TimerNotifier, TimerState>((ref) {
  final settings = ref.watch(settingsProvider);
  final storage = ref.watch(storageServiceProvider);
  return TimerNotifier(settings, storage, ref);
});

class TimerState {
  final int timeLeft;
  final bool isRunning;
  final SessionType currentType;
  final int completedFocusSessionsToday;
  final String? currentTag;
  final bool isDeepFocus;
  final int? lastCompletedSessionId;

  TimerState({
    required this.timeLeft,
    required this.isRunning,
    required this.currentType,
    required this.completedFocusSessionsToday,
    this.currentTag,
    this.isDeepFocus = false,
    this.lastCompletedSessionId,
  });

  TimerState copyWith({
    int? timeLeft,
    bool? isRunning,
    SessionType? currentType,
    int? completedFocusSessionsToday,
    String? currentTag,
    bool? isDeepFocus,
    int? lastCompletedSessionId,
  }) {
    return TimerState(
      timeLeft: timeLeft ?? this.timeLeft,
      isRunning: isRunning ?? this.isRunning,
      currentType: currentType ?? this.currentType,
      completedFocusSessionsToday: completedFocusSessionsToday ?? this.completedFocusSessionsToday,
      currentTag: currentTag ?? this.currentTag,
      isDeepFocus: isDeepFocus ?? this.isDeepFocus,
      lastCompletedSessionId: lastCompletedSessionId ?? this.lastCompletedSessionId,
    );
  }
}

class TimerNotifier extends StateNotifier<TimerState> {
  final AppSettings _settings;
  final StorageService _storage;
  final Ref _ref;
  Timer? _timer;

  TimerNotifier(this._settings, this._storage, this._ref)
      : super(TimerState(
          timeLeft: _settings.focusDuration * 60,
          isRunning: false,
          currentType: SessionType.focus,
          completedFocusSessionsToday: 0,
        )) {
    _loadTodayCount();
  }

  Future<void> _loadTodayCount() async {
    final sessions = await _storage.getSessions();
    final today = DateTime.now();
    final count = sessions.where((s) => 
      s.timestamp.year == today.year && 
      s.timestamp.month == today.month && 
      s.timestamp.day == today.day &&
      s.type == SessionType.focus).length;
    state = state.copyWith(completedFocusSessionsToday: count);
  }

  void startTimer() {
    if (state.isRunning) return;
    state = state.copyWith(isRunning: true);
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (state.timeLeft > 0) {
        state = state.copyWith(timeLeft: state.timeLeft - 1);
      } else {
        _onTimerComplete();
      }
    });
  }

  void pauseTimer() {
    _timer?.cancel();
    state = state.copyWith(isRunning: false);
  }

  void resetTimer() {
    pauseTimer();
    state = state.copyWith(
      timeLeft: _getDurationForType(state.currentType) * 60,
      isRunning: false,
    );
  }

  void setTag(String? tag) {
    state = state.copyWith(currentTag: tag);
  }

  void toggleDeepFocus(bool value) {
    state = state.copyWith(isDeepFocus: value);
  }

  void _onTimerComplete() {
    pauseTimer();
    
    if (state.currentType == SessionType.focus) {
      final selectedTask = _ref.read(selectedTaskProvider);
      
      // We will prompt for notes in the UI, but here we log the base session
      final session = FocusSession(
        taskId: selectedTask?.id,
        taskName: selectedTask?.title,
        durationSeconds: _settings.focusDuration * 60,
        timestamp: DateTime.now(),
        type: SessionType.focus,
        tag: state.currentTag,
      );
      
      _storage.addSession(session).then((id) {
        state = state.copyWith(lastCompletedSessionId: id);
        _loadTodayCount();
        _checkAchievements();
      });
    }

    _switchSession();
  }

  Future<void> updateSessionNote(String note) async {
    if (state.lastCompletedSessionId != null) {
      await _storage.updateSessionNote(state.lastCompletedSessionId!, note);
      state = state.copyWith(lastCompletedSessionId: null); // Clear after update
    }
  }

  Future<void> clearPendingNote() async {
    state = state.copyWith(lastCompletedSessionId: null);
  }

  Future<void> _checkAchievements() async {
    final sessions = await _storage.getSessions();
    final focusSessions = sessions.where((s) => s.type == SessionType.focus).toList();
    
    if (focusSessions.length == 1) {
      _storage.unlockAchievement('first_session');
    }
    if (focusSessions.length == 10) {
      _storage.unlockAchievement('ten_sessions');
    }
    
    final totalSeconds = focusSessions.fold(0, (sum, s) => sum + s.durationSeconds);
    if (totalSeconds >= 50 * 3600) {
      _storage.unlockAchievement('fifty_hours');
    }

    // Streak logic could be added here
  }

  void _switchSession() {
    SessionType nextType;
    if (state.currentType == SessionType.focus) {
      if ((state.completedFocusSessionsToday + 1) % _settings.sessionsUntilLongBreak == 0) {
        nextType = SessionType.longBreak;
      } else {
        nextType = SessionType.shortBreak;
      }
    } else {
      nextType = SessionType.focus;
    }

    state = state.copyWith(
      currentType: nextType,
      timeLeft: _getDurationForType(nextType) * 60,
    );
  }

  int _getDurationForType(SessionType type) {
    switch (type) {
      case SessionType.focus:
        return _settings.focusDuration;
      case SessionType.shortBreak:
        return _settings.shortBreakDuration;
      case SessionType.longBreak:
        return _settings.longBreakDuration;
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }
}
