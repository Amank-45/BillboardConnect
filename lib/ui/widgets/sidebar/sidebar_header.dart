  import 'package:billboards/ui/widgets/colors.dart';
import 'package:flutter/material.dart';
  import 'package:flutter_riverpod/flutter_riverpod.dart';
  import 'package:firebase_auth/firebase_auth.dart';
  import 'package:cloud_firestore/cloud_firestore.dart';

  final userHeaderProvider = FutureProvider.autoDispose<Map<String, String>>((ref) async {
    final user = FirebaseAuth.instance.currentUser;

    if (user == null) {
      return {'name': 'Guest User', 'email': '', 'profile_pic': ''};
    }

    String name = user.displayName ?? 'User Name';
    String email = user.email ?? '';
    String profilePic = user.photoURL ?? '';

    try {
      final userDoc = await FirebaseFirestore.instance.collection('users').doc(user.uid).get();
      if (userDoc.exists) {
        name = userDoc.data()?['name'] ?? name;
        email = userDoc.data()?['email'] ?? email;
        profilePic = userDoc.data()?['profile_url'] ?? profilePic;
      }
    } catch (e) {
      print("Error fetching user data for header: $e");
      return {'name': 'Error loading', 'email': '', 'profile_pic': ''};
    }

    return {'name': name, 'email': email, 'profile_pic': profilePic};
  });


  class SidebarHeader extends ConsumerWidget {
    const SidebarHeader({super.key});

    @override
    Widget build(BuildContext context, WidgetRef ref) {
      final userDataAsync = ref.watch(userHeaderProvider);

      return DrawerHeader(
        decoration: const BoxDecoration(color: AppColors.primary),
        child: userDataAsync.when(
          loading: () => const Center(child: CircularProgressIndicator(color: AppColors.surface)),

          error: (err, stack) => const Center(
            child: Icon(Icons.error_outline, color: AppColors.surface, size: 40),
          ),

          data: (userData) {
            final name = userData['name']!;
            final email = userData['email']!;
            final profilePicUrl = userData['profile_pic']!;

            return Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                CircleAvatar(
                  radius: 30,
                  backgroundColor:AppColors.surface,
                  backgroundImage: profilePicUrl.isNotEmpty
                      ? NetworkImage(profilePicUrl)
                      : null,
                  child: profilePicUrl.isEmpty
                      ? const Icon(Icons.person, size: 30, color: Colors.grey)
                      : null,
                ),
                const SizedBox(height: 10),
                Text(
                  name,
                  style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold,color: AppColors.surface),
                  overflow: TextOverflow.ellipsis,
                ),
                if (email.isNotEmpty)
                  Text(
                    email,
                    style: const TextStyle(fontSize: 15, color: Colors.white70),
                    overflow: TextOverflow.ellipsis,
                  ),
              ],
            );
          },
        ),
      );
    }
  }