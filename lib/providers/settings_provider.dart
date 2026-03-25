import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/models.dart';
import '../services/storage_service.dart';

final storageServiceProvider = Provider((ref) => StorageService());

final settingsProvider = StateNotifierProvider<SettingsNotifier, AppSettings>((ref) {
  final storage = ref.watch(storageServiceProvider);
  return SettingsNotifier(storage);
});

class SettingsNotifier extends StateNotifier<AppSettings> {
  final StorageService _storage;

  SettingsNotifier(this._storage) : super(_defaultSettings()) {
    loadSettings();
  }

  static AppSettings _defaultSettings() => AppSettings(
    focusDuration: 25,
    shortBreakDuration: 5,
    longBreakDuration: 15,
    sessionsUntilLongBreak: 4,
    isDarkMode: false,
    accentColor: const Color(0xFF6200EE),
    soundEnabled: true,
  );

  Future<void> loadSettings() async {
    state = await _storage.loadSettings();
  }

  Future<void> updateSettings(AppSettings settings) async {
    state = settings;
    await _storage.saveSettings(settings);
  }

  void toggleDarkMode() {
    updateSettings(state.copyWith(isDarkMode: !state.isDarkMode));
  }
}
