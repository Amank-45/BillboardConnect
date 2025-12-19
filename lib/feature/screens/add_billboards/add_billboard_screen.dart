import 'package:billboards/feature/controllers/billboard_controller.dart';
import 'package:billboards/feature/helper/image_picker_helper.dart';
import 'package:billboards/feature/helper/image_picker_widget.dart';
import 'package:billboards/feature/service/firebase_service.dart';
import 'package:billboards/ui/widgets/buttons.dart';
import 'package:billboards/ui/widgets/colors.dart';
import 'package:billboards/ui/widgets/dashboard/appbar.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:billboards/feature/providers/loading_provider.dart';
class AddBillboardScreen extends ConsumerStatefulWidget {
  const AddBillboardScreen({super.key});

  @override
  ConsumerState<AddBillboardScreen> createState() => _AddBillboardScreenState();
}

class _AddBillboardScreenState extends ConsumerState<AddBillboardScreen> {
  final _formKey = GlobalKey<FormState>();

  late TextEditingController nameController;
  late TextEditingController latitudeController;
  late TextEditingController longitudeController;
  late TextEditingController heightController;
  late TextEditingController widthController;
  late TextEditingController priceController;
  late TextEditingController priceAfterCommissionController;
  final billboardController = BillboardController(FirebaseService());

  @override
  void initState() {
    super.initState();
    nameController = TextEditingController();
    latitudeController = TextEditingController();
    longitudeController = TextEditingController();
    heightController = TextEditingController();
    widthController = TextEditingController();
    priceController = TextEditingController();
    priceAfterCommissionController = TextEditingController();
  }

  @override
  void dispose() {
    nameController.dispose();
    latitudeController.dispose();
    longitudeController.dispose();
    heightController.dispose();
    widthController.dispose();
    priceController.dispose();
    priceAfterCommissionController.dispose();
    super.dispose();
  }

  void _calculateCommission() {
    final price = double.tryParse(priceController.text) ?? 0;
    final commissionPrice = price * 1.10;
    priceAfterCommissionController.text = commissionPrice.toStringAsFixed(2);
  }

  @override
  Widget build(BuildContext context) {
    final screenSize = MediaQuery.of(context).size;
    final image1 = ref.watch(image1Provider);
    final image2 = ref.watch(image2Provider);
    final verifiedDoc = ref.watch(verifiedDocumentProvider);
    final cnicDoc = ref.watch(cnicDocumentProvider);
    final isLoading = ref.watch(isLoadingProvider);

    return Scaffold(
      appBar: CustomAppBar(title: 'Add Billboard'),
      body: SingleChildScrollView(
        padding: EdgeInsets.symmetric(horizontal: screenSize.width * 0.05,vertical: screenSize.height*0.05),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  ImagePickerWidget(
                    label: 'Upload Billboard Image 1',
                    imageFile: image1,
                    onPickImage: () => pickImage(ref, image1Provider, context),
                  ),
                  SizedBox(width: screenSize.width * 0.1),
                  ImagePickerWidget(
                    label: 'Upload Billboard Image 2',
                    imageFile: image2,
                    onPickImage: () => pickImage(ref, image2Provider, context),
                  ),
                ],
              ),
              SizedBox(height: screenSize.height* 0.02),
              TextFormField(
                controller: nameController,
                decoration: const InputDecoration(labelText: 'Location'),
                validator: (v) => v == null || v.isEmpty ? 'Enter Location' : null,
              ),
              Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: latitudeController,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(labelText: 'Latitude'),
                      validator: (v) =>
                      v == null || v.isEmpty ? 'Enter latitude' : null,
                    ),
                  ),
                 SizedBox(width: screenSize.width * 0.01),
                  Expanded(
                    child: TextFormField(
                      controller: longitudeController,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(labelText: 'Longitude'),
                      validator: (v) =>
                      v == null || v.isEmpty ? 'Enter longitude' : null,
                    ),
                  ),
                ],
              ),
              Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: heightController,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(labelText: 'Height'),
                      validator: (v) =>
                      v == null || v.isEmpty ? 'Enter height' : null,
                    ),
                  ),
                  SizedBox(width: screenSize.width * 0.01),
                  Expanded(
                    child: TextFormField(
                      controller: widthController,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(labelText: 'Width'),
                      validator: (v) =>
                      v == null || v.isEmpty ? 'Enter width' : null,
                    ),
                  ),
                ],
              ),
              TextFormField(
                controller: priceController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: 'Price Per Day'),
                onChanged: (val) => _calculateCommission(),
                validator: (v) => v == null || v.isEmpty ? 'Enter price' : null,
              ),
              TextFormField(
                controller: priceAfterCommissionController,
                enabled: false,
                decoration: const InputDecoration(
                  labelText: 'Price After Commission',
                ),
              ),
              SizedBox(height: screenSize.height * 0.02),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        flex: 2,
                        child: Text(
                          'Verified Documents',
                          style: TextStyle(fontSize: 15),
                        ),
                      ),
                      Expanded(
                        flex: 3,
                        child: ElevatedButton(
                          onPressed: () => pickImage(ref, verifiedDocumentProvider, context),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.primary,
                            minimumSize: const Size(double.infinity, 40), // height 40
                          ),
                          child: const Icon(
                            Icons.cloud_upload,
                            size: 22,
                            color: AppColors.surface,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                        flex: 2,
                        child: Text(
                          'CNIC',
                          style: TextStyle(fontSize: 15),
                        ),
                      ),
                      Expanded(
                        flex: 3,
                        child: ElevatedButton(
                          onPressed: () => pickImage(ref, cnicDocumentProvider, context),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.primary,
                            minimumSize: const Size(double.infinity, 40),
                          ),
                          child: const Icon(
                            Icons.cloud_upload,
                            size: 22,
                            color: AppColors.surface,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),


              SizedBox(height: screenSize.height * 0.03),
              Buttons(
                screenWidth: screenSize.width * 0.5,
                text: isLoading ? 'Please wait...' : 'Submit',
                onPressed: isLoading
                    ? null
                    : () => billboardController.submitBillboard(
                  ref: ref,
                  formKey: _formKey,
                  nameController: nameController,
                  latitudeController: latitudeController,
                  longitudeController: longitudeController,
                  heightController: heightController,
                  widthController: widthController,
                  priceController: priceController,
                  priceAfterCommissionController: priceAfterCommissionController,
                ),
                isPrimary: true,
              ),
              // ElevatedButton(
              //   onPressed: isLoading
              //       ? null
              //       : () => billboardController.submitBillboard(
              //     ref: ref,
              //     formKey: _formKey,
              //     nameController: nameController,
              //     latitudeController: latitudeController,
              //     longitudeController: longitudeController,
              //     heightController: heightController,
              //     widthController: widthController,
              //     priceController: priceController,
              //     priceAfterCommissionController: priceAfterCommissionController,
              //   ),
              //   style: ElevatedButton.styleFrom(
              //     backgroundColor: Colors.deepOrange,
              //     minimumSize: const Size(double.infinity, 50),
              //
              //   ),
              //   child: isLoading
              //       ? const SizedBox(
              //     width: 20,
              //     height: 20,
              //     child: CircularProgressIndicator(
              //       color: Colors.white,
              //       strokeWidth: 2,
              //     ),
              //   )
              //       : const Text('Submit',),
              // ),
            ],
          ),
        ),
      ),
    );
  }
}


