import 'package:billboards/ui/views/profile/change_password_screen.dart';
import 'package:billboards/ui/views/profile/user_profile_provider.dart';
import 'package:billboards/ui/views/settings/privacypolicy.dart';
import 'package:billboards/ui/views/settings/termsandconditions.dart';
import 'package:billboards/ui/widgets/colors.dart';
import 'package:billboards/ui/widgets/dashboard/appbar.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'aboutus.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final userProfileState = ref.watch(userProfileProvider);

    return Scaffold(
      appBar: CustomAppBar(title: 'Settings'),
      body: userProfileState.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, stack) => Center(child: Text('Could not load profile: ${err.toString()}')),
        data: (userProfile) {
          if (userProfile == null) return const Center(child: Text("Please log in to see your profile."));

          final name = userProfile['name'] ?? 'User Name';
          final email = userProfile['email'] ?? 'No email';
          final profileUrl = userProfile['profile_url'];

          return Stack(
            clipBehavior: Clip.none,
            children: [
              SingleChildScrollView(
                child: Column(
                  children: [
                    Container(height: 80, color: AppColors.primary),
                    const SizedBox(height: 120),
                    _buildSectionHeader("General Settings"),
                    _buildListTile(Icons.lock, "Change Password", () {
                      Navigator.push(context, MaterialPageRoute(builder: (_) => const ChangePasswordScreen()));
                    }),
                    _buildListTile(Icons.language, "Language", () {}),
                    _buildSectionHeader("Information"),
                    _buildListTile(Icons.info, "About BillboardConnect", () {
                      Navigator.push(context, MaterialPageRoute(builder: (_) => const AboutUsScreen()));
                    }),
                    _buildListTile(Icons.description, "Terms & Conditions", () {
                      Navigator.push(context, MaterialPageRoute(builder: (_) => const TermsAndConditions()));
                    }),
                    _buildListTile(Icons.privacy_tip, "Privacy Policy", () {
                      Navigator.push(context, MaterialPageRoute(builder: (_) => const PrivacypolicyScreen ()));
                    }),
                    _buildListTile(Icons.share, "Share This App", () {}),
                  ],
                ),
              ),
              Positioned(
                top: 80,
                left: 0,
                right: 0,
                child: Transform.translate(
                  offset: const Offset(0, -45),
                  child: Column(
                    children: [
                      CircleAvatar(
                        radius: 45,
                        backgroundColor: AppColors.surface,
                        child: CircleAvatar(
                          radius: 42,
                          backgroundImage: (profileUrl != null && profileUrl.isNotEmpty) ? NetworkImage(profileUrl) : null,
                          child: (profileUrl == null || profileUrl.isEmpty) ? const Icon(Icons.person, size: 40) : null,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(name, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                      const SizedBox(height: 4),
                      Text(email, style: const TextStyle(fontSize: 16, color: Colors.grey)),
                    ],
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildSectionHeader(String title) => Container(width: double.infinity, color: Colors.grey[200], padding: const EdgeInsets.all(16), child: Text(title, style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.grey)));

  Widget _buildListTile(IconData icon, String title, VoidCallback onTap) => ListTile(leading: Icon(icon), title: Text(title), trailing: const Icon(Icons.arrow_forward_ios, size: 16), onTap: onTap);
}