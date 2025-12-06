import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_lena/core/widgets/app_button.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_lena/core/debug/debug_provider.dart';
import '../controllers/settings_provider.dart';
import 'voice_audio_settings.dart';

class SettingsScreen extends StatelessWidget {
  final String? section;

  const SettingsScreen({super.key, this.section});

  @override
  Widget build(BuildContext context) {
    final actualSection = section ?? 'general';
    Widget content;

    switch (actualSection) {
      case 'general':
        content = const _GeneralSettings();
        break;
      case 'appearance':
        content = const _AppearanceSettings();
        break;
      case 'intelligence':
        content = const _IntelligenceSettings();
        break;
      case 'api-keys':
        content = const _ApiKeysSettings();
        break;
      case 'memory':
        content = const _MemoryPersonalitySettings();
        break;
      case 'automation':
        content = const _AutomationSettings();
        break;
      case 'voice':
        content = const VoiceAudioSettings();
        break;
      case 'about':
        content = const _AboutSettings();
        break;
      case 'developer':
        content = const _DeveloperSettings();
        break;
      default:
        content = const _GeneralSettings();
    }

    return content;
  }
}

// General Settings
class _GeneralSettings extends ConsumerWidget {
  const _GeneralSettings();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(settingsProvider);
    final notifier = ref.read(settingsProvider.notifier);

    return _SettingsLayout(
      title: 'General',
      children: [
        _SettingsSection(
          title: 'Application',
          description: 'Manage app-wide preferences',
          children: [
            _SettingToggle(
              label: 'Launch at Login',
              description: 'Start LENA when you log in',
              value: settings.launchAtLogin,
              onChanged: notifier.toggleLaunchAtLogin,
            ),
            _SettingToggle(
              label: 'Check for Updates',
              description: 'Automatically check for new versions',
              value: settings.checkForUpdates,
              onChanged: notifier.toggleCheckForUpdates,
            ),
          ],
        ),
      ],
    );
  }
}

// Appearance Settings
class _AppearanceSettings extends ConsumerWidget {
  const _AppearanceSettings();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(settingsProvider);
    final notifier = ref.read(settingsProvider.notifier);

    return _SettingsLayout(
      title: 'Appearance',
      children: [
        _SettingsSection(
          title: 'Theme',
          description: 'Choose your preferred color scheme',
          children: [
            _SettingDropdown(
              label: 'Theme Mode',
              value: settings.themeMode,
              options: const ['Light', 'Dark', 'System'],
              onChanged: (value) {
                if (value != null) notifier.setThemeMode(value);
              },
            ),
          ],
        ),
      ],
    );
  }
}

// Intelligence Settings
class _IntelligenceSettings extends ConsumerWidget {
  const _IntelligenceSettings();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(settingsProvider);
    final notifier = ref.read(settingsProvider.notifier);

    return _SettingsLayout(
      title: 'Intelligence',
      children: [
        _SettingsSection(
          title: 'AI Model',
          description: 'Configure AI behavior and capabilities',
          children: [
            _SettingDropdown(
              label: 'Model Provider',
              value: settings.modelProvider,
              options: const ['OpenAI', 'Anthropic', 'Groq', 'Local'],
              onChanged: (value) {
                if (value != null) notifier.setModelProvider(value);
              },
            ),
          ],
        ),
      ],
    );
  }
}

// API Keys Settings
class _ApiKeysSettings extends ConsumerStatefulWidget {
  const _ApiKeysSettings();

  @override
  ConsumerState<_ApiKeysSettings> createState() => _ApiKeysSettingsState();
}

class _ApiKeysSettingsState extends ConsumerState<_ApiKeysSettings> {
  late final TextEditingController _openAiController;
  late final TextEditingController _anthropicController;
  late final TextEditingController _groqController;
  late final TextEditingController _geminiController;

  @override
  void initState() {
    super.initState();
    final settings = ref.read(settingsProvider);
    _openAiController = TextEditingController(text: settings.openAiKey);
    _anthropicController = TextEditingController(text: settings.anthropicKey);
    _groqController = TextEditingController(text: settings.groqKey);
    _geminiController = TextEditingController(text: settings.geminiKey);
  }

