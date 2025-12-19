import 'package:billboards/ui/widgets/colors.dart';
import 'package:flutter/material.dart';

class DashboardAppBar extends StatelessWidget implements PreferredSizeWidget {
  final VoidCallback onMenuPressed;
  final VoidCallback onFavoritesPressed;

  const DashboardAppBar({
    super.key,
    required this.onMenuPressed,
    required this.onFavoritesPressed,
  });

  @override
  Widget build(BuildContext context) {
    return AppBar(
      backgroundColor: AppColors.primary,
      elevation: 0,
      title: const Text(
        'Billboard Connect',
        style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
      ),
      leading: IconButton(
        icon: const Icon(Icons.menu, color: AppColors.onPrimary),
        onPressed: onMenuPressed,
      ),
      actions: [
        IconButton(
          icon: const Icon(Icons.favorite, color: AppColors.onPrimary),
          onPressed: onFavoritesPressed,
        ),
      ],
    );
  }

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);
}
