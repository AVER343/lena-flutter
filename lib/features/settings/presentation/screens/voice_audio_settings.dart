import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import '../widgets/premium_settings_widgets.dart';
import '../controllers/settings_provider.dart';

class VoiceAudioSettings extends ConsumerWidget {
  const VoiceAudioSettings({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(settingsProvider);
    final notifier = ref.read(settingsProvider.notifier);

    return Container(
      color: const Color(0xFF16181D), // Dark background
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
                  'Voice & Audio',
                  style: GoogleFonts.outfit(
                    fontSize: 32,
                    fontWeight: FontWeight.w600,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Configure voice input, wake word detection, and audio output capabilities',
                  style: TextStyle(fontSize: 14, color: Colors.grey[400]),
                ),
              ],
            ),
          ),

          // Content
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(32, 0, 32, 40),
              child: Column(
                children: [
                  // Wake Word Detection
                  SettingsGroup(
                    title: 'Wake Word Detection',
                    description: 'Activate LENA handsfree using voice command',
                    children: [
                      _buildRow(
                        label: 'Enable "Hey LENA"',
                        description: 'Voice activation with wake word',
                        control: PremiumToggle(
                          value: settings.enableWakeWord,
                          onChanged: notifier.toggleWakeWord,
                        ),
                      ),
                      const SizedBox(height: 24),
                      _buildRow(
                        label: 'Sensitivity',
                        description:
                            'Higher sensitivity may cause false activations',
                        control: PillSegmentedControl<int>(
                          values: const [0, 1, 2],
                          labels: const ['Low', 'Medium', 'High'],
                          selectedValue: settings.wakeWordSensitivity,
                          onChanged: notifier.setWakeWordSensitivity,
                          disabled: !settings.enableWakeWord,
                        ),
                      ),
                      const SizedBox(height: 24),
                      Row(
                        children: [
                          TestMicButton(
                            onPressed: () {
                              // Identify functionality for testing mic
                              // For now, just a print or dummy
                              debugPrint('Testing Microphone...');
                            },
                          ),
                        ],
                      ),
                    ],
                  ),

                  // Divider
                  _buildDivider(),

                  // Input Device
                  SettingsGroup(
                    title: 'Input Device',
                    children: [
                      ReadOnlyWrapper(
                        isReadOnly: true,
                        tooltip: 'Microphone selection coming in v1.1',
                        child: _buildRow(
                          label: 'Microphone Source',
                          description: 'Audio input device for voice commands',
                          control: _MockDropdown(value: 'Default C200...'),
                        ),
                      ),
                      const SizedBox(height: 24),
                      ReadOnlyWrapper(
                        isReadOnly: true,
                        tooltip: 'Input gain control coming in v1.1',
                        child: _buildRow(
                          label: 'Input Gain',
                          description: 'Microphone volume amplification',
                          control: PremiumSlider(
                            value: 0.75,
                            onChanged: (_) {},
                            suffix: '75%',
                            disabled: true,
                          ),
                        ),
                      ),
                      const SizedBox(height: 24),
                      ReadOnlyWrapper(
                        isReadOnly: true,
                        tooltip: 'Advanced noise reduction coming soon',
                        child: _buildRow(
                          label: 'Noise Reduction',
                          description: 'AI-powered background noise filtering',
                          control: const PremiumToggle(
                            value: true,
                            disabled: true,
                          ),
                        ),
                      ),
                    ],
                  ),

                  // Divider
                  _buildDivider(),

                  // Output Voice
                  SettingsGroup(
                    title: 'Output Voice',
                    children: [
                      ReadOnlyWrapper(
                        isReadOnly: true,
                        tooltip: 'TTS Engine selection locked',
                        child: _buildRow(
                          label: 'TTS Engine',
                          description:
                              'Text-to-speech provider (OpenAI, Local, or System)',
                          control: _MockDropdown(value: 'OpenAI (Start)'),
                        ),
                      ),
                      const SizedBox(height: 24),
                      ReadOnlyWrapper(
                        isReadOnly: true,
                        tooltip: 'Voice model selection locked',
                        child: _buildRow(
                          label: 'Voice Model',
                          description: 'Voice personality and tone',
                          control: _MockDropdown(value: 'Nova (Female)'),
                        ),
                      ),
                      const SizedBox(height: 24),
                      ReadOnlyWrapper(
                        isReadOnly: true,
                        tooltip: 'Speech speed control locked',
                        child: _buildRow(
                          label: 'Speech Speed',
                          description: 'How fast LENA speaks (0.5x to 2.0x)',
                          control: PremiumSlider(
                            value: 0.5, // Visual middle
                            onChanged: (_) {},
                            suffix: '1.0x',
                            disabled: true,
                          ),
                        ),
                      ),
                      const SizedBox(height: 24),
                      ReadOnlyWrapper(
                        isReadOnly: true,
                        tooltip: 'Voice pitch control locked',
                        child: _buildRow(
                          label: 'Voice Pitch',
                          description:
                              'Tone adjustment (0.5 = lower, 1.5 = higher)',
                          control: PremiumSlider(
                            value: 0.5,
                            onChanged: (_) {},
                            suffix: '1.0',
                            disabled: true,
                          ),
                        ),
                      ),
                    ],
                  ),

                  // Divider
                  _buildDivider(),

                  // Audio Playback
                  SettingsGroup(
                    title: 'Audio Playback',
                    children: [
                      ReadOnlyWrapper(
                        isReadOnly: true,
                        tooltip: 'Output device selection locked',
                        child: _buildRow(
                          label: 'Output Device',
                          child: _MockDropdown(value: 'System Default'),
                        ),
                      ),
                      const SizedBox(height: 24),
                      ReadOnlyWrapper(
                        isReadOnly: true,
                        tooltip: 'System volume control locked',
                        child: _buildRow(
                          label: 'System Volume',
                          child: PremiumSlider(
                            value: 0.8,
                            onChanged: (_) {},
                            suffix: '80%',
                            disabled: true,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDivider() {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 24),
      child: Container(
        height: 1,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [
              Colors.transparent,
              Colors.white.withOpacity(0.08),
              Colors.transparent,
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildRow({
    required String label,
    String? description,
    Widget? control,
    Widget? child,
  }) {
    return Row(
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
                const SizedBox(height: 4),
                Text(
                  description,
                  style: TextStyle(fontSize: 13, color: Colors.grey[500]),
                ),
              ],
            ],
          ),
        ),
        if (control != null) ...[const SizedBox(width: 16), control],
        if (child != null) ...[const SizedBox(width: 16), child],
      ],
    );
  }
}

class _MockDropdown extends StatelessWidget {
  final String value;

  const _MockDropdown({required this.value});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.05),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.white.withOpacity(0.05)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(value, style: TextStyle(color: Colors.grey[500], fontSize: 13)),
          const SizedBox(width: 8),
          Icon(Icons.keyboard_arrow_down, size: 16, color: Colors.grey[600]),
        ],
      ),
    );
  }
}
