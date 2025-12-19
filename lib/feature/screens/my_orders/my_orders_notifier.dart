import 'package:billboards/feature/service/firebase_service.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final orderFilterProvider = StateProvider<String>((ref) => 'all');

class MyOrdersNotifier extends AutoDisposeAsyncNotifier<List<Map<String, dynamic>>> {
  @override
  Future<List<Map<String, dynamic>>> build() async {
    final userId = FirebaseAuth.instance.currentUser?.uid;
    if (userId == null) {
      throw Exception("User not logged in");
    }


    final filter = ref.watch(orderFilterProvider);


    final allOrders = await FirebaseService().fetchOrdersForUser(userId);


    if (filter == 'all') {
      return allOrders;
    }


    return allOrders.where((order) => order['status'] == filter).toList();
  }


  void setFilter(String newFilter) {


    ref.read(orderFilterProvider.notifier).state = newFilter;
  }
}


final myOrdersNotifierProvider =
AsyncNotifierProvider.autoDispose<MyOrdersNotifier, List<Map<String, dynamic>>>(() {
  return MyOrdersNotifier();
});