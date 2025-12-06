import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_lena/core/widgets/sidebar_provider.dart';
import '../controllers/tasks_provider.dart';

class TasksSidebar extends ConsumerWidget {
  const TasksSidebar({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final currentFilter = ref.watch(tasksFilterProvider);
    final notifier = ref.read(tasksFilterProvider.notifier);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Tasks',
                style: GoogleFonts.outfit(
                  color: Colors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                ),
              ),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  IconButton(
                    icon: const Icon(
                      Icons.add_circle_outline,
                      color: Colors.grey,
                      size: 20,
                    ),
                    onPressed: () {
                      // Trigger create task modal via provider or callback?
                    },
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
        _SidebarNavItem(
          icon: Icons.inbox,
          label: 'Inbox',
          isActive: currentFilter == TaskFilterType.inbox,
          onTap: () => notifier.setFilter(TaskFilterType.inbox),
        ),
        _SidebarNavItem(
          icon: Icons.calendar_today,
          label: 'Today',
          isActive: currentFilter == TaskFilterType.today,
          onTap: () => notifier.setFilter(TaskFilterType.today),
        ),
        _SidebarNavItem(
          icon: Icons.bolt,
          label: 'Suggestions',
          isActive: currentFilter == TaskFilterType.suggestions,
          onTap: () => notifier.setFilter(TaskFilterType.suggestions),
        ),
        _SidebarNavItem(
          icon: Icons.check_circle_outline,
          label: 'Completed',
          isActive: currentFilter == TaskFilterType.completed,
          onTap: () => notifier.setFilter(TaskFilterType.completed),
        ),
        const Padding(
          padding: EdgeInsets.fromLTRB(16, 24, 16, 8),
          child: Text(
            'PROJECTS',
            style: TextStyle(
              color: Colors.grey,
              fontSize: 10,
              fontWeight: FontWeight.bold,
              letterSpacing: 1,
            ),
          ),
        ),
        _SidebarNavItem(
          icon: Icons.tag,
          label: 'Website Redesign',
          isActive: false, // Placeholder
          onTap: () {},
        ),
        _SidebarNavItem(
          icon: Icons.tag,
          label: 'Mobile App',
          isActive: false,
          onTap: () {},
        ),
      ],
    );
  }
}

class _SidebarNavItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool isActive;
  final VoidCallback onTap;

  const _SidebarNavItem({
    required this.icon,
    required this.label,
    required this.isActive,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
        decoration: isActive
            ? BoxDecoration(
                color: const Color(0xFF10B981).withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(6),
              )
            : null,
        child: ListTile(
          horizontalTitleGap: 8,
          dense: true,
          visualDensity: const VisualDensity(vertical: -2),
          leading: Icon(
            icon,
            size: 18,
            color: isActive ? const Color(0xFF10B981) : Colors.grey,
          ),
          title: Text(
            label,
            style: TextStyle(
              color: isActive ? Colors.white : Colors.grey[400],
              fontSize: 13,
              fontWeight: isActive ? FontWeight.w600 : FontWeight.normal,
            ),
          ),
        ),
      ),
    );
  }
}
