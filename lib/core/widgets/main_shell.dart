import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_lena/features/chat/presentation/widgets/chat_history_sidebar.dart';
import 'package:flutter_lena/features/tasks/presentation/widgets/tasks_sidebar.dart';
import 'package:flutter_lena/shared/styles/app_spacing.dart';
import 'package:flutter_lena/shared/styles/app_typography.dart';
import 'sidebar_provider.dart';

/// The primary shell of the application.
///
/// It acts as a wrapper around all main screens, providing:
/// 1. A persistent Primary Navigation Rail (Leftmost).
/// 2. A context-aware Secondary Sidebar (Middle) that changes content based on the active route.
/// 3. The main content area (Right).
///
/// This component manages the state of the sidebar (expanded/collapsed) and
/// handles the routing logic for highlighting active navigation items.
class MainShell extends ConsumerStatefulWidget {
  /// The main content widget to display.
  final Widget child;

  const MainShell({super.key, required this.child});

  @override
  ConsumerState<MainShell> createState() => _MainShellState();
}

class _MainShellState extends ConsumerState<MainShell> {
  // Sidebar state
  bool _isLogoHovered = false;

  @override
  Widget build(BuildContext context) {
    // Get the current location to determine active states
    final location = GoRouterState.of(context).uri.toString();
    final isSidebarOpen = ref.watch(sidebarProvider);

    // Determine which secondary sidebar to show based on route prefix
    Widget? secondarySidebar;
    if (location.startsWith('/chat') || location == '/welcome') {
      secondarySidebar = const ChatHistorySidebar();
    } else if (location.startsWith('/memory')) {
      secondarySidebar = const _MemorySidebar();
    } else if (location.startsWith('/settings')) {
      secondarySidebar = const _SettingsSidebar();
    } else if (location.startsWith('/tasks')) {
      secondarySidebar = const TasksSidebar();
    }

    // Force sidebar open if switching main sections, or respect user toggle?
    // For now, we respect the user toggle state.

    return Scaffold(
      body: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // ---------------------------------------------------------
          // 1. Primary Navigation Rail (Always Visible)
          // ---------------------------------------------------------
          Container(
            width: 70,
            color: const Color(0xFF0F1115), // Very dark rail background
            child: Column(
              children: [
                const SizedBox(height: 20),
                // --- App Logo ---
                MouseRegion(
                  onEnter: (_) => setState(() => _isLogoHovered = true),
                  onExit: (_) => setState(() => _isLogoHovered = false),
                  cursor: SystemMouseCursors.click,
                  child: GestureDetector(
                    onTap: !isSidebarOpen
                        ? () => ref.read(sidebarProvider.notifier).open()
                        : null,
                    child: Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: const Color(0xFFE91E63), // Brand Color
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          AnimatedOpacity(
                            duration: const Duration(milliseconds: 200),
                            opacity: (_isLogoHovered && !isSidebarOpen)
                                ? 0.0
                                : 1.0,
                            child: Text(
                              'L',
                              style: AppTypography.h2.copyWith(
                                color: Colors.white,
                              ),
                            ),
                          ),
                          if (!isSidebarOpen)
                            AnimatedOpacity(
                              duration: const Duration(milliseconds: 200),
                              opacity: _isLogoHovered ? 1.0 : 0.0,
                              child: const Icon(
                                Icons.keyboard_double_arrow_right,
                                color: Colors.white,
                                size: 24,
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 32),

                // --- Nav Items ---
                _RailItem(
                  icon: Icons.chat_bubble_outline,
                  tooltip: 'Chat',
                  isActive:
                      location.startsWith('/chat') || location == '/welcome',
                  onTap: () => context.go('/welcome'),
                ),
                AppSpacing.vMd,
                _RailItem(
                  icon: Icons.check_circle_outline,
                  tooltip: 'Tasks',
                  isActive: location.startsWith('/tasks'),
                  onTap: () => context.go('/tasks'),
                ),
                AppSpacing.vMd,
                _RailItem(
                  icon: Icons.psychology,
                  tooltip: 'Memory',
                  isActive: location.startsWith('/memory'),
                  onTap: () => context.go('/memory'),
                ),

                const Spacer(),

                _RailItem(
                  icon: Icons.settings_outlined,
                  tooltip: 'Settings',
                  isActive: location.startsWith('/settings'),
                  onTap: () => context.go('/settings/general'),
                ),
                AppSpacing.vMd,

                // --- User Profile ---
                Container(
                  margin: const EdgeInsets.only(bottom: 24),
                  child: const CircleAvatar(
                    radius: 16,
                    backgroundColor: Colors.grey,
                    child: Icon(Icons.person, size: 20, color: Colors.white),
                  ),
                ),
              ],
            ),
          ),

          // ---------------------------------------------------------
          // 2. Secondary Sidebar (Contextual & Collapsible)
          // ---------------------------------------------------------
          if (secondarySidebar != null)
            AnimatedContainer(
              duration: const Duration(milliseconds: 300),
              curve: Curves.easeInOut,
              width: isSidebarOpen ? 250 : 0,
              child: ClipRect(
                child: OverflowBox(
                  minWidth: 250,
                  maxWidth: 250,
                  alignment: Alignment.topLeft,
                  child: Container(
                    decoration: BoxDecoration(
                      color: const Color(0xFF16181D), // Sidebar Background
                      border: Border(
                        right: BorderSide(
                          color: Colors.white.withOpacity(0.05),
                          width: 1,
                        ),
                      ),
                    ),
                    // No Stack here anymore. The Sidebar widget is responsible for layout.
                    child: SafeArea(
                      child: RepaintBoundary(
                        child: AnimatedSwitcher(
                          duration: const Duration(milliseconds: 300),
                          layoutBuilder: (currentChild, previousChildren) {
                            return Stack(
                              fit: StackFit.expand,
                              alignment: Alignment.topLeft,
                              children: [
                                ...previousChildren,
                                if (currentChild != null) currentChild,
                              ],
                            );
                          },
                          child: KeyedSubtree(
                            key: ValueKey(secondarySidebar.runtimeType),
                            child: secondarySidebar,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),

          // ---------------------------------------------------------
          // 3. Main Content Area
          // ---------------------------------------------------------
          Expanded(child: RepaintBoundary(child: widget.child)),
        ],
      ),
    );
  }
}

/// A button item in the primary navigation rail.
class _RailItem extends StatelessWidget {
  final IconData icon;
  final bool isActive;
  final VoidCallback onTap;
  final String tooltip;

  const _RailItem({
    required this.icon,
    required this.isActive,
    required this.onTap,
    required this.tooltip,
  });

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      waitDuration: const Duration(milliseconds: 500),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          width: 44,
          height: 44,
          decoration: isActive
              ? BoxDecoration(
                  color: const Color(0xFF3B82F6), // Active Blue
                  borderRadius: BorderRadius.circular(12),
                )
              : null,
          child: Icon(
            icon,
            color: isActive ? Colors.white : Colors.grey,
            size: 24,
          ),
        ),
      ),
    );
  }
}

/// The Memory sidebar content.
class _MemorySidebar extends ConsumerStatefulWidget {
  const _MemorySidebar();

  @override
  ConsumerState<_MemorySidebar> createState() => _MemorySidebarState();
}

class _MemorySidebarState extends ConsumerState<_MemorySidebar> {
  // TODO: Move this state to a Riverpod provider for persistence
  bool _filtersExpanded = false;

  // TODO: Use a provider to track active filter/section
  String _activeSection = 'All Memories';

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: AppSpacing.mdAll,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Memory',
                style: AppTypography.h3.copyWith(color: Colors.white),
              ),
              // Added Collapse Button here
              IconButton(
                icon: const Icon(
                  Icons.keyboard_double_arrow_left,
                  color: Colors.grey,
                  size: 20,
                ),
                onPressed: () => ref.read(sidebarProvider.notifier).toggle(),
                tooltip: 'Collapse',
              ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: Colors.black.withOpacity(0.3),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: Colors.white.withOpacity(0.05)),
            ),
            child: Row(
              children: [
                const Icon(Icons.search, color: Colors.grey, size: 18),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Search memories...',
                    style: AppTypography.bodySm.copyWith(
                      color: Colors.grey[600],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        AppSpacing.vMd,

        // Navigation Items
        _SidebarNavItem(
          icon: Icons.layers,
          label: 'All Memories',
          count: 124, // Placeholder count
          isActive: _activeSection == 'All Memories',
          onTap: () => setState(() => _activeSection = 'All Memories'),
        ),
        _SidebarNavItem(
          icon: Icons.star_border,
          label: 'Favorites',
          isActive: _activeSection == 'Favorites',
          onTap: () => setState(() => _activeSection = 'Favorites'),
        ),
        _SidebarNavItem(
          icon: Icons.access_time,
          label: 'Recent',
          isActive: _activeSection == 'Recent',
          onTap: () => setState(() => _activeSection = 'Recent'),
        ),

        const Padding(
          padding: EdgeInsets.fromLTRB(16, 24, 16, 8),
          child: Text(
            'SMART COLLECTIONS',
            style: AppTypography.label, // Using our standardized label style
          ),
        ),

        _SidebarNavItem(
          icon: Icons.error_outline,
          label: 'High Importance',
          color: Colors.redAccent,
          isActive: _activeSection == 'High Importance',
          onTap: () => setState(() => _activeSection = 'High Importance'),
        ),
        _SidebarNavItem(
          icon: Icons.sync,
          label: 'Frequently Referenced',
          color: Colors.blueAccent,
          isActive: _activeSection == 'Frequently Referenced',
          onTap: () => setState(() => _activeSection = 'Frequently Referenced'),
        ),
        _SidebarNavItem(
          icon: Icons.help_outline,
          label: 'Low Confidence',
          color: Colors.orangeAccent,
          isActive: _activeSection == 'Low Confidence',
          onTap: () => setState(() => _activeSection = 'Low Confidence'),
        ),
        _SidebarNavItem(
          icon: Icons.edit_note,
          label: 'Needs Review',
          color: Colors.greenAccent,
          isActive: _activeSection == 'Needs Review',
          onTap: () => setState(() => _activeSection = 'Needs Review'),
        ),

        // Filters Section
        const SizedBox(height: 8),
        InkWell(
          onTap: () {
            setState(() {
              _filtersExpanded = !_filtersExpanded;
            });
          },
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
            child: Row(
              children: [
                Icon(
                  _filtersExpanded
                      ? Icons.keyboard_arrow_down
                      : Icons.keyboard_arrow_right,
                  color: Colors.grey,
                  size: 16,
                ),
                const SizedBox(width: 4),
                const Text('FILTERS', style: AppTypography.label),
              ],
            ),
          ),
        ),
        if (_filtersExpanded) ...[
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Relevance',
                  style: AppTypography.bodySm.copyWith(color: Colors.grey[400]),
                ),
                const SizedBox(height: 4),
                SliderTheme(
                  data: SliderThemeData(
                    activeTrackColor: const Color(0xFF10B981),
                    inactiveTrackColor: Colors.grey[800],
                    thumbColor: const Color(0xFF10B981),
                    trackHeight: 2,
                  ),
                  child: Slider(value: 0.5, onChanged: (value) {}),
                ),
                const SizedBox(height: 12),
                Text(
                  'Recency',
                  style: AppTypography.bodySm.copyWith(color: Colors.grey[400]),
                ),
                const SizedBox(height: 4),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.black.withOpacity(0.3),
                    borderRadius: BorderRadius.circular(6),
                    border: Border.all(color: Colors.white.withOpacity(0.05)),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'All time',
                        style: AppTypography.bodySm.copyWith(
                          color: Colors.grey[400],
                        ),
                      ),
                      Icon(
                        Icons.arrow_drop_down,
                        color: Colors.grey[600],
                        size: 18,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  'Memory Type',
                  style: AppTypography.bodySm.copyWith(color: Colors.grey[400]),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: [
                    _FilterChip(label: 'Fact'),
                    _FilterChip(label: 'Preference'),
                    _FilterChip(label: 'Habit'),
                    _FilterChip(label: 'Goal'),
                  ],
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }
}

/// The Settings sidebar content.
class _SettingsSidebar extends StatelessWidget {
  const _SettingsSidebar();

  @override
  Widget build(BuildContext context) {
    // Current route location to highlight active item
    final location = GoRouterState.of(context).uri.toString();

    // Helper to check if a route is active
    bool isRouteActive(String route) {
      if (route == '/settings/general' && location == '/settings') return true;
      return location.startsWith(route);
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: AppSpacing.mdAll,
          child: Text(
            'Settings',
            style: AppTypography.h3.copyWith(color: Colors.white),
          ),
        ),
        _SidebarNavItem(
          icon: Icons.tune,
          label: 'General',
          isActive: isRouteActive('/settings/general'),
          onTap: () => context.go('/settings/general'),
        ),
        _SidebarNavItem(
          icon: Icons.palette_outlined,
          label: 'Appearance',
          isActive: isRouteActive('/settings/appearance'),
          onTap: () => context.go('/settings/appearance'),
        ),
        _SidebarNavItem(
          icon: Icons.psychology_outlined,
          label: 'Intelligence',
          isActive: isRouteActive('/settings/intelligence'),
          onTap: () => context.go('/settings/intelligence'),
        ),
        _SidebarNavItem(
          icon: Icons.key,
          label: 'API Keys',
          isActive: isRouteActive('/settings/api-keys'),
          onTap: () => context.go('/settings/api-keys'),
        ),
        _SidebarNavItem(
          icon: Icons.memory,
          label: 'Memory & Personality',
          isActive: isRouteActive('/settings/memory'),
          onTap: () => context.go('/settings/memory'),
        ),
        _SidebarNavItem(
          icon: Icons.auto_awesome,
          label: 'Automation',
          isActive: isRouteActive('/settings/automation'),
          onTap: () => context.go('/settings/automation'),
        ),
        _SidebarNavItem(
          icon: Icons.graphic_eq, // Updated icon to represent both
          label: 'Voice & Audio',
          isActive: isRouteActive('/settings/voice'),
          onTap: () => context.go('/settings/voice'),
        ),
        _SidebarNavItem(
          icon: Icons.info_outline,
          label: 'About',
          isActive: isRouteActive('/settings/about'),
          onTap: () => context.go('/settings/about'),
        ),
        _SidebarNavItem(
          icon: Icons.bug_report,
          label: 'Developer',
          isActive: isRouteActive('/settings/developer'),
          onTap: () => context.go('/settings/developer'),
        ),
      ],
    );
  }
}

/// A generic navigation item for secondary sidebars.
class _SidebarNavItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final int? count;
  final bool isActive;
  final Color? color;
  final VoidCallback onTap;

