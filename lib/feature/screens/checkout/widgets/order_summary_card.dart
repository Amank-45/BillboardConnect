import 'package:billboards/ui/widgets/colors.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class OrderSummarySection extends StatelessWidget {
  final List<Map<String, dynamic>> cartItems;
  const OrderSummarySection({super.key, required this.cartItems});

  @override
  Widget build(BuildContext context) {
    if (cartItems.isEmpty) return const SizedBox.shrink();

    final item = cartItems.first;
    final total = (item['subtotal'] ?? 0.0).toDouble();
    final DateTime startDate = (item['startDate'] as Timestamp).toDate();
    final DateTime endDate = (item['endDate'] as Timestamp).toDate();
    final String bookingDate = "${DateFormat('d MMM y').format(startDate)} - ${DateFormat('d MMM y').format(endDate)}";

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(10),
        boxShadow: [BoxShadow(color: Colors.grey.withOpacity(0.2), blurRadius: 5)],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text("Order Summary", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 10),
          _buildSummaryRow("Billboard", item['billboardName'] ?? 'N/A'),
          const SizedBox(height: 4),
          _buildSummaryRow("Booking Dates", bookingDate),
          const Divider(height: 20),
          _buildSummaryRow("Subtotal", "${total.toStringAsFixed(0)} PKR"),
          const Divider(height: 20),
          _buildSummaryRow("Total", "${total.toStringAsFixed(0)} PKR", isBold: true),
        ],
      ),
    );
  }

  Widget _buildSummaryRow(String label, String value, {bool isBold = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(color: Colors.black54)),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              value,
              textAlign: TextAlign.right,
              style: TextStyle(fontWeight: isBold ? FontWeight.bold : FontWeight.normal, fontSize: 16),
            ),
          ),
        ],
      ),
    );
  }
}