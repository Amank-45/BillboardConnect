import 'package:billboards/feature/service/firebase_service.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';

// Loading state provider
final isLoadingProvider = StateProvider<bool>((ref) => false);

// Already existing image upload providers ko bhi yahan rakho
final image1Provider = StateProvider<XFile?>((ref) => null);
final image2Provider = StateProvider<XFile?>((ref) => null);
final verifiedDocumentProvider = StateProvider<XFile?>((ref) => null);
final cnicDocumentProvider = StateProvider<XFile?>((ref) => null);
final orderDetailsProvider =
FutureProvider.family<Map<String, dynamic>, String>((ref, orderId) {

  final firebaseService = FirebaseService();
  return firebaseService.fetchOrderDetails(orderId);
});