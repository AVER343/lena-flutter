import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:uuid/uuid.dart';
import 'package:flutter_lena/core/widgets/app_button.dart';
import 'package:flutter_lena/core/widgets/glass_container.dart';

const _uuid = Uuid();

class WelcomeScreen extends StatefulWidget {
  const WelcomeScreen({super.key});

  @override
  State<WelcomeScreen> createState() => _WelcomeScreenState();
}

class _WelcomeScreenState extends State<WelcomeScreen> {
  int _currentTipIndex = 0;
  Timer? _tipTimer;

  final List<Map<String, dynamic>> _tips = [
    {
      'title': 'Voice Activation',
      'message': 'Say "Hey LENA" to activate voice mode instantly',
      'icon': Icons.mic,
      'color': Color(0xFF6366F1),
    },
    {
      'title': 'Smart Memory',
      'message':
          'Your memories grow as we chat—I personalize based on your history',
      'icon': Icons.memory,
      'color': Color(0xFF10B981),
    },
    {
      'title': 'Adaptive Personas',
      'message':
          'Switch my persona anytime—friendly, professional, strict, mentor, or fun',
      'icon': Icons.person_outline,
      'color': Color(0xFFF59E0B),
    },
    {
      'title': 'Organized Conversations',
      'message': 'Start a new chat to organize conversations separately',
      'icon': Icons.chat_bubble_outline,
      'color': Color(0xFF8B5CF6),
    },
  ];

  @override
  void initState() {
    super.initState();
    _startTipRotation();
  }

  @override
  void dispose() {
    _tipTimer?.cancel();
    super.dispose();
  }

