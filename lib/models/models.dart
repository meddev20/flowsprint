import 'package:flutter/material.dart';

enum SessionType { focus, shortBreak, longBreak }

class Task {
  final int? id;
  final String title;
  final bool isCompleted;
  final DateTime createdAt;

  Task({
    this.id,
    required this.title,
    this.isCompleted = false,
    required this.createdAt,
  });

  Task copyWith({
    int? id,
    String? title,
    bool? isCompleted,
    DateTime? createdAt,
  }) {
    return Task(
      id: id ?? this.id,
      title: title ?? this.title,
      isCompleted: isCompleted ?? this.isCompleted,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'isCompleted': isCompleted ? 1 : 0,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  factory Task.fromMap(Map<String, dynamic> map) {
    return Task(
      id: map['id'],
      title: map['title'],
      isCompleted: map['isCompleted'] == 1,
      createdAt: DateTime.parse(map['createdAt']),
    );
  }
}

class FocusSession {
  final int? id;
  final int? taskId;
  final String? taskName; // For history display even if task is deleted
  final int durationSeconds;
  final DateTime timestamp;
  final SessionType type;
  final String? tag;
  final String? note;

  FocusSession({
    this.id,
    this.taskId,
    this.taskName,
    required this.durationSeconds,
    required this.timestamp,
    required this.type,
    this.tag,
    this.note,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'taskId': taskId,
      'taskName': taskName,
      'durationSeconds': durationSeconds,
      'timestamp': timestamp.toIso8601String(),
      'type': type.name,
      'tag': tag,
      'note': note,
    };
  }

  factory FocusSession.fromMap(Map<String, dynamic> map) {
    return FocusSession(
      id: map['id'],
      taskId: map['taskId'],
      taskName: map['taskName'],
      durationSeconds: map['durationSeconds'],
      timestamp: DateTime.parse(map['timestamp']),
      type: SessionType.values.byName(map['type']),
      tag: map['tag'],
      note: map['note'],
    );
  }
}

class AppSettings {
  final int focusDuration;
  final int shortBreakDuration;
  final int longBreakDuration;
  final int sessionsUntilLongBreak;
  final bool isDarkMode;
  final Color accentColor;
  final bool soundEnabled;
  final bool deepFocusMode;
  final int dailyGoalSessions;
  final bool onboardingCompleted;

  AppSettings({
    required this.focusDuration,
    required this.shortBreakDuration,
    required this.longBreakDuration,
    required this.sessionsUntilLongBreak,
    required this.isDarkMode,
    required this.accentColor,
    required this.soundEnabled,
    this.deepFocusMode = false,
    this.dailyGoalSessions = 4,
    this.onboardingCompleted = false,
  });

  AppSettings copyWith({
    int? focusDuration,
    int? shortBreakDuration,
    int? longBreakDuration,
    int? sessionsUntilLongBreak,
    bool? isDarkMode,
    Color? accentColor,
    bool? soundEnabled,
    bool? deepFocusMode,
    int? dailyGoalSessions,
    bool? onboardingCompleted,
  }) {
    return AppSettings(
      focusDuration: focusDuration ?? this.focusDuration,
      shortBreakDuration: shortBreakDuration ?? this.shortBreakDuration,
      longBreakDuration: longBreakDuration ?? this.longBreakDuration,
      sessionsUntilLongBreak: sessionsUntilLongBreak ?? this.sessionsUntilLongBreak,
      isDarkMode: isDarkMode ?? this.isDarkMode,
      accentColor: accentColor ?? this.accentColor,
      soundEnabled: soundEnabled ?? this.soundEnabled,
      deepFocusMode: deepFocusMode ?? this.deepFocusMode,
      dailyGoalSessions: dailyGoalSessions ?? this.dailyGoalSessions,
      onboardingCompleted: onboardingCompleted ?? this.onboardingCompleted,
    );
  }
}

class Achievement {
  final String id;
  final String title;
  final String description;
  final String icon;
  final bool isUnlocked;
  final DateTime? unlockedAt;

  Achievement({
    required this.id,
    required this.title,
    required this.description,
    required this.icon,
    this.isUnlocked = false,
    this.unlockedAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'icon': icon,
      'isUnlocked': isUnlocked ? 1 : 0,
      'unlockedAt': unlockedAt?.toIso8601String(),
    };
  }

  factory Achievement.fromMap(Map<String, dynamic> map) {
    return Achievement(
      id: map['id'],
      title: map['title'],
      description: map['description'],
      icon: map['icon'],
      isUnlocked: map['isUnlocked'] == 1,
      unlockedAt: map['unlockedAt'] != null ? DateTime.parse(map['unlockedAt']) : null,
    );
  }
}
