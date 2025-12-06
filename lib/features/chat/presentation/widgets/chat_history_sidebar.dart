import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_lena/core/widgets/app_button.dart';
import 'package:flutter_lena/shared/styles/app_spacing.dart';
import 'package:flutter_lena/shared/styles/app_typography.dart';
import 'package:flutter_lena/core/widgets/sidebar_provider.dart';
import 'package:flutter_lena/core/widgets/async_value_widget.dart';
import '../controllers/chat_providers.dart';
import '../../domain/entities/conversation.dart';

/// A sidebar widget that displays the list of past conversations.
///
/// It groups conversations by date (Today, Yesterday, etc.) and provides
/// search functionality.
class ChatHistorySidebar extends ConsumerStatefulWidget {
  const ChatHistorySidebar({super.key});

  @override
  ConsumerState<ChatHistorySidebar> createState() => _ChatHistorySidebarState();
}

class _ChatHistorySidebarState extends ConsumerState<ChatHistorySidebar> {
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    _searchController.addListener(() {
      setState(() {
        _searchQuery = _searchController.text.toLowerCase();
      });
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  /// Groups conversations based on their updated timestamp.
  Map<String, List<Conversation>> _groupConversations(
    List<Conversation> conversations,
  ) {
    final grouped = <String, List<Conversation>>{
      'Today': [],
      'Yesterday': [],
      'Previous 7 Days': [],
      'Older': [],
    };

    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final yesterday = today.subtract(const Duration(days: 1));
    final lastWeek = today.subtract(const Duration(days: 7));

    for (final conversation in conversations) {
      if (_searchQuery.isNotEmpty &&
          !conversation.title.toLowerCase().contains(_searchQuery)) {
        continue;
      }

      final date = conversation.updatedAt;
      final dateOnly = DateTime(date.year, date.month, date.day);

      if (dateOnly == today) {
        grouped['Today']!.add(conversation);
      } else if (dateOnly == yesterday) {
        grouped['Yesterday']!.add(conversation);
      } else if (dateOnly.isAfter(lastWeek)) {
        grouped['Previous 7 Days']!.add(conversation);
      } else {
        grouped['Older']!.add(conversation);
      }
    }

    // Remove empty groups
    grouped.removeWhere((key, value) => value.isEmpty);
    return grouped;
  }

  void _deleteConversation(BuildContext context, String id) {
    showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Chat?'),
        content: const Text(
          'This will permanently delete the conversation history.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            onPressed: () {
              ref.read(chatHistoryProvider.notifier).deleteConversation(id);
              Navigator.pop(context);
              // If current chat, navigate away
              final location = GoRouterState.of(context).uri.toString();
              if (location == '/chat/$id') {
                context.go('/welcome');
              }
            },
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final chatHistoryAsync = ref.watch(chatHistoryProvider);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Header
        Padding(
          padding: AppSpacing.mdAll,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'History',
                style: AppTypography.h3.copyWith(color: Colors.white),
              ),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  IconButton(
                    icon: const Icon(
                      Icons.edit_square,
                      color: Colors.grey,
                      size: 20,
                    ),
                    onPressed: () => context.go('/welcome'),
                    tooltip: 'New Chat',
                  ),
                  IconButton(
                    icon: const Icon(
                      Icons.keyboard_double_arrow_left,
                      color: Colors.grey,
                      size: 20,
                    ),
                    onPressed: () =>
                        ref.read(sidebarProvider.notifier).toggle(),
                    tooltip: 'Collapse',
                  ),
                ],
              ),
            ],
          ),
        ),

        // New Chat Button
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
          child: AppButton(
            label: 'New Chat',
            icon: Icons.add,
            isFullWidth: true,
            onPressed: () => context.go('/welcome'),
          ),
        ),
        AppSpacing.vMd,

        // Search
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            decoration: BoxDecoration(
              color: Colors.black.withOpacity(0.3),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: Colors.white.withOpacity(0.05)),
            ),
            child: TextField(
              controller: _searchController,
              style: AppTypography.bodySm.copyWith(color: Colors.white),
              decoration: InputDecoration(
                icon: const Icon(Icons.search, color: Colors.grey, size: 18),
                hintText: 'Search history...',
                hintStyle: AppTypography.bodySm.copyWith(
                  color: Colors.grey[600],
                ),
                border: InputBorder.none,
                isDense: true,
                contentPadding: const EdgeInsets.symmetric(vertical: 12),
              ),
            ),
          ),
        ),
        AppSpacing.vMd,

        // List
        Expanded(
          child: AsyncValueWidget<List<Conversation>>(
            value: chatHistoryAsync,
            data: (conversations) {
              final groups = _groupConversations(conversations);

              if (conversations.isEmpty) {
                return _buildEmptyState();
              }

              if (groups.isEmpty && _searchQuery.isNotEmpty) {
                return Center(
                  child: Text(
                    'No matches found',
                    style: AppTypography.bodyMd.copyWith(color: Colors.grey),
                  ),
                );
              }

              return ListView.builder(
                padding: const EdgeInsets.symmetric(horizontal: 8),
                itemCount: groups.length,
                itemBuilder: (context, index) {
                  final groupName = groups.keys.elementAt(index);
                  final groupConversations = groups[groupName]!;

                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Padding(
                        padding: const EdgeInsets.fromLTRB(12, 16, 12, 8),
                        child: Text(
                          groupName.toUpperCase(),
                          style: AppTypography.label.copyWith(
                            color: Colors.grey,
                            letterSpacing: 1,
                          ),
                        ),
                      ),
                      ...groupConversations.map((conversation) {
                        final location = GoRouterState.of(
                          context,
                        ).uri.toString();
                        final isActive = location == '/chat/${conversation.id}';
                        return _SidebarNavItem(
                          conversation: conversation,
                          isActive: isActive,
                          onDelete: () =>
                              _deleteConversation(context, conversation.id),
                        );
                      }),
                    ],
                  );
                },
              );
            },
            onRetry: () => ref.refresh(chatHistoryProvider),
          ),
        ),
      ],
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.access_time, color: Colors.grey, size: 32),
          AppSpacing.vSm,
          Text(
            'No conversations yet',
            style: AppTypography.bodyMd.copyWith(
              color: Colors.grey[400],
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Start a new chat to begin',
            style: AppTypography.bodySm.copyWith(color: Colors.grey[600]),
          ),
        ],
      ),
    );
  }
}

