// lib/providers/image_upload_provider.dart
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';

final image1Provider = StateProvider<XFile?>((ref) => null);
final image2Provider = StateProvider<XFile?>((ref) => null);

final verifiedDocumentProvider = StateProvider<XFile?>((ref) => null);
final cnicDocumentProvider = StateProvider<XFile?>((ref) => null);
