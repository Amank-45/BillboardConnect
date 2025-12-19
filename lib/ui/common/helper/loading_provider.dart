// loading_provider.dart
import 'package:flutter_riverpod/flutter_riverpod.dart';

// Provider to manage loading state during signup
final loadingProvider = StateProvider<bool>((ref) => false);

// Provider to manage password visibility
final passwordVisibilityProvider = StateProvider<bool>((ref) => false);  // Password visibility state

// Provider to manage confirm password visibility
final confirmPasswordVisibilityProvider = StateProvider<bool>((ref) => false); // Confirm password visibility state
