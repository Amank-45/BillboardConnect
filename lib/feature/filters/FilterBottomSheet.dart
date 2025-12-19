import 'package:billboards/feature/filters/filter_notifier.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class FilterBottomSheet extends ConsumerWidget {
  const FilterBottomSheet({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final filterState = ref.watch(filterNotifierProvider);
    final filterNotifier = ref.read(filterNotifierProvider.notifier);

    // Default range, e.g., 0 to 500,000
    RangeValues currentRange = filterState.priceRange ?? const RangeValues(0, 500000);

    return Padding(
      padding: const EdgeInsets.all(20.0),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text('Filter By Price', style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 20),
          RangeSlider(
            values: currentRange,
            min: 0,
            max: 1000000, // Max price
            divisions: 40,
            labels: RangeLabels(
              currentRange.start.round().toString(),
              currentRange.end.round().toString(),
            ),
            onChanged: (RangeValues values) {

              filterNotifier.setPriceRange(values);
            },
          ),
          const SizedBox(height: 20),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              TextButton(onPressed: () => filterNotifier.clearFilters(), child: const Text("Clear All")),
              ElevatedButton(onPressed: () => Navigator.pop(context), child: const Text("Apply")),
            ],
          )
        ],
      ),
    );
  }
}