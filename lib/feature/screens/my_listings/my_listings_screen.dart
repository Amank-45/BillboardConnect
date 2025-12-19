import 'package:billboards/feature/screens/my_listings/my_listings_notifier.dart';
import 'package:billboards/ui/widgets/colors.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class MyListingsScreen extends ConsumerWidget {
  const MyListingsScreen({super.key});

  Color _getStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'approved':
        return AppColors.success;
      case 'pending':
        return AppColors.primary;
      case 'rejected':
      case 'canceled':
        return AppColors.error;
      default:
        return Colors.grey;
    }
  }


  // Helper function: Delete confirmation dialog dikhana
  void _showDeleteConfirmation(BuildContext context, WidgetRef ref, String billboardId) {
    showDialog(
      context: context,
      builder: (BuildContext ctx) {
        return AlertDialog(
          title: const Text('Confirm Deletion'),
          content: const Text('Are you sure you want to cancel this billboard listing?'),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(),
              child: const Text('No'),
            ),
            TextButton(
              onPressed: () {
                Navigator.of(ctx).pop();
                ref.read(myListingsNotifierProvider.notifier).deleteBillboard(billboardId);
              },
              child: const Text('Yes, Cancel', style: TextStyle(color: Colors.red)),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final listingsState = ref.watch(myListingsNotifierProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('My Billboard Listings'),
        backgroundColor: AppColors.primary
      ),
      body: listingsState.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, stack) => Center(child: Text('Error: ${err.toString()}')),
        data: (listings) {
          if (listings.isEmpty) {
            return const Center(
              child: Text(
                'You have not listed any billboards yet.',
                style: TextStyle(fontSize: 16, color: Colors.grey),
              ),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(8.0),
            itemCount: listings.length,
            itemBuilder: (context, index) {
              final billboard = listings[index];
              final status = billboard['status'] ?? 'unknown';

              return Card(
                margin: const EdgeInsets.symmetric(vertical: 8.0, horizontal: 8.0),
                elevation: 2,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                child: ListTile(
                  contentPadding: const EdgeInsets.symmetric(vertical: 10, horizontal: 16),
                  title: Text(
                    billboard['name'] ?? 'Untitled Billboard',
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  subtitle: Text.rich(
                    TextSpan(
                      text: 'Status: ',
                      style: const TextStyle(color: Colors.black54),
                      children: [
                        TextSpan(
                          text: status.toString().capitalize(), // 'pending' -> 'Pending'
                          style: TextStyle(
                            color: _getStatusColor(status),
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                  trailing: PopupMenuButton<String>(
                    onSelected: (value) {
                      if (value == 'edit') {
                        // TODO: Navigate to EditBillboardScreen
                        // Navigator.push(context, MaterialPageRoute(builder: (_) => EditBillboardScreen(billboard: billboard)));
                        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Edit functionality coming soon!')));
                      } else if (value == 'delete') {
                        _showDeleteConfirmation(context, ref, billboard['billboard_id']);
                      }
                    },
                    itemBuilder: (BuildContext context) => <PopupMenuEntry<String>>[

                      if (status == 'approved')
                        const PopupMenuItem<String>(
                          value: 'edit',
                          child: Text('Edit'),
                        ),
                      const PopupMenuItem<String>(
                        value: 'delete',
                        child: Text('Cancel Listing'),
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}

extension StringExtension on String {
  String capitalize() {
    return "${this[0].toUpperCase()}${this.substring(1).toLowerCase()}";
  }
}