  void _startTipRotation() {
    _tipTimer = Timer.periodic(const Duration(seconds: 5), (timer) {
      setState(() {
        _currentTipIndex = (_currentTipIndex + 1) % _tips.length;
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Scaffold(
      body: Stack(
        children: [
          // 1. Shimmer Background
          Positioned.fill(
            child:
                Container(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: [
                            colorScheme.surface,
                            colorScheme.primary.withValues(alpha: 0.05),
                            colorScheme.secondary.withValues(alpha: 0.1),
                          ],
                        ),
                      ),
                    )
                    .animate(onPlay: (controller) => controller.repeat())
                    .shimmer(
                      duration: 8.seconds,
                      color: colorScheme.primary.withValues(alpha: 0.1),
                    ),
          ),

          // 4. Settings Button (Top Right)
          Positioned(
            top: 40,
            right: 24,
            child: IconButton(
              icon: Icon(Icons.settings_outlined, color: colorScheme.onSurface),
              onPressed: () => context.go('/settings/general'),
            ),
          ),

          Center(
            child: SingleChildScrollView(
              child: Padding(
                padding: const EdgeInsets.all(24.0),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 600),
                  child:
                      GlassContainer(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 40,
                              vertical: 48,
                            ),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                // 2. Floating Bot Icon
                                Container(
                                      width: 80,
                                      height: 80,
                                      decoration: BoxDecoration(
                                        shape: BoxShape.circle,
                                        gradient: LinearGradient(
                                          colors: [
                                            colorScheme.primary,
                                            colorScheme.primary.withValues(
                                              alpha: 0.7,
                                            ),
                                          ],
                                          begin: Alignment.topLeft,
                                          end: Alignment.bottomRight,
                                        ),
                                        boxShadow: [
                                          BoxShadow(
                                            color: colorScheme.primary
                                                .withValues(alpha: 0.3),
                                            blurRadius: 20,
                                            offset: const Offset(0, 10),
                                          ),
                                        ],
                                      ),
                                      child: Center(
                                        child: Text(
                                          'L',
                                          style: GoogleFonts.outfit(
                                            fontSize: 40,
                                            fontWeight: FontWeight.bold,
                                            color: Colors.white,
                                          ),
                                        ),
                                      ),
                                    )
                                    .animate(
                                      onPlay: (controller) =>
                                          controller.repeat(reverse: true),
                                    )
                                    .moveY(
                                      begin: 0,
                                      end: -10,
                                      duration: 3.seconds,
                                      curve: Curves.easeInOut,
                                    ),

                                const SizedBox(height: 32),

                                // Title & Subtitle
                                Text(
                                  'Welcome to LENA',
                                  style: GoogleFonts.outfit(
                                    fontSize: 32,
                                    fontWeight: FontWeight.bold,
                                    color: colorScheme.onSurface,
                                  ),
                                  textAlign: TextAlign.center,
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  'Your Personal AI Assistant',
                                  style: theme.textTheme.bodyLarge?.copyWith(
                                    color: colorScheme.onSurfaceVariant
                                        .withValues(alpha: 0.7),
                                  ),
                                  textAlign: TextAlign.center,
                                ),

                                const SizedBox(height: 48),

                                // 3. Rotating Tip Card
                                AnimatedSwitcher(
                                  duration: const Duration(milliseconds: 600),
                                  transitionBuilder:
                                      (
                                        Widget child,
                                        Animation<double> animation,
                                      ) {
                                        return FadeTransition(
                                          opacity: animation,
                                          child: SlideTransition(
                                            position: Tween<Offset>(
                                              begin: const Offset(0, 0.1),
                                              end: Offset.zero,
                                            ).animate(animation),
                                            child: child,
                                          ),
                                        );
                                      },
                                  child: Container(
                                    key: ValueKey<int>(_currentTipIndex),
                                    padding: const EdgeInsets.all(24),
                                    decoration: BoxDecoration(
                                      color: colorScheme.surface,
                                      borderRadius: BorderRadius.circular(16),
                                      border: Border.all(
                                        color: colorScheme.outline.withValues(
                                          alpha: 0.5,
                                        ),
                                      ),
                                      boxShadow: [
                                        BoxShadow(
                                          color: Colors.black.withValues(
                                            alpha: 0.05,
                                          ),
                                          blurRadius: 10,
                                          offset: const Offset(0, 4),
                                        ),
                                      ],
                                    ),
                                    child: Row(
                                      children: [
                                        Container(
                                          padding: const EdgeInsets.all(12),
                                          decoration: BoxDecoration(
                                            color:
                                                (_tips[_currentTipIndex]['color']
                                                        as Color)
                                                    .withValues(alpha: 0.1),
                                            borderRadius: BorderRadius.circular(
                                              12,
                                            ),
                                          ),
                                          child: Icon(
                                            _tips[_currentTipIndex]['icon']
                                                as IconData,
                                            color:
                                                _tips[_currentTipIndex]['color']
                                                    as Color,
                                            size: 24,
                                          ),
                                        ),
                                        const SizedBox(width: 16),
                                        Expanded(
                                          child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              Text(
                                                _tips[_currentTipIndex]['title']
                                                    as String,
                                                style: theme
                                                    .textTheme
                                                    .titleMedium
                                                    ?.copyWith(
                                                      fontWeight:
                                                          FontWeight.bold,
                                                    ),
                                              ),
                                              const SizedBox(height: 4),
                                              Text(
                                                _tips[_currentTipIndex]['message']
                                                    as String,
                                                style: theme
                                                    .textTheme
                                                    .bodyMedium
                                                    ?.copyWith(
                                                      color: colorScheme
                                                          .onSurfaceVariant,
                                                    ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),

                                const SizedBox(height: 24),

                                // Carousel Indicators
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: List.generate(_tips.length, (
                                    index,
                                  ) {
                                    final isActive = index == _currentTipIndex;
                                    return AnimatedContainer(
                                      duration: const Duration(
                                        milliseconds: 300,
                                      ),
                                      margin: const EdgeInsets.symmetric(
                                        horizontal: 4,
                                      ),
                                      width: isActive ? 24 : 8,
                                      height: 8,
                                      decoration: BoxDecoration(
                                        color: isActive
                                            ? colorScheme.primary
                                            : colorScheme.onSurfaceVariant
                                                  .withValues(alpha: 0.2),
                                        borderRadius: BorderRadius.circular(4),
                                      ),
                                    );
                                  }),
                                ),

                                const SizedBox(height: 48),

                                // Actions
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    AppButton(
                                      label: 'Start Chat',
                                      onPressed: () {
                                        // Generate a new conversation ID
                                        final conversationId = _uuid.v4();
                                        context.go('/chat/$conversationId');
                                      },
                                      size: ButtonSize.lg,
                                    ),
                                    const SizedBox(width: 16),
                                    AppButton(
                                      label: 'Memory',
                                      variant: ButtonVariant.secondary,
                                      icon: Icons.memory,
                                      onPressed: () {
                                        context.go('/memory');
                                      },
                                      size: ButtonSize.lg,
                                    ),
                                  ],
                                ),

                                const SizedBox(height: 32),

                                // Quick Tips
                                Text(
                                  '⌘N New   ⌘K Command   ⌘M Memory',
                                  style: theme.textTheme.bodySmall?.copyWith(
                                    color: colorScheme.onSurfaceVariant
                                        .withValues(alpha: 0.7),
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ],
                            ),
                          )
                          .animate()
                          .scale(duration: 400.ms, curve: Curves.easeOutBack)
                          .fadeIn(duration: 400.ms),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
