import 'dart:io';
import 'package:billboards/ui/widgets/colors.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

class ImagePickerWidget extends StatelessWidget {
  final XFile? imageFile;
  final VoidCallback onPickImage;
  final String label;
  final double size;

  const ImagePickerWidget({
    super.key,
    required this.imageFile,
    required this.onPickImage,
    required this.label,
    this.size = 120,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onPickImage,
      child: Container(
        height: size,
        width: size,
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppColors.primary, width: 2),
          boxShadow: [
            BoxShadow(
              color: Colors.deepOrange.withOpacity(0.3),
              blurRadius: 6,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: imageFile == null
            ? Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.photo_camera_outlined,
              color:AppColors.primary,
              size: size * 0.35,
            ),
            const SizedBox(height: 6),
            Flexible(
              child: Text(
                label,
                style: TextStyle(
                  color:AppColors.primary,
                  fontWeight: FontWeight.w600,
                  fontSize: size * 0.13,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                softWrap: false,
                textAlign: TextAlign.center,
              ),
            ),
          ],
        )
            : ClipRRect(
          borderRadius: BorderRadius.circular(12),
          child: SizedBox(
            height: size,
            width: size,
            child: FittedBox(
              fit: BoxFit.cover,
              child: Image.file(
                File(imageFile!.path),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