  @override
  void dispose() {
    _openAiController.dispose();
    _anthropicController.dispose();
    _groqController.dispose();
    _geminiController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final notifier = ref.read(settingsProvider.notifier);

    return _SettingsLayout(
      title: 'API Keys',
      children: [
        _SettingsSection(
          title: 'API Key Manager',
          description: 'Manage your API keys for different services',
          children: [
            _buildApiKeyField(
              'OpenAI API Key',
              'Required for GPT-4, etc.',
              _openAiController,
              notifier.setOpenAiKey,
            ),
            const SizedBox(height: 16),
            _buildApiKeyField(
              'Anthropic API Key',
              'Required for Claude 3.5 Sonnet, Opus',
              _anthropicController,
              notifier.setAnthropicKey,
            ),
            const SizedBox(height: 16),
            _buildApiKeyField(
              'Groq API Key',
              'For ultra-fast inference using 3.3 70B Versatile',
              _groqController,
              notifier.setGroqKey,
            ),
            const SizedBox(height: 16),
            _buildApiKeyField(
              'Google Gemini API Key',
              'For Gemini Pro / Flash (includes models)',
              _geminiController,
              notifier.setGeminiKey,
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildApiKeyField(
    String label,
    String description,
    TextEditingController controller,
    ValueChanged<String> onChanged,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            color: Colors.grey[400],
            fontSize: 13,
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          description,
          style: TextStyle(color: Colors.grey[600], fontSize: 11),
        ),
        const SizedBox(height: 8),
        TextField(
          controller: controller,
          onChanged: onChanged,
          obscureText: true,
          style: TextStyle(color: Colors.grey[400]),
          decoration: InputDecoration(
            filled: true,
            fillColor: Colors.black.withOpacity(0.3),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: BorderSide(color: Colors.white.withOpacity(0.05)),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: BorderSide(color: Colors.white.withOpacity(0.05)),
            ),
            hintText: '••••••••••••••••••••••••••••••••',
            hintStyle: TextStyle(color: Colors.grey[700]),
          ),
        ),
      ],
    );
  }
}

// Memory & Personality Settings
class _MemoryPersonalitySettings extends ConsumerWidget {
  const _MemoryPersonalitySettings();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(settingsProvider);
    final notifier = ref.read(settingsProvider.notifier);

    return _SettingsLayout(
      title: 'Memory & Personality',
      children: [
        _SettingsSection(
          title: 'Memory & Context',
          description: 'Configure how L.E.N.A. remembers and adapts to you',
          children: [
            _SettingToggle(
              label: 'Enable Long-term Memory',
              description: 'Have L.E.N.A remember past conversations',
              value: settings.enableLongTermMemory,
              onChanged: notifier.toggleLongTermMemory,
            ),
            const SizedBox(height: 16),
            _SettingSelector(
              label: 'Memory Depth',
              description: 'How much context to retain',
              options: const ['Low', 'Medium', 'High'],
              selectedIndex: settings.memoryDepth,
              onChanged: notifier.setMemoryDepth,
            ),
            const SizedBox(height: 16),
            AppButton(
              label: 'Wipe All Memory',
              variant: ButtonVariant.danger,
              onPressed: () {},
            ),
          ],
        ),
        const SizedBox(height: 24),
        _SettingsSection(
          title: 'Personality',
          description: 'Choose how L.E.N.A. behaves and interacts',
          children: [
            _SettingSelector(
              label: 'Personality Preset',
              description: 'Choose how L.E.N.A. behaves',
              options: const ['Friendly', 'Professional', 'Concise'],
              selectedIndex: settings.personalityPreset,
              onChanged: notifier.setPersonalityPreset,
            ),
          ],
        ),
      ],
    );
  }
}

// Automation Settings
class _AutomationSettings extends ConsumerWidget {
  const _AutomationSettings();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(settingsProvider);
    final notifier = ref.read(settingsProvider.notifier);

