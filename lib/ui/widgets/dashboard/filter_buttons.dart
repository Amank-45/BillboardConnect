import 'package:billboards/feature/filters/filter_notifier.dart';
import 'package:billboards/ui/views/home/home_screen.dart'; // sortOptionProvider ke liye
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

// Isko ConsumerWidget bana dein
class FilterButtons extends ConsumerWidget {
  final VoidCallback onSortPressed;
  final VoidCallback onFilterPressed;
  final VoidCallback onAllPressed;

  const FilterButtons({
    super.key,
    required this.onSortPressed,
    required this.onFilterPressed,
    required this.onAllPressed,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // --- YEH HAI ASAL CHANGE ---
    // Providers ko direct yahin par watch karein
    final isSortActive = ref.watch(sortOptionProvider) != SortOption.latest;
    final isFilterActive = ref.watch(filterNotifierProvider).isFilterActive;
    final searchQuery = ref.watch(searchQueryProvider);
    final isAllSelected = !isSortActive && !isFilterActive && searchQuery.isEmpty;


    print("--- FilterButtons Rebuilding --- isAllSelected: $isAllSelected"); // Debugging

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Row(
        children: [
          // "All" button
          ElevatedButton(
            onPressed: isAllSelected ? null : onAllPressed,
            style: ElevatedButton.styleFrom(
              elevation: 2,
              backgroundColor: isAllSelected ? const Color(0xFFE25326) : Colors.white,
              foregroundColor: isAllSelected ? Colors.white :  Colors.grey.shade700,
              side: BorderSide(color: isAllSelected ? Colors.transparent : Colors.grey.shade300),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
            ),
            child: const Text('All'),
          ),

          const Spacer(),

          // Sort aur Filter buttons
          _buildActionButton(text: 'Sort', icon: Icons.sort, onPressed: onSortPressed, isActive: isSortActive),
          const Spacer(),
          _buildActionButton(text: 'Filter', icon: Icons.filter_list, onPressed: onFilterPressed, isActive: isFilterActive),
        ],
      ),
    );
  }

  // Action buttons (Sort/Filter) ke liye helper widget
  Widget _buildActionButton({
    required String text,
    required IconData icon,
    required VoidCallback onPressed,
    required bool isActive,
  }) {
    if (isActive) {
      return ElevatedButton.icon(
        onPressed: onPressed,
        icon: Icon(icon, size: 20, color: Colors.white),
        label: Text(text),
        style: ElevatedButton.styleFrom(
          backgroundColor: const Color(0xFFE25326),
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        ),
      );
    }
    return OutlinedButton.icon(
      onPressed: onPressed,
      icon: Icon(icon, size: 20),
      label: Text(text),
      style: OutlinedButton.styleFrom(
        foregroundColor: Colors.grey.shade700,
        side: BorderSide(color: Colors.grey.shade300),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      ),
    );
  }
}