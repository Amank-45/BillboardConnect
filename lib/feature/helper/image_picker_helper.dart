import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:billboards/feature/providers/loading_provider.dart';

Future<void> pickImage(WidgetRef ref, StateProvider<XFile?> provider, BuildContext context) async {
  final picker = ImagePicker();
  final picked = await picker.pickImage(source: ImageSource.gallery);

  if (picked != null) {
    final allowedExtensions = ['jpg', 'jpeg', 'png', 'pdf'];
    final extension = picked.path.split('.').last.toLowerCase();
    if (!allowedExtensions.contains(extension)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Invalid file type. Only JPG, PNG, PDF allowed.')),
      );
      return;
    }

    final file = File(picked.path);
    final fileSize = await file.length();

    int maxSize;
    if (provider == verifiedDocumentProvider) {
      maxSize = 5 * 1024 * 1024; // 5 MB
    } else if (provider == cnicDocumentProvider) {
      maxSize = 2 * 1024 * 1024; // 2 MB
    } else {
      maxSize = 5 * 1024 * 1024; // For images, max 5 MB
    }

    if (fileSize > maxSize) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('File size too large. Max allowed: ${maxSize ~/ (1024 * 1024)} MB')),
      );
      return;
    }

    ref.read(provider.notifier).state = picked;
  }
}
