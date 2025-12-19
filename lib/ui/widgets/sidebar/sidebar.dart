
import 'package:billboards/feature/screens/my_listings/my_listings_screen.dart';
import 'package:billboards/feature/screens/my_orders/my_orders_screen.dart';
import 'package:billboards/feature/screens/add_billboards/add_billboard_screen.dart';
import 'package:billboards/ui/views/favorite/favorite_screen.dart';
import 'package:billboards/ui/views/settings/settings_screen.dart';
import 'package:billboards/ui/widgets/colors.dart';
import 'package:billboards/ui/widgets/sidebar/sidebar_header.dart';
import 'package:billboards/ui/widgets/sidebar/sidebar_menu_item.dart';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';


class Sidebar extends ConsumerWidget {
  const Sidebar({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Drawer(
      child: ListView(
        padding: EdgeInsets.zero,
        children: [
          const SidebarHeader(), // Reusable Header with dynamic data

          SidebarMenuItem(
            icon: Icons.home,
            title: "Home",
            iconColor: Colors.black,
            onTap: () {
              // Navigate to Home screen
              Navigator.pushNamed(context, '/home');

            },
          ),
          SidebarMenuItem(
            icon: Icons.favorite,
            title: "Favorites",
            iconColor: AppColors.primary,
            onTap: () {
              Navigator.pop(context); // Pehle drawer band karo
              Navigator.push(context, MaterialPageRoute(builder: (context) => FavoriteScreen()));
            },
          ),
          SidebarMenuItem(
            icon: Icons.upload,
            title: "Upload Billboard",
            iconColor: AppColors.primary,
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const AddBillboardScreen()),
              );
            },
          ),
          SidebarMenuItem(
            icon: Icons.view_list,
            title: "Billboard Approval",
            iconColor: Colors.purple,
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const MyListingsScreen()),
              );
            },
          ),
          SidebarMenuItem(
            icon: Icons.shopping_cart,
            title: "My Orders",
            iconColor: AppColors.success,
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const MyOrdersScreen()),
              );
            },
          ),
          SidebarMenuItem(
            icon: Icons.settings,
            title: "Settings",
            iconColor: Colors.blue,
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const SettingsScreen()),
              );
            },
          ),

          const Divider(),

          // Logout Menu Item
          SidebarMenuItem(
            icon: Icons.logout,
            title: "Logout",
            iconColor: Colors.black,
            onTap:  () async {
              try {
                final prefs = await SharedPreferences.getInstance();
                await prefs.setBool('isLoggedIn', false); // Flag ko false set karein
                print("🔌 Billboard app logged out. 'isLoggedIn' flag set to false.");
                await FirebaseAuth.instance.signOut();
                // Logout ke baad 'userHeaderProvider' ko refresh karo
                ref.invalidate(userHeaderProvider);
                Navigator.of(context).pushNamedAndRemoveUntil('/welcome', (Route<dynamic> route) => false);
              }  catch (e) {
                print("Error signing out: $e");
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('Error signing out. Please try again.')),
                );
              }
            },
          ),
        ],
      ),
    );
  }
}
