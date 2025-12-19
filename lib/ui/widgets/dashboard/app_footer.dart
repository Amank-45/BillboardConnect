import 'package:billboards/ui/widgets/colors.dart';
import 'package:flutter/material.dart';

class BottomNavigation extends StatelessWidget {
  final VoidCallback onHomePressed;
  final VoidCallback onCartPressed;
  final VoidCallback onMessagesPressed;
  final VoidCallback onProfilePressed;
  final VoidCallback onFabPressed;

  const BottomNavigation({
    super.key,
    required this.onHomePressed,
    required this.onCartPressed,
    required this.onMessagesPressed,
    required this.onProfilePressed,
    required this.onFabPressed,
  });

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;

    double iconSize = size.width > 600
        ? 36.0
        : size.width > 400
            ? 32.0
            : 28.0;
    double paddingHorizontal = size.width > 600
        ? 48.0
        : size.width > 400
            ? 32.0
            : 16.0;

    return Stack(
      alignment: Alignment.bottomCenter,
      children: [
        BottomAppBar(
          shape: const CircularNotchedRectangle(),
          notchMargin: 8,
          color: AppColors.surface,
          child: Padding(
            padding: EdgeInsets.symmetric(
                horizontal: paddingHorizontal, vertical: 10),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                IconButton(
                  icon: Icon(Icons.home,
                      color: AppColors.primary, size: iconSize),
                  onPressed: onHomePressed,
                ),
                IconButton(
                  icon: Icon(Icons.shopping_cart,
                      color: Colors.grey, size: iconSize),
                  onPressed: onCartPressed,
                ),
                const Spacer(),
                IconButton(
                  icon: Icon(Icons.message, color: Colors.grey, size: iconSize),
                  onPressed: onMessagesPressed,
                ),
                IconButton(
                  icon: Icon(Icons.person, color: Colors.grey, size: iconSize),
                  onPressed: onProfilePressed,
                ),
              ],
            ),
          ),
        ),
        Positioned(
          bottom: size.width > 600
              ? 32
              : size.width > 400
                  ? 28
                  : 24,
          child: FloatingActionButton(
            backgroundColor: AppColors.primary,
            shape: const CircleBorder(),
            onPressed: onFabPressed,
            child: Icon(Icons.add, color: Colors.white, size: iconSize + 4),
          ),
        ),
      ],
    );
  }
}
