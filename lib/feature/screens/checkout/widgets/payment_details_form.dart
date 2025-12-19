import 'package:billboards/feature/screens/checkout/notifier/checkout_notifier.dart';
import 'package:billboards/ui/common/form_input.dart';
import 'package:billboards/ui/widgets/colors.dart';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class PaymentDetailsForm extends ConsumerWidget {
  const PaymentDetailsForm({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(checkoutNotifierProvider);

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
          const Text("Payment Details", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 16),

          // Card Number
          FormInputField(
            controller: state.cardNumber,
            focusNode: FocusNode(),
            icon: Icons.credit_card,
            label: 'Card Number *',
            keyboardType: TextInputType.number,
            validator: (val) => val!.isEmpty ? 'Required' : null,
            filled: true,
          ),
          const SizedBox(height: 12),

          // Expiry & CVV
          Row(
            children: [
              Expanded(
                child: FormInputField(
                  filled: true,
                  controller: state.expiryDate,
                  focusNode: FocusNode(),
                  icon: Icons.date_range,
                  label: 'Expiry (MM/YY) *',
                  validator: (val) => val!.isEmpty ? 'Required' : null,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(

                child: FormInputField(
                  filled: true,
                  controller: state.cvv,
                  focusNode: FocusNode(),
                  icon: Icons.lock,
                  label: 'CVV *',
                  keyboardType: TextInputType.number,
                  validator: (val) => val!.isEmpty ? 'Required' : null,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),

          // Cardholder Name
          FormInputField(
            filled: true,
            controller: state.cardHolderName,
            focusNode: FocusNode(),
            icon: Icons.person,
            label: 'Cardholder Name *',
            validator: (val) => val!.isEmpty ? 'Required' : null,
            keyboardType: TextInputType.name,
          ),
        ],
      ),
    );
  }
}
