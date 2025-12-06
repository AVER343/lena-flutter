import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

// --- Colors & Theme ---
class VoiceSettingsTheme {
  static const Color surface = Color(0xFF21222A);
  static const Color accent = Color(0xFF10B981); // Teal/Green
  static const Color accentHover = Color(0xFF059669);
  static final Color accentSoft = const Color(0xFF10B981).withOpacity(0.15);
  static final Color border = Colors.white.withOpacity(0.06);
  static const Color textPrimary = Colors.white;
  static final Color textSecondary = Colors.grey[400]!;
  static final Color textTertiary = Colors.grey[600]!;
}

// --- Pill Segmented Control ---
class PillSegmentedControl<T> extends StatelessWidget {
  final List<T> values;
  final List<String> labels;
  final T selectedValue;
  final ValueChanged<T> onChanged;
  final bool disabled;

  const PillSegmentedControl({
    super.key,
    required this.values,
    required this.labels,
    required this.selectedValue,
    required this.onChanged,
    this.disabled = false,
  }) : assert(values.length == labels.length);

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.black.withOpacity(0.2),
        borderRadius: BorderRadius.circular(100),
        border: Border.all(color: Colors.white.withOpacity(0.05)),
      ),
      padding: const EdgeInsets.all(4),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: List.generate(values.length, (index) {
          final isSelected = values[index] == selectedValue;
          return GestureDetector(
            onTap: disabled ? null : () => onChanged(values[index]),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 250),
              curve: Curves.easeOut,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              decoration: BoxDecoration(
                color: isSelected
                    ? VoiceSettingsTheme.accent
                    : Colors.transparent,
                borderRadius: BorderRadius.circular(100),
                boxShadow: isSelected
                    ? [
                        BoxShadow(
                          color: VoiceSettingsTheme.accent.withOpacity(0.4),
                          blurRadius: 8,
                          offset: const Offset(0, 2),
                        ),
                      ]
                    : null,
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (isSelected) ...[
                    const Icon(Icons.check, size: 14, color: Colors.white),
                    const SizedBox(width: 6),
                  ],
                  Text(
                    labels[index],
                    style: GoogleFonts.inter(
                      fontSize: 13,
                      fontWeight: isSelected
                          ? FontWeight.w600
                          : FontWeight.w500,
                      color: isSelected
                          ? Colors.white
                          : (disabled ? Colors.grey[700] : Colors.grey[400]),
                    ),
                  ),
                ],
              ),
            ),
          );
        }),
      ),
    );
  }
}

// --- Premium Toggle ---
class PremiumToggle extends StatelessWidget {
  final bool value;
  final ValueChanged<bool>? onChanged;
  final bool disabled;

