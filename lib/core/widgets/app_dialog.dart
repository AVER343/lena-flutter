import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../shared/styles/app_spacing.dart';
import 'app_button.dart';
import 'app_card.dart';

class AppDialog extends StatelessWidget {
  final String title;
  final String message;
  final String confirmText;
  final String? cancelText;
  final bool isDanger;
  final VoidCallback onConfirm;
  final VoidCallback? onCancel;

  const AppDialog({
    super.key,
    required this.title,
    required this.message,
    this.confirmText = 'Confirm',
    this.cancelText,
    this.isDanger = false,
    required this.onConfirm,
    this.onCancel,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Center(
      child:
          Material(
                color: Colors.transparent,
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 400),
                  child: AppCard(
                    hasBorder: true,
                    padding: AppSpacing.lgAll,
                    backgroundColor: colorScheme.surface,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          title,
                          style: theme.textTheme.headlineSmall?.copyWith(
                            fontWeight: FontWeight.bold,
                            color: colorScheme.onSurface,
                          ),
                        ),
                        SizedBox(height: AppSpacing.sm),
                        Text(
                          message,
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: colorScheme.onSurfaceVariant,
                          ),
                        ),
                        const SizedBox(height: AppSpacing.lg),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            if (cancelText != null) ...[
                              AppButton(
                                label: cancelText!,
                                variant: ButtonVariant.ghost,
                                onPressed:
                                    onCancel ??
                                    () => Navigator.of(context).pop(),
                                size: ButtonSize.md,
                              ),
                              const SizedBox(width: AppSpacing.sm),
                            ],
                            AppButton(
                              label: confirmText,
                              variant: isDanger
                                  ? ButtonVariant.danger
                                  : ButtonVariant
                                        .primary, // Using primary for confirm if not danger
                              onPressed: onConfirm,
                              size: ButtonSize.md,
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              )
              .animate()
              .fade(duration: 200.ms)
              .scale(
                begin: const Offset(0.95, 0.95),
                end: const Offset(1, 1),
                duration: 200.ms,
                curve: Curves.easeOut,
              ),
    );
  }
}
