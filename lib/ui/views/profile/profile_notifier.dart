// lib/ui/views/profile/profile_notifier.dart

import 'dart:io';
import 'package:billboards/feature/service/firebase_service.dart';
import 'package:billboards/ui/views/profile/user_profile_provider.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';

enum ProfileStatus { initial, loading, success, error, saving }

class ProfileState {
  final ProfileStatus status;
  final Map<String, dynamic>? userProfile;
  final File? localImageFile; // Nayi chuni hui image
  final String? message;

  const ProfileState({
    this.status = ProfileStatus.initial,
    this.userProfile,
    this.localImageFile,
    this.message,
  });

  ProfileState copyWith({
    ProfileStatus? status,
    Map<String, dynamic>? userProfile,
    File? localImageFile,
    String? message,
    bool clearLocalImage = false,
  }) {
    return ProfileState(
      status: status ?? this.status,
      userProfile: userProfile ?? this.userProfile,
      localImageFile: clearLocalImage ? null : localImageFile ?? this.localImageFile,
      message: message,
    );
  }
}


class ProfileNotifier extends StateNotifier<ProfileState> {
  final FirebaseService _firebaseService = FirebaseService();
  final _picker = ImagePicker();
  final Ref _ref;

  ProfileNotifier(this._ref) : super(const ProfileState());

  Future<void> fetchProfile() async {
    final userId = FirebaseAuth.instance.currentUser?.uid;
    if (userId == null) return;

    state = state.copyWith(status: ProfileStatus.loading);
    try {
      final profile = await _firebaseService.fetchUserProfile(userId);
      state = state.copyWith(status: ProfileStatus.success, userProfile: profile);
    } catch (e) {
      state = state.copyWith(status: ProfileStatus.error, message: 'Failed to load profile.');
    }
  }

  Future<void> pickImage() async {
    final pickedFile = await _picker.pickImage(source: ImageSource.gallery, imageQuality: 70);
    if (pickedFile != null) {
      state = state.copyWith(localImageFile: File(pickedFile.path));
    }
  }

  Future<void> saveProfile({required String newName}) async {
    final userId = FirebaseAuth.instance.currentUser?.uid;
    if (userId == null) return;

    state = state.copyWith(status: ProfileStatus.saving, message: null);

    bool hasNameChanged = newName != state.userProfile?['name'];
    bool hasImageChanged = state.localImageFile != null;

    try {
      if (hasImageChanged) {
        await _firebaseService.updateUserProfilePicture(userId, state.localImageFile!);
      }

      if (hasNameChanged) {
        await _firebaseService.updateUserName(userId, newName);
      }

      // Refresh user data across the app
      _ref.invalidate(userProfileProvider);

      await fetchProfile();

      state = state.copyWith(
        status: ProfileStatus.success,
        message: "Profile updated successfully!",
        clearLocalImage: true,
      );

    } catch (e) {
      state = state.copyWith(status: ProfileStatus.error, message: "Failed to update profile.");
    }
  }
}

final editableProfileProvider = StateNotifierProvider<ProfileNotifier, ProfileState>((ref) {
  return ProfileNotifier(ref);
});