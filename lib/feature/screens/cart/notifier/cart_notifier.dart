import 'package:billboards/feature/service/firebase_service.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class CartNotifier extends AsyncNotifier<List<Map<String, dynamic>>> {
  late FirebaseService _firebaseService;
  late String? _userId;

  @override
  Future<List<Map<String, dynamic>>> build() async {
    _firebaseService = FirebaseService();
    _userId = FirebaseAuth.instance.currentUser?.uid;

    if (_userId == null) {
      throw Exception("User is not logged in.");
    }
    return _firebaseService.getCartItems(_userId!);
  }

  Future<void> removeItem() async {
    if (_userId == null) return;

    state = const AsyncValue.loading();

    state = await AsyncValue.guard(() async {
      await _firebaseService.removeFromCart(_userId!);
      return [];
    });
  }
}

final cartNotifierProvider =
AsyncNotifierProvider<CartNotifier, List<Map<String, dynamic>>>(() {
  return CartNotifier();
});