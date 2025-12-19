
import 'package:billboards/feature/screens/my_orders/my_orders_notifier.dart';
import 'package:billboards/feature/screens/cart/notifier/cart_notifier.dart';
import 'package:billboards/feature/service/firebase_service.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

// State class to hold UI state and controllers
@immutable
class CheckoutState {
  final bool isLoading;
  final bool agreeToTerms;
  final GlobalKey<FormState> formKey;
  final String selectedProvince;
  final TextEditingController fullName;
  final TextEditingController companyName;
  final TextEditingController streetAddress;
  final TextEditingController city;
  final TextEditingController pinCode;
  final TextEditingController phone;
  final TextEditingController email;
  final TextEditingController cardNumber;
  final TextEditingController expiryDate;
  final TextEditingController cvv;
  final TextEditingController cardHolderName;

  const CheckoutState({
    this.isLoading = false,
    this.agreeToTerms = false,
    this.selectedProvince = 'Sindh', // Default value
    required this.formKey,
    required this.fullName,
    required this.companyName,
    required this.streetAddress,
    required this.city,
    required this.pinCode,
    required this.phone,
    required this.email,
    required this.cardNumber,
    required this.expiryDate,
    required this.cvv,
    required this.cardHolderName,
  });

  CheckoutState copyWith({
    bool? isLoading,
    bool? agreeToTerms,
    String? selectedProvince,
  }) {
    return CheckoutState(
      isLoading: isLoading ?? this.isLoading,
      agreeToTerms: agreeToTerms ?? this.agreeToTerms,
      selectedProvince: selectedProvince ?? this.selectedProvince,
      formKey: formKey,
      fullName: fullName,
      companyName: companyName,
      streetAddress: streetAddress,
      city: city,
      pinCode: pinCode,
      phone: phone,
      email: email,
      cardNumber: cardNumber,
      expiryDate: expiryDate,
      cvv: cvv,
      cardHolderName: cardHolderName,
    );
  }
}

class CheckoutNotifier extends StateNotifier<CheckoutState> {
  final Ref _ref;
  final FirebaseService _firebaseService = FirebaseService();

  CheckoutNotifier(this._ref)
      : super(CheckoutState(
    formKey: GlobalKey<FormState>(),
    fullName: TextEditingController(),
    companyName: TextEditingController(),
    streetAddress: TextEditingController(),
    city: TextEditingController(),
    pinCode: TextEditingController(),
    phone: TextEditingController(),
    email: TextEditingController(),
    cardNumber: TextEditingController(),
    expiryDate: TextEditingController(),
    cvv: TextEditingController(),
    cardHolderName: TextEditingController(),
  ));

  void toggleTerms(bool value) {
    state = state.copyWith(agreeToTerms: value);
  }

  void setProvince(String province) {
    state = state.copyWith(selectedProvince: province);
  }

  Future<String?> placeOrder() async {
    final userId = FirebaseAuth.instance.currentUser?.uid;
    if (userId == null) return "User not logged in.";
    if (!state.formKey.currentState!.validate()) return "Please fill all required fields.";
    if (!state.agreeToTerms) return "Please agree to the terms and policy.";

    final cartItems = _ref.read(cartNotifierProvider).value ?? [];
    if (cartItems.isEmpty) return "Your cart is empty.";

    state = state.copyWith(isLoading: true);

    try {
      final orderItemsForDb = cartItems.map((item) => {
        'billboardId': item['billboardId'],
        'billboardName': item['billboardName'],
        'image1_url': item['image1_url'],
        'startDate': item['startDate'],
        'endDate': item['endDate'],
        'totalDays': item['totalDays'],
        'subtotal': item['subtotal'],
      }).toList();

      final orderTotal = cartItems.fold<double>(0, (sum, item) => sum + (item['subtotal'] ?? 0.0));

      String rawCardNumber = state.cardNumber.text;
      String last4Digits = rawCardNumber.length > 4 ? rawCardNumber.substring(rawCardNumber.length - 4) : "";

      final Map<String, dynamic> orderData = {
        'userId': userId,
        'orderDate': Timestamp.now(),
        'orderTotal': orderTotal,
        'status': 'pending',
        'orderItems': orderItemsForDb,
        'billingDetails': {
          'fullName': state.fullName.text,
          'companyName': state.companyName.text,
          'email': state.email.text,
          'phone': state.phone.text,
          'streetAddress': state.streetAddress.text,
          'city': state.city.text,
          'province': state.selectedProvince, // Dropdown se selected value
          'pinCode': state.pinCode.text,
        },
        'paymentDetails': {
          'paymentMethod': 'Simulated Card',
          'transactionId': 'txn_${DateTime.now().millisecondsSinceEpoch}',
          'paymentStatus': 'succeeded',
          'cardLast4Digits': last4Digits,
        }
      };

      await _firebaseService.createOrder(userId: userId, orderData: orderData);
      _ref.invalidate(myOrdersNotifierProvider);
      _ref.invalidate(cartNotifierProvider);

      state = state.copyWith(isLoading: false);
      return null;
    } catch (e) {
      state = state.copyWith(isLoading: false);
      return e.toString();
    }
  }

  @override
  void dispose() {
    state.fullName.dispose();
    state.companyName.dispose();
    state.streetAddress.dispose();
    state.city.dispose();
    state.pinCode.dispose();
    state.phone.dispose();
    state.email.dispose();
    state.cardNumber.dispose();
    state.expiryDate.dispose();
    state.cvv.dispose();
    state.cardHolderName.dispose();
    super.dispose();
  }
}

final checkoutNotifierProvider = StateNotifierProvider<CheckoutNotifier, CheckoutState>((ref) {
  return CheckoutNotifier(ref);
});