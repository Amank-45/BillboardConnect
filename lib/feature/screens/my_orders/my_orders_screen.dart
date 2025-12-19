
import 'package:billboards/feature/screens/my_orders/OrderDetailsScreen.dart';
import 'package:billboards/feature/screens/my_orders/my_orders_notifier.dart';
import 'package:billboards/ui/widgets/colors.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';


class MyOrdersScreen extends ConsumerStatefulWidget {
  const MyOrdersScreen({super.key});

  @override
  ConsumerState<MyOrdersScreen> createState() => _MyOrdersScreenState();
}

class _MyOrdersScreenState extends ConsumerState<MyOrdersScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;


  final List<String> _filters = ['all', 'pending', 'confirmed', 'canceled'];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: _filters.length, vsync: this);


    _tabController.addListener(() {

      if (!_tabController.indexIsChanging) {
        final newFilter = _filters[_tabController.index];

        ref.read(myOrdersNotifierProvider.notifier).setFilter(newFilter);
      }
    });
  }

  @override
  void dispose() {

    _tabController.dispose();
    super.dispose();
  }


  Widget _getStatusChip(String status) {
    Color chipColor;
    String statusText;
    IconData iconData;

    switch (status.toLowerCase()) {
      case 'confirmed':
        chipColor = AppColors.success;
        statusText = 'Confirmed';
        iconData = Icons.check_circle;
        break;
      case 'pending':
        chipColor = AppColors.primary;
        statusText = 'Pending';
        iconData = Icons.hourglass_top;
        break;
      case 'canceled':
      case 'rejected':
        chipColor = AppColors.error;
        statusText = 'Canceled';
        iconData = Icons.cancel;
        break;
      default:
        chipColor = Colors.grey;
        statusText = 'Unknown';
        iconData = Icons.help_outline;
    }

    return Chip(
      avatar: Icon(iconData, color: AppColors.surface, size: 18),
      label: Text(statusText, style: const TextStyle(color: AppColors.surface, fontWeight: FontWeight.bold)),
      backgroundColor: chipColor,
      padding: const EdgeInsets.symmetric(horizontal: 8.0, vertical: 4.0),
    );
  }

  @override
  Widget build(BuildContext context) {

    final ordersState = ref.watch(myOrdersNotifierProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('My Orders'),
        backgroundColor: AppColors.primary,
        bottom: TabBar(
          controller: _tabController,
          labelColor: AppColors.surface,
          unselectedLabelColor: AppColors.surface,
          indicatorColor: AppColors.surface,
          indicatorWeight: 3.0,
          isScrollable: false,
          tabs: const [
            Tab(text: 'All'),
            Tab(text: 'Pending'),
            Tab(text: 'Confirmed'),
            Tab(text: 'Canceled'),
          ],
        ),
      ),
      body: ordersState.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, stack) => Center(child: Text('Error: ${err.toString()}')),
        data: (orders) {
          if (orders.isEmpty) {
            return RefreshIndicator(
              onRefresh: () => ref.refresh(myOrdersNotifierProvider.future),
              child: const Center(
                child: Padding(
                  padding: EdgeInsets.all(20.0),
                  child: Text(
                    'No orders found in this category.',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 18, color: Colors.grey),
                  ),
                ),
              ),
            );
          }

          return RefreshIndicator(
            onRefresh: () => ref.refresh(myOrdersNotifierProvider.future),
            child: ListView.builder(
              padding: const EdgeInsets.all(8.0),
              itemCount: orders.length,
              itemBuilder: (context, index) {
                final order = orders[index];
                final orderId = order['orderId'] ?? 'N/A';
                final status = order['status'] ?? 'unknown';
                final orderDate = (order['orderDate'] as Timestamp).toDate();
                final total = (order['orderTotal'] ?? 0.0).toDouble();
                final firstItemName = (order['orderItems'] as List).isNotEmpty
                    ? (order['orderItems'][0]['billboardName'] ?? 'Billboard')
                    : 'Billboard';

                return Card(
                  margin: const EdgeInsets.symmetric(vertical: 8.0, horizontal: 8.0),
                  elevation: 3,
                  shadowColor: Colors.black.withOpacity(0.1),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(12),
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => OrderDetailsScreen(orderId: order['orderId']),
                        ),
                      );
                    },
                    child: Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                'Order #${orderId.substring(0, 6)}...',
                                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                              ),
                              _getStatusChip(status),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Text(
                            firstItemName,
                            style: TextStyle(fontSize: 15, color: Colors.grey.shade700),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const Divider(height: 24),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text('Placed on: ${DateFormat('d MMM, yyyy').format(orderDate)}'),
                              Text(
                                NumberFormat.currency(locale: 'en_PK', symbol: 'PKR ', decimalDigits: 0).format(total),
                                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: AppColors.primary),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
          );
        },
      ),
    );
  }
}