    return _SettingsLayout(
      title: 'Automation',
      children: [
        _SettingsSection(
          title: 'System Skills',
          description: 'Manage what L.E.N.A. can do on your system',
          children: [
            _SettingToggle(
              label: 'Enable App Automation',
              description: 'Allow L.E.N.A to control other applications',
              value: settings.enableAppAutomation,
              onChanged: notifier.toggleAppAutomation,
            ),
            const SizedBox(height: 16),
            _buildSkillToggle(
              'Web Search',
              settings.enableWebSearch,
              notifier.toggleWebSearch,
            ),
            _buildSkillToggle(
              'Calendar Integration',
              settings.enableCalendar,
              notifier.toggleCalendar,
            ),
            _buildSkillToggle(
              'Email Automation',
              settings.enableEmail,
              notifier.toggleEmail,
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildSkillToggle(
    String label,
    bool enabled,
    ValueChanged<bool> onChanged,
  ) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: InkWell(
        onTap: () => onChanged(!enabled),
        borderRadius: BorderRadius.circular(8),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          child: Row(
            children: [
              Icon(Icons.add_circle_outline, color: Colors.grey[600], size: 16),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  label,
                  style: TextStyle(color: Colors.grey[400], fontSize: 13),
                ),
              ),
              Switch(
                value: enabled,
                onChanged: onChanged,
                activeColor: const Color(0xFF10B981),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// About Settings
class _AboutSettings extends StatelessWidget {
  const _AboutSettings();

  @override
  Widget build(BuildContext context) {
    return _SettingsLayout(
      title: 'About',
      children: [
        _SettingsSection(
          title: 'Application Info',
          children: [
            _buildInfoRow('Version', '1.0.0 (Flutter)'),
            _buildInfoRow('Platform', 'macOS'),
            _buildInfoRow('Framework', 'Flutter 3.x'),
          ],
        ),
      ],
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: TextStyle(color: Colors.grey[400], fontSize: 13)),
          Text(
            value,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 13,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}

// Layout wrapper for settings pages
class _SettingsLayout extends ConsumerWidget {
  final String title;
  final String? subtitle;
  final List<Widget> children;

  const _SettingsLayout({
    required this.title,
    this.subtitle,
    required this.children,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Container(
      color: const Color(0xFF1A1D23),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Header
          Container(
            padding: const EdgeInsets.all(32),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: GoogleFonts.outfit(
                    fontSize: 32,
                    fontWeight: FontWeight.w600,
                    color: Colors.white,
                  ),
                ),
                if (subtitle != null) ...[
                  const SizedBox(height: 8),
                  Text(
                    subtitle!,
                    style: TextStyle(fontSize: 14, color: Colors.grey[400]),
                  ),
                ],
              ],
            ),
          ),
          // Content
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(32, 0, 32, 32),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: children,
              ),
            ),
          ),
          // Footer Actions
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              border: Border(
                top: BorderSide(color: Colors.white.withValues(alpha: 0.05)),
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                AppButton(
                  label: 'Reset to Defaults',
                  variant: ButtonVariant.secondary,
                  onPressed: () {
                    ref.read(settingsProvider.notifier).resetToDefaults();
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Settings reset')),
                    );
                  },
                ),
                const SizedBox(width: 12),
                AppButton(
                  label: 'Save All Changes',
                  variant: ButtonVariant.primary,
                  onPressed: () {
                    ref.read(settingsProvider.notifier).saveSettings();
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Settings saved successfully'),
                      ),
                    );
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// Settings Section
class _SettingsSection extends StatelessWidget {
  final String title;
  final String? description;
  final List<Widget> children;

  const _SettingsSection({
    required this.title,
    this.description,
    required this.children,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: GoogleFonts.outfit(
            fontSize: 18,
            fontWeight: FontWeight.w600,
            color: Colors.white,
          ),
        ),
        if (description != null) ...[
          const SizedBox(height: 4),
          Text(
            description!,
            style: TextStyle(fontSize: 13, color: Colors.grey[500]),
          ),
        ],
        const SizedBox(height: 16),
        ...children,
      ],
    );
  }
}

// Setting Toggle
class _SettingToggle extends StatelessWidget {
  final String label;
  final String? description;
  final bool value;
  final ValueChanged<bool> onChanged;

  const _SettingToggle({
    required this.label,
    this.description,
    required this.value,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () => onChanged(!value),
      borderRadius: BorderRadius.circular(8),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 8),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  if (description != null) ...[
                    const SizedBox(height: 2),
                    Text(
                      description!,
                      style: TextStyle(fontSize: 12, color: Colors.grey[500]),
                    ),
                  ],
                ],
              ),
            ),
            Switch(
              value: value,
              onChanged: onChanged,
              activeColor: const Color(0xFF10B981),
            ),
          ],
        ),
      ),
    );
  }
}

// Setting Dropdown
class _SettingDropdown extends StatelessWidget {
  final String label;
  final String? description;
  final String value;
  final List<String> options;
  final ValueChanged<String?> onChanged;

