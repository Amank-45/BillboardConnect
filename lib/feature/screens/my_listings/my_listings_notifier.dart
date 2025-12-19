import 'package:billboards/feature/service/firebase_service.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

// AsyncNotifier
class MyListingsNotifier extends AutoDisposeAsyncNotifier<List<Map<String, dynamic>>> {


  @override
  Future<List<Map<String, dynamic>>> build() async {
    final userId = FirebaseAuth.instance.currentUser?.uid;
    if (userId == null) {
      throw Exception("User not logged in");
    }
    // Firebase
    return FirebaseService().fetchBillboardsForUser(userId);
  }

  // Billboard
  Future<void> deleteBillboard(String billboardId) async {
    state = const AsyncValue.loading();


    state = await AsyncValue.guard(() async {
      await FirebaseService().deleteBillboard(billboardId);

      return build();
    });
  }
}

// Provider
final myListingsNotifierProvider =
AsyncNotifierProvider.autoDispose<MyListingsNotifier, List<Map<String, dynamic>>>(() {
  return MyListingsNotifier();
});