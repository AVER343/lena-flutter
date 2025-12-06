import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/settings_state.dart';
import '../../data/repositories/settings_repository.dart';

class SettingsNotifier extends StateNotifier<SettingsState> {
  final SettingsRepository _repository;

  SettingsNotifier(this._repository) : super(const SettingsState()) {
    _loadSettings();
  }

  Future<void> _loadSettings() async {
    state = await _repository.loadSettings();
  }

  Future<void> saveSettings() async {
    await _repository.saveSettings(state);
  }

  // General
  void toggleLaunchAtLogin(bool value) =>
      state = state.copyWith(launchAtLogin: value);
  void toggleCheckForUpdates(bool value) =>
      state = state.copyWith(checkForUpdates: value);

  // Appearance
  void setThemeMode(String value) => state = state.copyWith(themeMode: value);

  // Intelligence
  void setModelProvider(String value) =>
      state = state.copyWith(modelProvider: value);

  // API Keys
  void setOpenAiKey(String value) => state = state.copyWith(openAiKey: value);
  void setAnthropicKey(String value) =>
      state = state.copyWith(anthropicKey: value);
  void setGroqKey(String value) => state = state.copyWith(groqKey: value);
  void setGeminiKey(String value) => state = state.copyWith(geminiKey: value);

  // Memory & Personality
  void toggleLongTermMemory(bool value) =>
      state = state.copyWith(enableLongTermMemory: value);
  void setMemoryDepth(int value) => state = state.copyWith(memoryDepth: value);
  void setPersonalityPreset(int value) =>
      state = state.copyWith(personalityPreset: value);

  // Automation
  void toggleAppAutomation(bool value) =>
      state = state.copyWith(enableAppAutomation: value);
  void toggleWebSearch(bool value) =>
      state = state.copyWith(enableWebSearch: value);
  void toggleCalendar(bool value) =>
      state = state.copyWith(enableCalendar: value);
  void toggleEmail(bool value) => state = state.copyWith(enableEmail: value);

  // Voice Input
  void toggleWakeWord(bool value) =>
      state = state.copyWith(enableWakeWord: value);
  void setWakeWordSensitivity(int value) =>
      state = state.copyWith(wakeWordSensitivity: value);

  // Speech & Audio
  void setMicrophoneSource(String value) =>
      state = state.copyWith(microphoneSource: value);
  void setInputGain(double value) => state = state.copyWith(inputGain: value);
  void toggleNoiseReduction(bool value) =>
      state = state.copyWith(enableNoiseReduction: value);
  void setTtsEngine(String value) => state = state.copyWith(ttsEngine: value);
  void setVoiceModel(String value) => state = state.copyWith(voiceModel: value);
  void setSpeechSpeed(double value) =>
      state = state.copyWith(speechSpeed: value);
  void setVoicePitch(double value) => state = state.copyWith(voicePitch: value);

  void resetToDefaults() {
    state = const SettingsState();
  }
}

final settingsRepositoryProvider = Provider((ref) => SettingsRepository());

final settingsProvider = StateNotifierProvider<SettingsNotifier, SettingsState>(
  (ref) {
    final repository = ref.watch(settingsRepositoryProvider);
    return SettingsNotifier(repository);
  },
);