  const PremiumToggle({
    super.key,
    required this.value,
    this.onChanged,
    this.disabled = false,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: disabled ? null : () => onChanged?.call(!value),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
        width: 48,
        height: 28,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          color: value
              ? VoiceSettingsTheme.accent
              : (disabled
                    ? Colors.white.withOpacity(0.05)
                    : Colors.white.withOpacity(0.1)),
          boxShadow: value
              ? [
                  BoxShadow(
                    color: VoiceSettingsTheme.accent.withOpacity(0.4),
                    blurRadius: 10,
                    offset: const Offset(0, 2),
                  ),
                ]
              : null,
        ),
        child: Stack(
          children: [
            AnimatedAlign(
              duration: const Duration(milliseconds: 300),
              curve: Curves.fastLinearToSlowEaseIn,
              alignment: value ? Alignment.centerRight : Alignment.centerLeft,
              child: Container(
                width: 20,
                height: 20,
                margin: const EdgeInsets.symmetric(horizontal: 4),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.white,
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.2),
                      blurRadius: 4,
                      offset: const Offset(0, 1),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// --- Premium Slider ---
class PremiumSlider extends StatefulWidget {
  final double value;
  final double min;
  final double max;
  final ValueChanged<double>? onChanged;
  final bool disabled;
  final String? suffix;

  const PremiumSlider({
    super.key,
    required this.value,
    required this.onChanged,
    this.min = 0.0,
    this.max = 1.0,
    this.disabled = false,
    this.suffix,
  });

  @override
  State<PremiumSlider> createState() => _PremiumSliderState();
}

class _PremiumSliderState extends State<PremiumSlider> {
  bool _isHovering = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => _isHovering = true),
      onExit: (_) => setState(() => _isHovering = false),
      child: Row(
        children: [
          Expanded(
            child: SizedBox(
              height: 40,
              child: SliderTheme(
                data: SliderThemeData(
                  trackHeight: 4,
                  activeTrackColor: widget.disabled
                      ? Colors.grey[800]
                      : VoiceSettingsTheme.accent,
                  inactiveTrackColor: Colors.white.withOpacity(0.08),
                  thumbColor: widget.disabled ? Colors.grey[700] : Colors.white,
                  thumbShape: RoundSliderThumbShape(
                    enabledThumbRadius: _isHovering ? 9 : 7,
                    elevation: _isHovering ? 4 : 2,
                  ),
                  overlayShape: const RoundSliderOverlayShape(
                    overlayRadius: 20,
                  ),
                  overlayColor: VoiceSettingsTheme.accent.withOpacity(0.1),
                ),
                child: Slider(
                  value: widget.value,
                  min: widget.min,
                  max: widget.max,
                  onChanged: widget.disabled ? null : widget.onChanged,
                ),
              ),
            ),
          ),
          if (widget.suffix != null) ...[
            const SizedBox(width: 12),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.05),
                borderRadius: BorderRadius.circular(6),
              ),
              child: Text(
                widget.suffix!,
                style: GoogleFonts.inter(
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                  color: widget.disabled
                      ? VoiceSettingsTheme.textTertiary
                      : VoiceSettingsTheme.textSecondary,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

// --- Test Mic Button ---
class TestMicButton extends StatefulWidget {
  final VoidCallback onPressed;

  const TestMicButton({super.key, required this.onPressed});

  @override
  State<TestMicButton> createState() => _TestMicButtonState();
}

class _TestMicButtonState extends State<TestMicButton>
    with SingleTickerProviderStateMixin {
  bool _isTesting = false;
  late AnimationController _pulseController;
  late Animation<double> _pulseAnimation;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1000),
    );
    _pulseAnimation = Tween<double>(begin: 1.0, end: 1.1).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _pulseController.dispose();
    super.dispose();
  }

  void _toggleTest() {
    setState(() {
      _isTesting = !_isTesting;
      if (_isTesting) {
        _pulseController.repeat(reverse: true);
      } else {
        _pulseController.stop();
        _pulseController.reset();
      }
    });
    widget.onPressed();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: _toggleTest,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(30),
          gradient: LinearGradient(
            colors: _isTesting
                ? [const Color(0xFF34D058), const Color(0xFF28A745)]
                : [const Color(0xFF4A90E2), const Color(0xFF357ABD)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          boxShadow: [
            BoxShadow(
              color: (_isTesting ? Colors.green : Colors.blue).withOpacity(0.3),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            ScaleTransition(
              scale: _pulseAnimation,
              child: Icon(
                _isTesting ? Icons.graphic_eq : Icons.mic,
                color: Colors.white,
                size: 20,
              ),
            ),
            const SizedBox(width: 10),
            Text(
              _isTesting ? 'Stop Test' : 'Test Mic',
              style: GoogleFonts.inter(
                fontWeight: FontWeight.w600,
                color: Colors.white,
                fontSize: 14,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// --- Read Only Wrapper ---
class ReadOnlyWrapper extends StatelessWidget {
  final Widget child;
  final bool isReadOnly;
  final String? tooltip;

  const ReadOnlyWrapper({
    super.key,
    required this.child,
    this.isReadOnly = false,
    this.tooltip,
  });

  @override
  Widget build(BuildContext context) {
    if (!isReadOnly) return child;

    return Tooltip(
      message: tooltip ?? 'Feature coming soon',
      child: Opacity(
        opacity: 0.6,
        child: IgnorePointer(
          child: Row(
            children: [
              Expanded(child: child),
              const SizedBox(width: 12),
              Icon(
                Icons.lock_outline,
                color: VoiceSettingsTheme.textTertiary,
                size: 18,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// --- Section Group Layout ---
class SettingsGroup extends StatefulWidget {
  final String title;
  final String? description;
  final List<Widget> children;
  final Widget? trailing;

  const SettingsGroup({
    super.key,
    required this.title,
    this.description,
    required this.children,
    this.trailing,
  });

  @override
  State<SettingsGroup> createState() => _SettingsGroupState();
}

class _SettingsGroupState extends State<SettingsGroup> {
  bool _isHovering = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => _isHovering = true),
      onExit: (_) => setState(() => _isHovering = false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: VoiceSettingsTheme.surface, // Surface
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: _isHovering
                ? Colors.white.withOpacity(0.12)
                : Colors.white.withOpacity(0.06),
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(_isHovering ? 0.25 : 0.15),
              blurRadius: 16,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        widget.title,
                        style: GoogleFonts.outfit(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: VoiceSettingsTheme.textPrimary,
                        ),
                      ),
                      if (widget.description != null) ...[
                        const SizedBox(height: 4),
                        Text(
                          widget.description!,
                          style: GoogleFonts.inter(
                            fontSize: 13,
                            color: VoiceSettingsTheme.textSecondary,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                if (widget.trailing != null) widget.trailing!,
              ],
            ),
            if (widget.children.isNotEmpty) ...[
              const SizedBox(height: 24),
              ...widget.children,
            ],
          ],
        ),
      ),
    );
  }
}