class _SidebarNavItem extends StatelessWidget {
  final Conversation conversation;
  final bool isActive;
  final VoidCallback onDelete;

  const _SidebarNavItem({
    required this.conversation,
    required this.isActive,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onSecondaryTapUp: (details) {
        showMenu(
          context: context,
          position: RelativeRect.fromLTRB(
            details.globalPosition.dx,
            details.globalPosition.dy,
            details.globalPosition.dx,
            details.globalPosition.dy,
          ),
          items: [
            const PopupMenuItem(
              value: 'rename',
              child: Row(
                children: [
                  Icon(Icons.edit, size: 16, color: Colors.grey),
                  SizedBox(width: 8),
                  Text('Rename'),
                ],
              ),
            ),
            PopupMenuItem(
              value: 'delete',
              onTap: onDelete,
              child: const Row(
                children: [
                  Icon(Icons.delete, size: 16, color: Colors.redAccent),
                  SizedBox(width: 8),
                  Text('Delete', style: TextStyle(color: Colors.redAccent)),
                ],
              ),
            ),
          ],
        );
      },
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
        decoration: isActive
            ? BoxDecoration(
                color: const Color(0xFF10B981).withOpacity(0.1),
                borderRadius: BorderRadius.circular(6),
              )
            : null,
        child: ListTile(
          horizontalTitleGap: 8,
          dense: true,
          contentPadding: const EdgeInsets.symmetric(horizontal: 8),
          visualDensity: const VisualDensity(vertical: -2),
          leading: Icon(
            Icons.chat_bubble_outline,
            size: 18,
            color: isActive ? const Color(0xFF10B981) : Colors.grey,
          ),
          title: Text(
            conversation.title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTypography.bodySm.copyWith(
              color: isActive ? Colors.white : Colors.grey[400],
              fontWeight: isActive ? FontWeight.w600 : FontWeight.normal,
            ),
          ),
          trailing: isActive
              ? IconButton(
                  icon: const Icon(Icons.more_horiz, size: 16),
                  color: Colors.white54,
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(),
                  onPressed: () {
                    // Show context menu programmatically or on standard tap
                    // For now relying on secondary tap (right click)
                  },
                )
              : null,
          onTap: () => context.go('/chat/${conversation.id}'),
        ),
      ),
    );
  }
}