  const _SidebarNavItem({
    required this.icon,
    required this.label,
    required this.onTap,
    this.count,
    this.isActive = false,
    this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: isActive
          ? BoxDecoration(
              color: const Color(
                0xFF3B82F6,
              ).withValues(alpha: 0.1), // Blue Active Background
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
          color: color ?? (isActive ? const Color(0xFF3B82F6) : Colors.grey),
        ),
        title: Text(
          label,
          style: AppTypography.bodyMd.copyWith(
            color: isActive ? Colors.white : Colors.grey[400],
            fontWeight: isActive ? FontWeight.w600 : FontWeight.normal,
          ),
        ),
        trailing: count != null
            ? Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color: isActive
                      ? const Color(0xFF3B82F6)
                      : Colors.white.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  count.toString(),
                  style: TextStyle(
                    fontSize: 10,
                    color: isActive ? Colors.white : Colors.grey,
                  ),
                ),
              )
            : null,
        onTap: onTap,
      ),
    );
  }
}

/// A chip used for filtering in sidebars.
class _FilterChip extends StatelessWidget {
  final String label;

  const _FilterChip({required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.3),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.white.withValues(alpha: 0.1)),
      ),
      child: Text(
        label,
        style: AppTypography.bodySm.copyWith(
          color: Colors.grey[400],
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }
}
