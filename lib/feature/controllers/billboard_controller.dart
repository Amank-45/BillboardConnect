 import 'dart:io';
  import 'package:billboards/feature/modals/billboard.dart'; // Apna model import karein
  import 'package:billboards/feature/providers/loading_provider.dart';
  import 'package:billboards/feature/service/firebase_service.dart';
import 'package:billboards/ui/widgets/colors.dart';
  import 'package:cloud_firestore/cloud_firestore.dart';
  import 'package:firebase_auth/firebase_auth.dart';
  import 'package:flutter/material.dart';
  import 'package:flutter_riverpod/flutter_riverpod.dart';

  class BillboardController {
    final FirebaseService _firebaseService;
    BillboardController(this._firebaseService);

    Future<void> submitBillboard({
      required WidgetRef ref,
      required GlobalKey<FormState> formKey,
      // Sare text controllers
      required TextEditingController nameController,
      required TextEditingController latitudeController,
      required TextEditingController longitudeController,
      required TextEditingController heightController,
      required TextEditingController widthController,
      required TextEditingController priceController,
      required TextEditingController priceAfterCommissionController,
    }) async {
      ref.read(isLoadingProvider.notifier).state = true;
      final scaffoldMessenger = ScaffoldMessenger.of(formKey.currentContext!);

      try {
        // 1. Validate form and files
        if (!formKey.currentState!.validate()) {
          throw Exception("Please fill all required fields.");
        }
        final image1 = ref.read(image1Provider);
        final verifiedDoc = ref.read(verifiedDocumentProvider);
        final cnicDoc = ref.read(cnicDocumentProvider);

        if (image1 == null || verifiedDoc == null || cnicDoc == null) {
          throw Exception("Please upload Billboard Image 1, Ownership Document, and CNIC.");
        }

        // 2. Get user details
        final user = FirebaseAuth.instance.currentUser;
        if (user == null) throw Exception("User not logged in.");

        final userProfile = await _firebaseService.fetchUserProfile(user.uid);
        final userName = userProfile?['name'] ?? 'Anonymous';
        final userProfilePic = userProfile?['profile_url'] ?? '';

        // --- 3. DATA PREPARATION (Using the Model Class) ---
        final String billboardId = DateTime.now().millisecondsSinceEpoch.toString();


        final billboard = Billboard(
          Location: nameController.text.trim(),
          latitude: double.tryParse(latitudeController.text) ?? 0.0,
          longitude: double.tryParse(longitudeController.text) ?? 0.0,
          height: double.tryParse(heightController.text) ?? 0.0,
          width: double.tryParse(widthController.text) ?? 0.0,
          price: double.tryParse(priceController.text) ?? 0.0,
          priceAfterCommission: double.tryParse(priceAfterCommissionController.text) ?? 0.0,
          status: 'pending',
        );


        final publicBillboardData = billboard.toMap();


        publicBillboardData['user_id'] = user.uid;
        publicBillboardData['user_name'] = userName;
        publicBillboardData['user_profile_pic'] = userProfilePic;
        publicBillboardData['created_at'] = FieldValue.serverTimestamp();


        final image2 = ref.read(image2Provider);
        File file1 = File(image1.path);
        File? file2 = image2 != null ? File(image2.path) : null;
        File verifiedFile = File(verifiedDoc.path);
        File cnicFile = File(cnicDoc.path);

        // 4. Call Service Functions
        await _firebaseService.savePublicBillboardData(
          billboardData: publicBillboardData,
          image1: file1,
          image2: file2,
          billboardId: billboardId,
        );

        await _firebaseService.savePrivateVerificationDocs(
          verifiedDocument: verifiedFile,
          cnicDocument: cnicFile,
          billboardId: billboardId,
          userId: user.uid,
        );

        // 5. Cleanup on success
        ref.read(image1Provider.notifier).state = null;
        ref.read(image2Provider.notifier).state = null;
        ref.read(verifiedDocumentProvider.notifier).state = null;
        ref.read(cnicDocumentProvider.notifier).state = null;
        formKey.currentState!.reset();

        scaffoldMessenger.showSnackBar(
          const SnackBar(content: Text('Billboard submitted successfully!'), backgroundColor: AppColors.success),
        );
        Navigator.of(ref.context).pop();

      } catch (e) {
        scaffoldMessenger.showSnackBar(
          SnackBar(content: Text('Error: ${e.toString().replaceAll("Exception: ", "")}'), backgroundColor: AppColors.error),
        );
      } finally {
        ref.read(isLoadingProvider.notifier).state = false;
      }
    }
  }