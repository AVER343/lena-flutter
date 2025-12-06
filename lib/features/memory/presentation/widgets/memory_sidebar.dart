import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import '../controllers/memory_providers.dart';
import '../../domain/entities/memory.dart';

class MemorySidebar extends ConsumerStatefulWidget {
  const MemorySidebar({super.key});

  @override
  ConsumerState<MemorySidebar> createState() => _MemorySidebarState();
}

class _MemorySidebarState extends ConsumerState<MemorySidebar> {
  final _searchController = TextEditingController();
  bool _filtersExpanded = true;

  @override
  void initState() {
    super.initState();
    _searchController.addListener(() {
      ref.read(memoryFilterProvider.notifier).setQuery(_searchController.text);
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final filter = ref.watch(memoryFilterProvider);
    final notifier = ref.read(memoryFilterProvider.notifier);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Memory',
                style: GoogleFonts.outfit(
                  color: Colors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const Icon(Icons.more_vert, color: Colors.grey, size: 20),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            decoration: BoxDecoration(
              color: Colors.black.withOpacity(0.3),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: Colors.white.withOpacity(0.05)),
            ),
            child: TextField(
              controller: _searchController,
              style: const TextStyle(color: Colors.white, fontSize: 13),
              decoration: InputDecoration(
                icon: const Icon(Icons.search, color: Colors.grey, size: 18),
                hintText: 'Search memories...',
                hintStyle: TextStyle(color: Colors.grey[600], fontSize: 13),
                border: InputBorder.none,
                isDense: true,
                contentPadding: const EdgeInsets.symmetric(vertical: 12),
              ),
            ),
          ),
        ),
        const SizedBox(height: 16),
        _SidebarNavItem(
          icon: Icons.layers,
          label: 'All Memories',
          isActive: filter.selectedTypes.isEmpty && filter.query.isEmpty,
          onTap: () {
            // Clear filters
            notifier.setQuery('');
            _searchController.clear();
            // Reset types?
          },
        ),
        _SidebarNavItem(
          icon: Icons.star_border,
          label: 'Favorites',
          isActive: false, // Placeholder
          onTap: () {},
        ),
        _SidebarNavItem(icon: Icons.access_time, label: 'Recent', onTap: () {}),

        const Padding(
          padding: EdgeInsets.fromLTRB(16, 24, 16, 8),
          child: Text(
            'SMART COLLECTIONS',
            style: TextStyle(
              color: Colors.grey,
              fontSize: 10,
              fontWeight: FontWeight.bold,
              letterSpacing: 1,
            ),
          ),
        ),
        _SidebarNavItem(
          icon: Icons.error_outline,
          label: 'High Importance',
          color: Colors.redAccent,
          onTap: () {},
        ),

        // ... other collections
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
                const Text(
                  'FILTERS',
                  style: TextStyle(
                    color: Colors.grey,
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 1,
                  ),
                ),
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
                  style: TextStyle(
                    color: Colors.grey[400],
                    fontSize: 11,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 4),
                SliderTheme(
                  data: SliderThemeData(
                    activeTrackColor: const Color(0xFF10B981),
                    inactiveTrackColor: Colors.grey[800],
                    thumbColor: const Color(0xFF10B981),
                    trackHeight: 2,
                    thumbShape: const RoundSliderThumbShape(
                      enabledThumbRadius: 6,
                    ),
                    overlayShape: const RoundSliderOverlayShape(
                      overlayRadius: 14,
                    ),
                  ),
                  child: Slider(
                    value: filter.minImportance.toDouble(),
                    min: 0,
                    max: 5,
                    divisions: 5,
                    label: filter.minImportance.toString(),
                    onChanged: (value) {
                      notifier.setMinImportance(value.toInt());
                    },
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  'Memory Type',
                  style: TextStyle(
                    color: Colors.grey[400],
                    fontSize: 11,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: [
                    for (final type in MemoryType.values)
                      _FilterChip(
                        label: type.name.toUpperCase(),
                        isSelected: filter.selectedTypes.contains(type),
                        onTap: () => notifier.toggleType(type),
                      ),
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

class _SidebarNavItem extends StatelessWidget {
  // ... Copy implementation
  final IconData icon;
  final String label;
  final bool isActive;
  final Color? color;
  final VoidCallback onTap;

  const _SidebarNavItem({
    required this.icon,
    required this.label,
    this.isActive = false,
    this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(6),
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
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
            icon,
            size: 18,
            color: color ?? (isActive ? const Color(0xFF10B981) : Colors.grey),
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

class _FilterChip extends StatelessWidget {
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  const _FilterChip({
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: isSelected
              ? const Color(0xFF10B981).withOpacity(0.2)
              : Colors.black.withOpacity(0.3),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isSelected
                ? const Color(0xFF10B981)
                : Colors.white.withOpacity(0.1),
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: isSelected ? const Color(0xFF10B981) : Colors.grey[400],
            fontSize: 10,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }
}
