import 'package:billboards/feature/screens/cart/notifier/cart_notifier.dart';
import 'package:billboards/feature/screens/checkout/notifier/checkout_notifier.dart';
import 'package:billboards/feature/screens/checkout/widgets/billing_details_form.dart';
import 'package:billboards/feature/screens/checkout/widgets/order_summary_card.dart';
import 'package:billboards/feature/screens/checkout/widgets/payment_details_form.dart' hide BillingDetailsForm;
import 'package:billboards/ui/widgets/buttons.dart';
import 'package:billboards/ui/widgets/colors.dart';
import 'package:billboards/ui/widgets/dashboard/appbar.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class CheckoutScreen extends ConsumerWidget {
  const CheckoutScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final cartState = ref.watch(cartNotifierProvider);
    final checkoutState = ref.watch(checkoutNotifierProvider);
    final checkoutNotifier = ref.read(checkoutNotifierProvider.notifier);
    final size = MediaQuery.of(context).size;

    return Scaffold(
      appBar: CustomAppBar(title: 'Confirm Your Order'),
      body: cartState.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, st) => Center(child: Text(err.toString())),
        data: (cartItems) {
          if (cartItems.isEmpty) {
            WidgetsBinding.instance.addPostFrameCallback((_) {
              if (Navigator.canPop(context)) Navigator.pop(context);
            });
            return const Center(child: Text("Cart is empty. Redirecting..."));
          }
          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Form(
              key: checkoutState.formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const BillingDetailsForm(),
                  const SizedBox(height: 20),
                  const PaymentDetailsForm(),
                  const SizedBox(height: 20),
                  OrderSummarySection(cartItems: cartItems),
                  const SizedBox(height: 20),
                  CheckboxListTile(
                    title: const Text("I have read and agree to app’s privacy policy."),
                    value: checkoutState.agreeToTerms,
                    onChanged: (val) => checkoutNotifier.toggleTerms(val ?? false),
                    controlAffinity: ListTileControlAffinity.leading,
                    contentPadding: EdgeInsets.zero,
                  ),
                  const SizedBox(height: 20),
                  SizedBox(
                    width: double.infinity,
                    child: Buttons(
                      text: checkoutState.isLoading ? 'Placing Order...' : 'Request Confirmation',
                      onPressed: checkoutState.isLoading
                          ? null
                          : () async {
                        final error = await checkoutNotifier.placeOrder();
                        if (error == null) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text("Order Placed Successfully!"),
                              backgroundColor: AppColors.success,
                            ),
                          );
                          Navigator.of(context).popUntil((route) => route.isFirst);
                        } else {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(error),
                              backgroundColor: AppColors.error,
                            ),
                          );
                        }
                      },
                      isPrimary: true,
                      screenWidth: size.height* 0.7,
                      icon: Icon(Icons.arrow_forward, color: AppColors.surface),
                    )
                  ),
                  const SizedBox(height: 10),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}