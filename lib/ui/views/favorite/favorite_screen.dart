import 'package:billboards/feature/service/firebase_service.dart';
import 'package:billboards/ui/widgets/colors.dart';
import 'package:billboards/ui/widgets/dashboard/appbar.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

class FavoriteScreen extends StatefulWidget {
  const FavoriteScreen({super.key});

  @override
  State<FavoriteScreen> createState() => _FavoriteScreenState();
}

class _FavoriteScreenState extends State<FavoriteScreen> {
  final FirebaseService _firebaseService = FirebaseService();

  List<Map<String, dynamic>> favorites = [];
  bool isLoading = true;
  late String userId;

  @override
  void initState() {
    super.initState();
    userId = FirebaseAuth.instance.currentUser!.uid;
    _loadFavorites();
  }

  void _loadFavorites() async {
    var favs = await _firebaseService.fetchFavorites(userId);
    setState(() {
      favorites = favs;
      isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CustomAppBar(title: 'Favorites'),
      body: isLoading
          ? Center(child: CircularProgressIndicator())
          : favorites.isEmpty
          ? Center(child: Text('No favorites added yet.'))
          : ListView.builder(
        itemCount: favorites.length,
        itemBuilder: (context, index) {
          var fav = favorites[index];
          return Card(
            margin: EdgeInsets.symmetric(vertical: 8, horizontal: 12),
            child: ListTile(
              leading: fav['image_url'] != ''
                  ? Image.network(fav['image_url'], width: 60, fit: BoxFit.cover)
                  : Container(width: 60, color: AppColors.textSecondary),
              title: Text(fav['billboard_name'] ?? 'No Name'),
              subtitle: Text('${fav['price']} PKR'),
            ),
          );
        },
      ),
    );
  }
}
