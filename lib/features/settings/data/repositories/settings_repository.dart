import 'dart:convert';
import 'dart:io';
import 'package:path_provider/path_provider.dart';
import '../../domain/settings_state.dart';
import 'package:flutter_lena/core/utils/logger.dart';

class SettingsRepository {
  Future<File> get _configFile async {
    final directory = await getApplicationDocumentsDirectory();
    return File('${directory.path}/config.json');
  }

  Future<SettingsState> loadSettings() async {
    try {
      final file = await _configFile;
      if (await file.exists()) {
        final content = await file.readAsString();
        final json = jsonDecode(content) as Map<String, dynamic>;
        return SettingsState.fromJson(json);
      }
    } catch (e, stack) {
      AppLogger.error('Failed to load settings', e, stack);
    }
    return const SettingsState();
  }

  Future<void> saveSettings(SettingsState settings) async {
    try {
      final file = await _configFile;
      await file.writeAsString(jsonEncode(settings.toJson()));
      AppLogger.info('Settings saved to ${file.path}');
    } catch (e, stack) {
      AppLogger.error('Failed to save settings', e, stack);
    }
  }
}
