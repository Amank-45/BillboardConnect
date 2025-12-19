import 'package:billboards/feature/providers/loading_provider.dart';
import 'package:billboards/ui/widgets/colors.dart';
import 'package:billboards/ui/widgets/dashboard/appbar.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

class OrderDetailsScreen extends ConsumerWidget {
  final String orderId;

  const OrderDetailsScreen({super.key, required this.orderId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {

    final orderAsyncValue = ref.watch(orderDetailsProvider(orderId));

    return Scaffold(
      appBar: CustomAppBar(title: 'Order History'),
      body: orderAsyncValue.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, stack) => Center(child: Text('Error: ${err.toString()}')),
        data: (orderData) {
          final String status = orderData['status'] ?? 'N/A';
          final Timestamp orderDate = orderData['orderDate'];
          final billingDetails = orderData['billingDetails'] as Map<String, dynamic>;
          final orderItems = orderData['orderItems'] as List<dynamic>;

          return SingleChildScrollView(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(child: Text("Order ID $orderId")),
                _buildStatusCard(status, orderDate),
                const SizedBox(height: 24),

                Text("Order Items", style: Theme.of(context).textTheme.headlineSmall),
                const SizedBox(height: 8),
                ListView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: orderItems.length,
                  itemBuilder: (context, index) {
                    return _buildOrderItemCard(orderItems[index]);
                  },
                ),
                const SizedBox(height: 24),


                Text("Billing Address", style: Theme.of(context).textTheme.headlineSmall),
                const SizedBox(height: 8),
                _buildDetailsCard(billingDetails),

              ],
            ),
          );
        },
      ),
    );
  }

  // Helper Widgets
  Widget _buildStatusCard(String status, Timestamp date) {
    return Card(
      child: ListTile(
        leading: Icon(
          status == 'confirmed' ? Icons.check_circle : Icons.hourglass_top,
          color: status == 'confirmed' ? AppColors.success : AppColors.primary,
        ),
        title: Text("Status: ${status.toUpperCase()}", style: const TextStyle(fontWeight: FontWeight.bold)),
        subtitle: Text("Placed on: ${DateFormat('d MMMM yyyy').format(date.toDate())}"),
      ),
    );
  }

  Widget _buildOrderItemCard(Map<String, dynamic> item) {
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 8),
      child: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: Image.network(
                item['image1_url'] ?? 'https://via.placeholder.com/80',
                width: 80,
                height: 80,
                fit: BoxFit.cover,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(item['billboardName'] ?? 'N/A', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                  const SizedBox(height: 4),
                  Text("Days: ${item['totalDays']}"),
                  const SizedBox(height: 4),
                  Text("Price: ${item['subtotal']} PKR", style: const TextStyle(fontWeight: FontWeight.w500)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDetailsCard(Map<String, dynamic> details) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(details['fullName'] ?? '', style: const TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 4),
            Text(details['streetAddress'] ?? ''),
            Text('${details['city'] ?? ''}, ${details['province'] ?? ''}'),
            const SizedBox(height: 8),
            Text('Email: ${details['email'] ?? ''}'),
            Text('Phone: ${details['phone'] ?? ''}'),
          ],
        ),
      ),
    );
  }
}