  const _SettingDropdown({
    required this.label,
    this.description,
    required this.value,
    required this.options,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            color: Colors.grey[400],
            fontSize: 13,
            fontWeight: FontWeight.w500,
          ),
        ),
        if (description != null) ...[
          const SizedBox(height: 2),
          Text(
            description!,
            style: TextStyle(fontSize: 11, color: Colors.grey[600]),
          ),
        ],
        const SizedBox(height: 8),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          decoration: BoxDecoration(
            color: Colors.black.withOpacity(0.3),
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: Colors.white.withOpacity(0.05)),
          ),
          child: DropdownButton<String>(
            value: value,
            isExpanded: true,
            underline: const SizedBox(),
            dropdownColor: const Color(0xFF0F1115),
            style: TextStyle(color: Colors.grey[400]),
            icon: Icon(Icons.arrow_drop_down, color: Colors.grey[600]),
            items: options.map((option) {
              return DropdownMenuItem(value: option, child: Text(option));
            }).toList(),
            onChanged: onChanged,
          ),
        ),
      ],
    );
  }
}

// Setting Selector (button group)
class _SettingSelector extends StatelessWidget {
  final String label;
  final String? description;
  final List<String> options;
  final int selectedIndex;
  final ValueChanged<int> onChanged;

  const _SettingSelector({
    required this.label,
    this.description,
    required this.options,
    required this.selectedIndex,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            color: Colors.grey[400],
            fontSize: 13,
            fontWeight: FontWeight.w500,
          ),
        ),
        if (description != null) ...[
          const SizedBox(height: 2),
          Text(
            description!,
            style: TextStyle(fontSize: 11, color: Colors.grey[600]),
          ),
        ],
        const SizedBox(height: 8),
        Row(
          children: List.generate(options.length, (index) {
            final isSelected = index == selectedIndex;
            return Expanded(
              child: Padding(
                padding: EdgeInsets.only(
                  right: index < options.length - 1 ? 8 : 0,
                ),
                child: InkWell(
                  onTap: () => onChanged(index),
                  child: Container(
                    padding: const EdgeInsets.symmetric(vertical: 10),
                    decoration: BoxDecoration(
                      color: isSelected
                          ? const Color(0xFF10B981)
                          : Colors.black.withOpacity(0.3),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(
                        color: isSelected
                            ? const Color(0xFF10B981)
                            : Colors.white.withOpacity(0.05),
                      ),
                    ),
                    child: Text(
                      options[index],
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: isSelected ? Colors.white : Colors.grey[400],
                        fontSize: 12,
                        fontWeight: isSelected
                            ? FontWeight.w600
                            : FontWeight.normal,
                      ),
                    ),
                  ),
                ),
              ),
            );
          }),
        ),
      ],
    );
  }
}

// Developer Settings
class _DeveloperSettings extends ConsumerWidget {
  const _DeveloperSettings();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final debugOptions = ref.watch(debugProvider);
    final notifier = ref.read(debugProvider.notifier);

    return _SettingsLayout(
      title: 'Developer',
      subtitle: 'Debug tools and performance overlays',
      children: [
        _SettingsSection(
          title: 'Rendering & Performance',
          description: 'Tools to debug rendering performance',
          children: [
            _SettingToggle(
              label: 'Performance Overlay',
              description: 'Show GPU/CPU usage graphs',
              value: debugOptions.showPerformanceOverlay,
              onChanged: notifier.togglePerformanceOverlay,
            ),
            const SizedBox(height: 16),
            _SettingToggle(
              label: 'Repaint Rainbow',
              description: 'Show outlines on repainted layers',
              value: debugOptions.debugRepaintRainbowEnabled,
              onChanged: notifier.toggleRepaintRainbow,
            ),
            const SizedBox(height: 16),
            _SettingToggle(
              label: 'Raster Cache Images',
              description: 'Checkerboard raster cache images',
              value: debugOptions.checkerboardRasterCacheImages,
              onChanged: notifier.toggleRasterCacheImages,
            ),
            const SizedBox(height: 16),
            _SettingToggle(
              label: 'Material Grid',
              description: 'Show material grid overlay',
              value: debugOptions.debugShowMaterialGrid,
              onChanged: notifier.toggleMaterialGrid,
            ),
          ],
        ),
        const SizedBox(height: 24),
        _SettingsSection(
          title: 'Layers & Accessibility',
          children: [
            _SettingToggle(
              label: 'Semantics Debugger',
              description: 'Visualize accessibility semantics',
              value: debugOptions.showSemanticsDebugger,
              onChanged: notifier.toggleSemanticsDebugger,
            ),
            const SizedBox(height: 16),
            _SettingToggle(
              label: 'Offscreen Layers',
              description: 'Checkerboard offscreen layers',
              value: debugOptions.checkboardOffscreenLayers,
              onChanged: notifier.toggleOffscreenLayers,
            ),
          ],
        ),
      ],
    );
  }
}
