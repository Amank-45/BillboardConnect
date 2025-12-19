import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';


@immutable
class FilterState {
  final RangeValues? priceRange; // e.g., 50k - 200k

  // final List<String> selectedCities;

  const FilterState({this.priceRange});


  bool get isFilterActive => priceRange != null;


  FilterState copyWith({RangeValues? priceRange}) {
    return FilterState(
      priceRange: priceRange ?? this.priceRange,
    );
  }
}

// StateNotifier
class FilterNotifier extends StateNotifier<FilterState> {
  FilterNotifier() : super(const FilterState());

  void setPriceRange(RangeValues newRange) {
    state = state.copyWith(priceRange: newRange);
  }

  void clearFilters() {
    state = const FilterState(); // Sab kuch reset kar do
  }
}

// Provider
final filterNotifierProvider = StateNotifierProvider<FilterNotifier, FilterState>((ref) {
  return FilterNotifier();
});