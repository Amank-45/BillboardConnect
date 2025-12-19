
import 'package:billboards/feature/screens/cart/notifier/cart_notifier.dart';
import 'package:billboards/feature/screens/checkout/view/checkout_screen.dart';
import 'package:billboards/ui/widgets/buttons.dart';
import 'package:billboards/ui/widgets/colors.dart';
import 'package:billboards/ui/widgets/dashboard/appbar.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

class CartScreen extends ConsumerWidget {
  const CartScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final cartState = ref.watch(cartNotifierProvider);

    return Scaffold(
      appBar: CustomAppBar(title: 'ADD TO CART'),
      body: cartState.when(
        loading: () => const Center(child: CircularProgressIndicator()),

        error: (err, stack) => Center(child: Text('Error: ${err.toString()}')),

        data: (cartItems) {
          if (cartItems.isEmpty) {
            return const Center(
              child: Text(
                "Your cart is empty!",
                style: TextStyle(fontSize: 18, color: Colors.grey),
              ),
            );
          }

          final item = cartItems.first;

          if (item['addedAt'] != null) {
            final addedAt = (item['addedAt'] as Timestamp).toDate();

            if (DateTime.now().difference(addedAt).inMinutes > 15) {

              WidgetsBinding.instance.addPostFrameCallback((_) {
                ref.read(cartNotifierProvider.notifier).removeItem();
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text("Item removed from cart due to inactivity.")),
                );
              });

              return const Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.timer_off_outlined, size: 60, color: Colors.grey),
                      SizedBox(height: 16),
                      Text("Cart item has expired.", style: TextStyle(fontSize: 18, color: Colors.grey)),
                    ],
                  )
              );
            }
          }
          final double subtotal = (item['subtotal'] ?? 0.0).toDouble();

          return SingleChildScrollView(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              children: [
                _buildCartItem(context, ref, item),
                const SizedBox(height: 24),
                _buildCartTotals(context, subtotal),
              ],
            ),
          );
        },
      ),
    );
  }

  // Cart Item UI
  Widget _buildCartItem(BuildContext context, WidgetRef ref, Map<String, dynamic> item) {
    final DateTime startDate = (item['startDate'] as Timestamp).toDate();
    final DateTime endDate = (item['endDate'] as Timestamp).toDate();
    final String bookingDate =
        "${DateFormat('d MMM yyyy').format(startDate)} - ${DateFormat('d MMM yyyy').format(endDate)}";

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(10),
        boxShadow: [BoxShadow(color: Colors.grey.withOpacity(0.2), blurRadius: 5)],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: Image.network(
              item['image1_url'] ?? 'https://via.placeholder.com/150',
              width: double.infinity,
              height: 150,
              fit: BoxFit.cover,
            ),
          ),
          const SizedBox(height: 12),
          _buildDetailRow("Billboard", item['billboardName'] ?? 'N/A'),
          _buildDetailRow("Booking Dates", bookingDate),
          _buildDetailRow("Total Days", (item['totalDays'] ?? 0).toString()),
          _buildDetailRow("Price per Day", "${(item['pricePerDay'] ?? 0.0).toStringAsFixed(0)} PKR"),
          const Divider(height: 20),
          _buildDetailRow("Subtotal", "${(item['subtotal'] ?? 0.0).toStringAsFixed(0)} PKR", isBold: true),
          const SizedBox(height: 10),
          Center(
            child: TextButton.icon(
              onPressed: () {
                ref.read(cartNotifierProvider.notifier).removeItem();
              },
              icon: const Icon(Icons.delete_outline, color:AppColors.error),
              label: const Text("Remove", style: TextStyle(color: AppColors.error)),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCartTotals(BuildContext context, double subtotal) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(10),
        boxShadow: [BoxShadow(color: Colors.grey.withOpacity(0.2), blurRadius: 5)],
      ),
      child: Column(
        children: [
          _buildDetailRow("Subtotal", "${subtotal.toStringAsFixed(0)} PKR", isBold: true),
          _buildDetailRow("Total", "${subtotal.toStringAsFixed(0)} PKR", isBold: true),
          const SizedBox(height: 16),
          Buttons(
            text: "Proceed To Checkout",
            screenWidth: double.infinity,
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const CheckoutScreen()),
              );
            },
            isPrimary: true,
            icon: const Icon(Icons.arrow_forward, color: Colors.white),

          )

        ],
      ),
    );
  }
  Widget _buildDetailRow(String label, String value, {bool isBold = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.black54)),
          Text(
            value,
            style: TextStyle(
              fontSize: 16,
              fontWeight: isBold ? FontWeight.bold : FontWeight.normal,
              color: Colors.black,
            ),
          ),
        ],
      ),
    );
  }
}