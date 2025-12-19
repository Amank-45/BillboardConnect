import 'dart:io';
import 'package:billboards/main.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:logger/logger.dart';
import 'package:cloud_firestore/cloud_firestore.dart'; // Import Firestore
import 'package:billboards/feature/service/cloudinary_service.dart';

class AuthHelper {
  static final FirebaseAuth _auth = FirebaseAuth.instance;
  static final logger = Logger();
  static final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  static Future<UserCredential?> signupWithFirebase(Map<String, String> data) async {
    try {
      if (data['email'] == null || data['password'] == null || data['email']!.isEmpty || data['password']!.isEmpty) {
        throw 'Please provide both email and password.';
      }

      UserCredential userCredential = await _auth.createUserWithEmailAndPassword(
        email: data['email']!,
        password: data['password']!,
      );

      String userId = userCredential.user!.uid;

      // User document mein fcmToken shuru mein khaali save karein
      await _firestore.collection('users').doc(userId).set({
        'name': data['name'],
        'phone': data['phone'],
        'email': data['email'],
        'created_at': FieldValue.serverTimestamp(),
        'email_verified': false,
        'profile_url': null,
        'fcmToken': '', // Shuru mein khaali
      });

      // Signup ke foran baad token get karke save karein
      // Global 'notificationService' object istemal karein
      await notificationService.saveTokenOnLogin();

      return userCredential;
    } on FirebaseAuthException catch (e) {
      String errorMessage = 'Signup Failed: ${e.message}';
      if (e.code == 'email-already-in-use') {
        errorMessage = 'This email is already in use.';
      } else if (e.code == 'weak-password') {
        errorMessage = 'The password is too weak.';
      } else if (e.code == 'invalid-email') {
        errorMessage = 'The email address is invalid.';
      }
      logger.e("Error signing up: $errorMessage");
      throw FirebaseAuthException(code: e.code, message: errorMessage);
    } catch (e) {
      logger.e("Error signing up: $e");
      throw Exception("An unknown error occurred during signup.");
    }
  }

  // --- SIGNIN (Final Version) ---
  static Future<UserCredential?> signInWithEmail(Map<String, String> data) async {
    try {
      if (data['email'] == null || data['password'] == null
          || data['email']!.isEmpty || data['password']!.isEmpty) {
        throw 'Please provide both email and password.';
      }

      UserCredential userCredential = await _auth.signInWithEmailAndPassword(
        email: data['email']!,
        password: data['password']!,
      );
      await notificationService.saveTokenOnLogin();

      return userCredential;

    } catch (e) {
      logger.e("Error signing in: $e");
      rethrow;
    }
  }

  static Future<void> signOut() async {

    await _auth.signOut();
    print("Firebase user signed out.");
  }


  // Method to send a password reset email
  static Future<void> sendPasswordResetEmail(String email) async {
    try {
      if (email.isEmpty) {
        throw 'Please provide a valid email address.';
      }

      await _auth.sendPasswordResetEmail(email: email);
    } catch (e) {
      logger.e("Error sending password reset email: $e");
      throw Exception("Failed to send password reset email. Please try again.");
    }
  }

  // Method to update profile image and store URL in Firebase
  static Future<void> updateProfileImage(String userId, File imageFile) async {
    try {
      // Call CloudinaryService to upload image
      CloudinaryService cloudinaryService = CloudinaryService();
      String imageUrl = await cloudinaryService.uploadImage(imageFile, 'profile_images'); // Upload image to Cloudinary

      // After uploading the image, update the `profile_url` in Firebase
      await _firestore.collection('users').doc(userId).update({
        'profile_url': imageUrl,  // Save Cloudinary URL in `profile_url`
      });

      logger.i("Profile image uploaded successfully and Firebase updated.");
    } catch (e) {
      logger.e("Error uploading profile image: $e");
      throw Exception("Error uploading profile image. Please try again.");
    }
  }



}
