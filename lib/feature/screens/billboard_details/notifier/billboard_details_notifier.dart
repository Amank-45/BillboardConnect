import 'package:billboards/feature/screens/cart/notifier/cart_notifier.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:billboards/feature/service/firebase_service.dart';

@immutable
class BillboardDetailsState {
  final List<DateTimeRange> bookedDateRanges;
  final String mainImageUrl;
  final String? thumbnailImageUrl;

  final DateTime? rangeStart;
  final DateTime? rangeEnd;

  final bool isRangeSelected;
  final String availabilityMessage;
  final bool isLoading;

  const BillboardDetailsState({
    this.bookedDateRanges = const [],
    required this.mainImageUrl,
    this.thumbnailImageUrl,
    this.rangeStart,
    this.rangeEnd,
    this.isRangeSelected = false,
    this.availabilityMessage = "Please select a start date.",
    this.isLoading = false,
  });

  BillboardDetailsState copyWith({
    List<DateTimeRange>? bookedDateRanges,
    String? mainImageUrl,
    String? thumbnailImageUrl,
    DateTime? rangeStart,
    DateTime? rangeEnd,
    bool? isRangeSelected,
    String? availabilityMessage,
    bool? isLoading,
  }) {
    return BillboardDetailsState(
      bookedDateRanges: bookedDateRanges ?? this.bookedDateRanges,
      mainImageUrl: mainImageUrl ?? this.mainImageUrl,
      thumbnailImageUrl: thumbnailImageUrl ?? this.thumbnailImageUrl,
      rangeStart: rangeStart ?? this.rangeStart,
      rangeEnd: rangeEnd ?? this.rangeEnd,
      isRangeSelected: isRangeSelected ?? this.isRangeSelected,
      availabilityMessage: availabilityMessage ?? this.availabilityMessage,
      isLoading: isLoading ?? this.isLoading,
    );
  }
}

class BillboardDetailsNotifier extends StateNotifier<BillboardDetailsState> {
  final FirebaseService _firebaseService;
  final String _billboardId;
  final Map<String, dynamic> _billboardData;
  final Ref _ref;

  BillboardDetailsNotifier(this._firebaseService, this._billboardData,this._ref)
      : _billboardId = _billboardData['billboard_id'],
        super(BillboardDetailsState(
        mainImageUrl: _billboardData['image1_url'],
        thumbnailImageUrl: _billboardData['image2_url'],
      )) {
    _fetchBlockedDates();
  }

  Future<void> _fetchBlockedDates() async {
    // state = state.copyWith(isLoading: true);

    try {
      final List<DateTimeRange> ranges = await _firebaseService.fetchBlockedDateRanges(_billboardId);
      DateTime? lastEndDate;

      for (var range in ranges) {
        if (lastEndDate == null || range.end.isAfter(lastEndDate)) {
          lastEndDate = range.end;
        }
      }

      String message = "Select a start date to check availability.";

      if (lastEndDate != null && lastEndDate.isAfter(DateTime.now().subtract(const Duration(days: 1)))) {
        final nextAvailableDate = lastEndDate.add(const Duration(days: 1));
        message = "Next available from: ${nextAvailableDate.day}/${nextAvailableDate.month}/${nextAvailableDate.year}";
      }

      state = state.copyWith(
        bookedDateRanges: ranges,
        availabilityMessage: message,
        // isLoading: false // Loading ko band karein
      );

    } catch (e) {
      print("Error fetching blocked dates: $e");
      state = state.copyWith(
        availabilityMessage: "Error: Could not load booking data.",
      );
    }
  }
  void onRangeSelected(DateTime? start, DateTime? end) {
    if (start != null && end != null) {
      final checkEnd = end;
      for (var day = start; day.isBefore(checkEnd.add(const Duration(days: 1))); day = day.add(const Duration(days: 1))) {
        final isBooked = state.bookedDateRanges.any((range) =>
        (day.isAfter(range.start) || day.isAtSameMomentAs(range.start)) &&
            (day.isBefore(range.end) || day.isAtSameMomentAs(range.end)));

        if (isBooked) {
          state = state.copyWith(
            rangeStart: null,
            rangeEnd: null,
            isRangeSelected: false,
            availabilityMessage: "Error: Selected range includes a booked date. Please select again.",
          );
          return;
        }
      }
    }

    state = state.copyWith(
      rangeStart: start,
      rangeEnd: end,
      isRangeSelected: start != null && end != null,
      availabilityMessage: start != null && end != null
          ? "Range selected. Ready to add to cart."
          : "Please select an end date.",
    );
  }

  void swapImages() {
    if (state.thumbnailImageUrl == null) return;
    final currentMain = state.mainImageUrl;
    final currentThumb = state.thumbnailImageUrl;
    state = state.copyWith(mainImageUrl: currentThumb, thumbnailImageUrl: currentMain);
  }

  // BillboardDetailsNotifier ke andar

  Future<String> addToCart() async {
    final currentUserId = FirebaseAuth.instance.currentUser?.uid;
    if (currentUserId == null) return "Error: You are not logged in.";
    if (!state.isRangeSelected) return "Error: Please select a valid date range first.";

    final billboardOwnerId = _billboardData['user_id'];
    if (currentUserId == billboardOwnerId) {
      return "Error: You cannot book your own billboard.";
    }

    state = state.copyWith(isLoading: true);

    try {
      final currentCart = await _firebaseService.getCartItems(currentUserId);
      if (currentCart.isNotEmpty) {
        state = state.copyWith(isLoading: false);
        return "Error: Your cart is not empty. Please complete your previous booking first.";
      }

      final startDate = state.rangeStart!;
      final endDate = state.rangeEnd!;
      final totalDays = endDate.difference(startDate).inDays + 1;
      final pricePerDay = _billboardData['price_after_commission'] as num;
      final subtotal = totalDays * pricePerDay;

      Map<String, dynamic> cartItem = {
        'billboardId': _billboardId,
        'billboardName': _billboardData['name'],
        'image1_url': _billboardData['image1_url'],
        'startDate': Timestamp.fromDate(startDate),
        'endDate': Timestamp.fromDate(endDate),
        'totalDays': totalDays,
        'pricePerDay': pricePerDay,
        'subtotal': subtotal,
      };

      await _firebaseService.addToCart(currentUserId, cartItem);

      _ref.invalidate(cartNotifierProvider);


      state = state.copyWith(
        isLoading: false,
        rangeStart: null,
        rangeEnd: null,
        isRangeSelected: false,
        availabilityMessage: "Added to cart! Please proceed to checkout.",
      );
      return "Success: Billboard added to cart! Please checkout within 15 minutes.";

    } catch (e) {
      state = state.copyWith(isLoading: false);
      return "Error: Could not add to cart. $e";
    }
  }
}

final billboardDetailsNotifierProvider = StateNotifierProvider.autoDispose.family<
    BillboardDetailsNotifier,
    BillboardDetailsState,
    Map<String, dynamic>>((ref, billboard) {
  final firebaseService = FirebaseService();
  return BillboardDetailsNotifier(firebaseService, billboard, ref);
});