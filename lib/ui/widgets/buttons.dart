

import 'package:flutter/material.dart';

import 'colors.dart';



class Buttons extends StatefulWidget {
  const Buttons({
    Key? key,
    this.screenWidth,
    required this.text,
    required this.onPressed,
    this.isPrimary = true,
    this.icon,
  }) : super(key: key);

  final double? screenWidth;
  final String text;
  final VoidCallback? onPressed;
  final bool isPrimary;
  final Widget? icon;

  @override
  State<Buttons> createState() => _ButtonsState();
}

class _ButtonsState extends State<Buttons> with SingleTickerProviderStateMixin {
  double _scale = 1.0;

  void _onTapDown(TapDownDetails _) {
    setState(() {
      _scale = 0.95;
    });
  }

  void _onTapUp(TapUpDetails _) {
    setState(() {
      _scale = 1.0;
    });
    widget.onPressed?.call();
  }

  void _onTapCancel() {
    setState(() {
      _scale = 1.0;
    });
  }

  @override
  Widget build(BuildContext context) {
    final foregroundColor = widget.isPrimary ? Colors.white : Colors.black;
    final iconSize = 20.0;

    return GestureDetector(
      onTapDown: _onTapDown,
      onTapUp: _onTapUp,
      onTapCancel: _onTapCancel,
      child: AnimatedScale(
        scale: _scale,
        duration: Duration(milliseconds: 100),
        child: SizedBox(
          width: widget.screenWidth,
          height: 45,
          child: ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor:
              widget.isPrimary ? AppColors.primary : AppColors.surface,
              foregroundColor: foregroundColor,
              padding: const EdgeInsets.symmetric(horizontal: 20),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(30),
              ),
              side: widget.isPrimary
                  ? null
                  : BorderSide(color: AppColors.border, width: 1.5),
            ),
            onPressed: widget.onPressed,
            child: Stack(
              alignment: Alignment.center,
              children: [
                Text(
                  widget.text,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                if (widget.icon != null)
                  Align(
                    alignment: Alignment.centerRight,
                    child: Container(
                      padding: const EdgeInsets.all(4),
                      decoration: BoxDecoration(
                        color: widget.isPrimary
                            ? const Color(0xFFFF9441)
                            : Colors.grey.shade200,
                        shape: BoxShape.circle,
                      ),
                      child: IconTheme(
                        data: IconThemeData(
                          size: iconSize,
                          color: foregroundColor,
                        ),
                        child: widget.icon!,
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
