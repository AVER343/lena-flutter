import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import '../../domain/entities/memory.dart';
import '../controllers/memory_providers.dart';
import 'package:flutter_lena/core/widgets/app_button.dart';
import 'package:flutter_lena/core/widgets/app_card.dart';
import 'package:flutter_lena/core/widgets/app_input.dart';
import 'package:flutter_lena/core/widgets/app_dialog.dart';
import 'package:flutter_lena/core/utils/dialogs.dart';
import 'package:flutter_lena/shared/styles/app_spacing.dart';

class MemoryScreen extends ConsumerStatefulWidget {
  const MemoryScreen({super.key});

  @override
  ConsumerState<MemoryScreen> createState() => _MemoryScreenState();
}

class _MemoryScreenState extends ConsumerState<MemoryScreen> {
  final TextEditingController _searchController = TextEditingController();
  final TextEditingController _addMemoryController = TextEditingController();
  MemoryType _selectedType = MemoryType.fact;

  @override
  void dispose() {
    _searchController.dispose();
    _addMemoryController.dispose();
    super.dispose();
  }

  void _addMemory() async {
    final content = _addMemoryController.text.trim();
    if (content.isEmpty) return;

    try {
      await ref
          .read(memoryListProvider.notifier)
          .addMemory(content, _selectedType);
      _addMemoryController.clear();
      if (mounted) {
        Navigator.of(context).pop(); // Close add dialog if open
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Memory added successfully')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Failed to add memory: $e')));
      }
    }
  }

  void _confirmDelete(String id) async {
    final confirmed = await showConfirmDialog(
      context,
      title: 'Delete Memory',
      message: 'Are you sure you want to delete this memory?',
      isDanger: true,
      confirmText: 'Delete',
    );

    if (confirmed) {
      try {
        await ref.read(memoryListProvider.notifier).deleteMemory(id);
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Failed to delete memory: $e')),
          );
        }
      }
    }
  }

  void _showAddMemoryDialog() {
    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) => AppDialog(
          title: 'Add New Memory',
          message: 'Teach Lena something new...',
          confirmText: 'Save Memory',
          cancelText: 'Cancel',
          onConfirm: _addMemory,
          onCancel: () => Navigator.of(context).pop(),
          // Custom content inside dialog not supported by AppDialog directly as is,
          // but we can use a custom dialog or enhance AppDialog.
          // For now, let's just show a custom dialog using AppCard style manually or standard Dialog
          // We'll use a standard Dialog with AppCard content for form inputs
        ),
      ),
    );
    // Re-implementing with custom dialog for form inputs since AppDialog is simple
    // Actually, let's build a proper AddMemoryDialog widget eventually.
    // For this pass, I will implement a quick custom dialog here.
  }

  // Replaced _showAddMemoryDialog with a proper implementation below

  @override
  Widget build(BuildContext context) {
    final memoriesAsync = ref.watch(memoryListProvider);
    final filter = ref.watch(memoryFilterProvider);
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Memory',
          style: GoogleFonts.outfit(fontWeight: FontWeight.w600),
        ),
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.go('/welcome'),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: () {
              showDialog(
                context: context,
                builder: (context) => _AddMemoryDialog(
                  controller: _addMemoryController,
                  initialType: _selectedType,
                  onSave: (content, type) {
                    _addMemoryController.text = content;
                    _selectedType = type;
                    _addMemory();
                    Navigator.of(context).pop();
                  },
                ),
              );
            },
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: memoriesAsync.when(
              data: (memories) {
                final filteredMemories = memories.where((m) {
                  if (filter.query.isNotEmpty &&
                      !m.content.toLowerCase().contains(
                        filter.query.toLowerCase(),
                      )) {
                    return false;
                  }
                  if (filter.selectedTypes.isNotEmpty &&
                      !filter.selectedTypes.contains(m.type)) {
                    return false;
                  }
                  if (m.importance < filter.minImportance) {
                    return false;
                  }
                  return true;
                }).toList();

                if (filteredMemories.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.psychology_alt,
                          size: 64,
                          color: colorScheme.outline,
                        ),
                        const SizedBox(height: 16),
                        Text(
                          filter.query.isNotEmpty ||
                                  filter.selectedTypes.isNotEmpty
                              ? 'No matching memories'
                              : 'No memories yet',
                          style: theme.textTheme.bodyLarge?.copyWith(
                            color: colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  );
                }

                return ListView.builder(
                  padding: AppSpacing.mdAll,
                  itemCount: filteredMemories.length,
                  itemBuilder: (context, index) {
                    final memory = filteredMemories[index];
                    return Padding(
                      padding: const EdgeInsets.only(bottom: AppSpacing.md),
                      child:
                          AppCard(
                                onTap: () {}, // Detail view?
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceBetween,
                                      children: [
                                        Chip(
                                          label: Text(
                                            memory.type.name.toUpperCase(),
                                            style: const TextStyle(
                                              fontSize: 10,
                                              fontWeight: FontWeight.bold,
                                            ),
                                          ),
                                          backgroundColor:
                                              colorScheme.secondary,
                                          labelPadding:
                                              const EdgeInsets.symmetric(
                                                horizontal: 4,
                                                vertical: -4,
                                              ),
                                          visualDensity: VisualDensity.compact,
                                          side: BorderSide.none,
                                          shape: RoundedRectangleBorder(
                                            borderRadius: BorderRadius.circular(
                                              4,
                                            ),
                                          ),
                                        ),
                                        IconButton(
                                          icon: const Icon(
                                            Icons.delete_outline,
                                            size: 20,
                                          ),
                                          color: colorScheme.error,
                                          onPressed: () =>
                                              _confirmDelete(memory.id),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: AppSpacing.sm),
                                    Text(
                                      memory.content,
                                      style: theme.textTheme.bodyLarge,
                                    ),
                                    const SizedBox(height: AppSpacing.sm),
                                    Text(
                                      DateFormat.yMMMd().add_jm().format(
                                        memory.createdAt,
                                      ),
                                      style: theme.textTheme.labelSmall
                                          ?.copyWith(
                                            color: colorScheme.onSurfaceVariant,
                                          ),
                                    ),
                                  ],
                                ),
                              )
                              .animate()
                              .fadeIn(duration: 300.ms)
                              .slideY(begin: 0.1, end: 0, duration: 300.ms),
                    );
                  },
                );
              },
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (err, stack) => Center(child: Text('Error: $err')),
            ),
          ),
        ],
      ),
    );
  }
}

