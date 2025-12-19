import 'package:billboards/feature/service/firebase_service.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

// This FutureProvider fetches the user profile and automatically caches the result.
// .autoDispose ensures it resets on logout.
final userProfileProvider = FutureProvider.autoDispose<Map<String, dynamic>?>((ref) async {
  final user = FirebaseAuth.instance.currentUser;

  // If no user is logged in, return null.
  if (user == null) {
    return null;
  }
  Map<String, dynamic> optimisticProfile = {
    'name': user.displayName ?? 'Loading...',
    'email': user.email ?? '',
    'profile_url': user.photoURL ?? '',
  };

  final firebaseService = FirebaseService();
  final firestoreProfile = await firebaseService.fetchUserProfile(user.uid);

  if (firestoreProfile != null) {
    return firestoreProfile;
  }

});