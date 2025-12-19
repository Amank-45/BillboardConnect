import 'package:billboards/feature/screens/checkout/notifier/checkout_notifier.dart';
import 'package:billboards/ui/common/form_input.dart';
import 'package:billboards/ui/widgets/colors.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class BillingDetailsForm extends ConsumerWidget {
  const BillingDetailsForm({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(checkoutNotifierProvider);
    final notifier = ref.read(checkoutNotifierProvider.notifier);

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
          const Text(
            "BILLING DETAILS",
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 16),

          FormInputField(
            controller: state.fullName,
            focusNode: FocusNode(),
            icon: Icons.person,
            label: 'Full Name',
            validator: (val) => val!.isEmpty ? 'This field is required' : null,
            filled: true,
          ),
          const SizedBox(height: 12),

          FormInputField(
            controller: state.companyName,
            focusNode: FocusNode(),
            icon: Icons.business,
            label: 'Company name (optional)',
            filled: true,
          ),
          const SizedBox(height: 12),

          DropdownButtonFormField<String>(
            value: state.selectedProvince,
            decoration: const InputDecoration(
              filled: true,
              prefixIcon: Icon(Icons.map,color: Colors.grey,),
              enabledBorder: UnderlineInputBorder(
                borderSide: BorderSide(color: Colors.grey),
              ),
              focusedBorder: UnderlineInputBorder(
                borderSide: BorderSide(color: AppColors.primary),
              ),
            ),
            style: const TextStyle(color: Colors.black), // ← Make list items green
            items: ['Sindh', 'Punjab', 'Balochistan', 'KPK']
                .map((province) => DropdownMenuItem(
              value: province,
              child: Text(province),
            ))
                .toList(),
            onChanged: (value) {
              if (value != null) {
                notifier.setProvince(value);
              }
            },
            validator: (value) => value == null ? 'This field is required' : null,
          ),

          const SizedBox(height: 12),

          FormInputField(
            controller: state.city,
            focusNode: FocusNode(),
            icon: Icons.location_city,
            label: 'City',
            validator: (val) => val!.isEmpty ? 'This field is required' : null,
            filled: true,
          ),
          const SizedBox(height: 12),

          FormInputField(
            controller: state.streetAddress,
            focusNode: FocusNode(),
            icon: Icons.location_on,
            label: 'Street address',
            validator: (val) => val!.isEmpty ? 'This field is required' : null,
            filled: true,
          ),
          const SizedBox(height: 12),

          FormInputField(
            controller: state.pinCode,
            focusNode: FocusNode(),
            icon: Icons.pin,
            label: 'PIN code',
            keyboardType: TextInputType.number,
            validator: (val) => val!.isEmpty ? 'This field is required' : null,
            filled: true,
          ),
          const SizedBox(height: 12),

          FormInputField(
            controller: state.phone,
            focusNode: FocusNode(),
            icon: Icons.phone,
            label: 'Phone',
            keyboardType: TextInputType.phone,
            validator: (val) => val!.isEmpty ? 'This field is required' : null,
            filled: true,
          ),
          const SizedBox(height: 12),

          FormInputField(
            controller: state.email,
            focusNode: FocusNode(),
            icon: Icons.email,
            label: 'Email address',
            keyboardType: TextInputType.emailAddress,
            validator: (val) => val!.isEmpty ? 'This field is required' : null,
            filled: true,
          ),
        ],
      ),
    );
  }
}