class _AddMemoryDialog extends StatefulWidget {
  final TextEditingController controller;
  final MemoryType initialType;
  final Function(String, MemoryType) onSave;

  const _AddMemoryDialog({
    required this.controller,
    required this.initialType,
    required this.onSave,
  });

  @override
  State<_AddMemoryDialog> createState() => _AddMemoryDialogState();
}

class _AddMemoryDialogState extends State<_AddMemoryDialog> {
  late MemoryType _type;

  @override
  void initState() {
    super.initState();
    _type = widget.initialType;
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.transparent,
      child: AppCard(
        hasBorder: true,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'Add Memory',
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: AppSpacing.md),
            AppInput(
              label: 'Content',
              placeholder: 'e.g. User likes sushi...',
              controller: widget.controller,
            ),
            const SizedBox(height: AppSpacing.md),
            const Text('Type'),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              children: MemoryType.values.map((type) {
                final isSelected = _type == type;
                return ChoiceChip(
                  label: Text(type.name),
                  selected: isSelected,
                  onSelected: (selected) {
                    if (selected) setState(() => _type = type);
                  },
                );
              }).toList(),
            ),
            const SizedBox(height: AppSpacing.lg),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                AppButton(
                  label: 'Cancel',
                  variant: ButtonVariant.ghost,
                  onPressed: () => Navigator.pop(context),
                ),
                const SizedBox(width: 8),
                AppButton(
                  label: 'Save',
                  onPressed: () => widget.onSave(widget.controller.text, _type),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
