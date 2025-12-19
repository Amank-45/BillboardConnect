import 'package:billboards/feature/screens/billboard_details/notifier/billboard_details_notifier.dart';
import 'package:billboards/feature/screens/cart/view/cart_screen.dart';
import 'package:billboards/ui/widgets/buttons.dart';
import 'package:billboards/ui/widgets/colors.dart';
import 'package:billboards/ui/widgets/dashboard/appbar.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:table_calendar/table_calendar.dart';
import 'package:url_launcher/url_launcher.dart';

class BillboardDetailsScreen extends ConsumerWidget {
  final Map<String, dynamic> billboard;

  const BillboardDetailsScreen({super.key, required this.billboard});

  void _openMap(BuildContext context, String lat, String long) async {
    final Uri url = Uri.parse('https://www.google.com/maps/search/?api=1&query=$lat,$long');
    if (!await launchUrl(url, mode: LaunchMode.externalApplication)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Could not open Google Maps.")),
      );
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final detailsState = ref.watch(billboardDetailsNotifierProvider(billboard));
    final detailsNotifier = ref.read(billboardDetailsNotifierProvider(billboard).notifier);

    final String name = billboard['name'] ?? 'N/A';
    final String location = billboard['location'] ?? 'N/A';
    final double priceAfterCommission = (billboard['price_after_commission'] ?? 0.0).toDouble();
    final String height = (billboard['height'] ?? 'N/A').toString();
    final String width = (billboard['width'] ?? 'N/A').toString();
    final String lat = (billboard['latitude'] ?? '0.0').toString();
    final String long = (billboard['longitude'] ?? '0.0').toString();


    final size = MediaQuery.of(context).size;

    return Scaffold(
      appBar: CustomAppBar(title: 'BILLBOARD DETAILS'),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Column(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: Image.network(
                    detailsState.mainImageUrl,
                    width: double.infinity,
                    height: 220,
                    fit: BoxFit.cover,
                    errorBuilder: (ctx, err, st) => Container(height: 220, color: AppColors.surface),
                  ),
                ),
                const SizedBox(height: 8),
                if (detailsState.thumbnailImageUrl != null)
                  GestureDetector(
                    onTap: () {
                      detailsNotifier.swapImages();
                    },
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: Image.network(
                        detailsState.thumbnailImageUrl!,
                        width: 100,
                        height: 70,
                        fit: BoxFit.cover,
                        errorBuilder: (ctx, err, st) => Container(height: 70, width: 100, color: AppColors.surface),
                      ),
                    ),
                  ),
              ],
            ),

            const SizedBox(height: 24),

            // Billboard Info
            _buildDetailRow("Name", name),
            _buildDetailRow("Price Per Day", "${priceAfterCommission.toStringAsFixed(0)} PKR"),
            _buildDetailRow("Size", "$height x $width ft"),
            _buildDetailRow(
              "Location",
              (location == 'N/A' || location.trim().isEmpty) ? "Tap" : location,
              isButton: true,
              onAction: () => _openMap(context, lat, long),
            ),


            const SizedBox(height: 20),

            // Calendar Section
            const Text("Select Booking Dates", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            Text(detailsState.availabilityMessage, style: TextStyle(color: detailsState.availabilityMessage.startsWith("Error") ? AppColors.error : AppColors.success, fontStyle: FontStyle.italic)),
            const SizedBox(height: 8),

            Container(
              decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10, offset: const Offset(0, 4))]),
              child: TableCalendar(
                focusedDay: DateTime.now(),
                firstDay: DateTime.now(),
                lastDay: DateTime(2025, 12, 31),
                // Enable Range Selection
                rangeSelectionMode: RangeSelectionMode.toggledOn,
                onRangeSelected: (start, end, focusedDay) {
                  detailsNotifier.onRangeSelected(start, end);
                },
                rangeStartDay: detailsState.rangeStart,
                rangeEndDay: detailsState.rangeEnd,

                enabledDayPredicate: (day) {
                  return !detailsState.bookedDateRanges.any((range) =>
                  (day.isAfter(range.start.subtract(const Duration(days:1))) &&
                      day.isBefore(range.end.add(const Duration(days:1)))));
                },

                // Calendar Styling
                calendarStyle: CalendarStyle(
                  rangeHighlightColor: Colors.orange.withOpacity(0.3),
                  rangeStartDecoration: const BoxDecoration(color: AppColors.primary, shape: BoxShape.circle),
                  rangeEndDecoration: const BoxDecoration(color: AppColors.primary, shape: BoxShape.circle),
                  todayDecoration: BoxDecoration(color: Colors.blue.withOpacity(0.5), shape: BoxShape.circle),
                  disabledTextStyle: const TextStyle(color: Colors.grey, decoration: TextDecoration.lineThrough),
                ),
              ),
            ),

            const SizedBox(height: 24),

            // Add to Cart Button
            Buttons(
              text: "Add to Cart",
              screenWidth: size.height * 0.7,
              isPrimary: true,
              onPressed: detailsState.isRangeSelected && !detailsState.isLoading
                  ? () async {
                final result = await detailsNotifier.addToCart();

                if (result.startsWith("Success")) {
                  ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                    content: Text(result),
                    backgroundColor: AppColors.success,
                  ));
                  Navigator.pushReplacement(
                    context,
                    MaterialPageRoute(builder: (context) => const CartScreen()),
                  );
                } else {
                  ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                    content: Text(result),
                    backgroundColor: AppColors.error,
                  ));
                }
              }
                  : null,
              icon: detailsState.isLoading
                  ? const SizedBox(
                width: 18,
                height: 18,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: AppColors.surface,
                ),
              )
                  : const Icon(Icons.arrow_forward, color: Colors.white),
            ),


            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  // Detail row widget
  Widget _buildDetailRow(String label, String value, {bool isButton = false, VoidCallback? onAction}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.black54)),
          if (isButton)
            TextButton.icon(
              onPressed: onAction,
              icon: const Icon(Icons.location_on, color: AppColors.primary, size: 20),
              label: Text(value, style: const TextStyle(fontSize: 16, color: AppColors.textSecondary)),
            )
          else
            Text(value, style: const TextStyle(fontSize: 16, color: Colors.black87)),
        ],
      ),
    );
  }
}