import 'package:flutter/foundation.dart';

@immutable
class SettingsState {
  // General
  final bool launchAtLogin;
  final bool checkForUpdates;

  // Appearance
  final String themeMode; // 'Light', 'Dark', 'System'

  // Intelligence
  final String modelProvider; // 'OpenAI', 'Anthropic', 'Groq', 'Local'

  // API Keys
  final String openAiKey;
  final String anthropicKey;
  final String groqKey;
  final String geminiKey;

  // Memory & Personality
  final bool enableLongTermMemory;
  final int memoryDepth; // 0: Low, 1: Medium, 2: High
  final int personalityPreset; // 0: Friendly, 1: Professional, 2: Concise

  // Automation
  final bool enableAppAutomation;
  final bool enableWebSearch;
  final bool enableCalendar;
  final bool enableEmail;

  // Voice Input
  final bool enableWakeWord;
  final int wakeWordSensitivity; // 0: Low, 1: Medium, 2: High

  // Speech & Audio
  final String microphoneSource;
  final double inputGain;
  final bool enableNoiseReduction;
  final String ttsEngine;
  final String voiceModel;
  final double speechSpeed;
  final double voicePitch;

  const SettingsState({
    this.launchAtLogin = false,
    this.checkForUpdates = true,
    this.themeMode = 'Dark',
    this.modelProvider = 'OpenAI',
    this.openAiKey = '',
    this.anthropicKey = '',
    this.groqKey = '',
    this.geminiKey = '',
    this.enableLongTermMemory = true,
    this.memoryDepth = 1,
    this.personalityPreset = 0,
    this.enableAppAutomation = false,
    this.enableWebSearch = true,
    this.enableCalendar = true,
    this.enableEmail = false,
    this.enableWakeWord = true,
    this.wakeWordSensitivity = 1,
    this.microphoneSource = 'Default Microphone',
    this.inputGain = 0.5,
    this.enableNoiseReduction = true,
    this.ttsEngine = 'OpenAI (Recommended)',
    this.voiceModel = 'Female - Natural',
    this.speechSpeed = 1.0,
    this.voicePitch = 1.0,
  });

  SettingsState copyWith({
    bool? launchAtLogin,
    bool? checkForUpdates,
    String? themeMode,
    String? modelProvider,
    String? openAiKey,
    String? anthropicKey,
    String? groqKey,
    String? geminiKey,
    bool? enableLongTermMemory,
    int? memoryDepth,
    int? personalityPreset,
    bool? enableAppAutomation,
    bool? enableWebSearch,
    bool? enableCalendar,
    bool? enableEmail,
    bool? enableWakeWord,
    int? wakeWordSensitivity,
    String? microphoneSource,
    double? inputGain,
    bool? enableNoiseReduction,
    String? ttsEngine,
    String? voiceModel,
    double? speechSpeed,
    double? voicePitch,
  }) {
    return SettingsState(
      launchAtLogin: launchAtLogin ?? this.launchAtLogin,
      checkForUpdates: checkForUpdates ?? this.checkForUpdates,
      themeMode: themeMode ?? this.themeMode,
      modelProvider: modelProvider ?? this.modelProvider,
      openAiKey: openAiKey ?? this.openAiKey,
      anthropicKey: anthropicKey ?? this.anthropicKey,
      groqKey: groqKey ?? this.groqKey,
      geminiKey: geminiKey ?? this.geminiKey,
      enableLongTermMemory: enableLongTermMemory ?? this.enableLongTermMemory,
      memoryDepth: memoryDepth ?? this.memoryDepth,
      personalityPreset: personalityPreset ?? this.personalityPreset,
      enableAppAutomation: enableAppAutomation ?? this.enableAppAutomation,
      enableWebSearch: enableWebSearch ?? this.enableWebSearch,
      enableCalendar: enableCalendar ?? this.enableCalendar,
      enableEmail: enableEmail ?? this.enableEmail,
      enableWakeWord: enableWakeWord ?? this.enableWakeWord,
      wakeWordSensitivity: wakeWordSensitivity ?? this.wakeWordSensitivity,
      microphoneSource: microphoneSource ?? this.microphoneSource,
      inputGain: inputGain ?? this.inputGain,
      enableNoiseReduction: enableNoiseReduction ?? this.enableNoiseReduction,
      ttsEngine: ttsEngine ?? this.ttsEngine,
      voiceModel: voiceModel ?? this.voiceModel,
      speechSpeed: speechSpeed ?? this.speechSpeed,
      voicePitch: voicePitch ?? this.voicePitch,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'launchAtLogin': launchAtLogin,
      'checkForUpdates': checkForUpdates,
      'themeMode': themeMode,
      'modelProvider': modelProvider,
      'openAiKey': openAiKey,
      'anthropicKey': anthropicKey,
      'groqKey': groqKey,
      'geminiKey': geminiKey,
      'enableLongTermMemory': enableLongTermMemory,
      'memoryDepth': memoryDepth,
      'personalityPreset': personalityPreset,
      'enableAppAutomation': enableAppAutomation,
      'enableWebSearch': enableWebSearch,
      'enableCalendar': enableCalendar,
      'enableEmail': enableEmail,
      'enableWakeWord': enableWakeWord,
      'wakeWordSensitivity': wakeWordSensitivity,
      'microphoneSource': microphoneSource,
      'inputGain': inputGain,
      'enableNoiseReduction': enableNoiseReduction,
      'ttsEngine': ttsEngine,
      'voiceModel': voiceModel,
      'speechSpeed': speechSpeed,
      'voicePitch': voicePitch,
    };
  }

  factory SettingsState.fromJson(Map<String, dynamic> json) {
    return SettingsState(
      launchAtLogin: json['launchAtLogin'] as bool? ?? false,
      checkForUpdates: json['checkForUpdates'] as bool? ?? true,
      themeMode: json['themeMode'] as String? ?? 'Dark',
      modelProvider: json['modelProvider'] as String? ?? 'OpenAI',
      openAiKey: json['openAiKey'] as String? ?? '',
      anthropicKey: json['anthropicKey'] as String? ?? '',
      groqKey: json['groqKey'] as String? ?? '',
      geminiKey: json['geminiKey'] as String? ?? '',
      enableLongTermMemory: json['enableLongTermMemory'] as bool? ?? true,
      memoryDepth: json['memoryDepth'] as int? ?? 1,
      personalityPreset: json['personalityPreset'] as int? ?? 0,
      enableAppAutomation: json['enableAppAutomation'] as bool? ?? false,
      enableWebSearch: json['enableWebSearch'] as bool? ?? true,
      enableCalendar: json['enableCalendar'] as bool? ?? true,
      enableEmail: json['enableEmail'] as bool? ?? false,
      enableWakeWord: json['enableWakeWord'] as bool? ?? true,
      wakeWordSensitivity: json['wakeWordSensitivity'] as int? ?? 1,
      microphoneSource:
          json['microphoneSource'] as String? ?? 'Default Microphone',
      inputGain: (json['inputGain'] as num?)?.toDouble() ?? 0.5,
      enableNoiseReduction: json['enableNoiseReduction'] as bool? ?? true,
      ttsEngine: json['ttsEngine'] as String? ?? 'OpenAI (Recommended)',
      voiceModel: json['voiceModel'] as String? ?? 'Female - Natural',
      speechSpeed: (json['speechSpeed'] as num?)?.toDouble() ?? 1.0,
      voicePitch: (json['voicePitch'] as num?)?.toDouble() ?? 1.0,
    );
  }
}
