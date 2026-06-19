import 'package:flutter/material.dart';

import '../config/app_colors.dart';

/// A product image thumbnail that falls back to a coloured initial when there's
/// no photo (or it fails to load). Used on the POS grid and product lists.
class ProductThumb extends StatelessWidget {
  const ProductThumb({
    super.key,
    required this.image,
    required this.name,
    this.size,
    this.fontSize = 28,
  });

  final String? image;
  final String name;

  /// When null the thumb fills its parent (POS card); set it for fixed list
  /// avatars.
  final double? size;
  final double fontSize;

  @override
  Widget build(BuildContext context) {
    final fallback = _fallback();
    final hasImage = (image ?? '').isNotEmpty;
    final child = hasImage
        ? Image.network(
            image!,
            fit: BoxFit.cover,
            width: size,
            height: size,
            errorBuilder: (_, _, _) => fallback,
            loadingBuilder: (context, child, progress) =>
                progress == null ? child : fallback,
          )
        : fallback;
    if (size == null) return SizedBox.expand(child: child);
    return SizedBox(width: size, height: size, child: child);
  }

  Widget _fallback() => Container(
        color: AppColors.primary.withValues(alpha: 0.10),
        alignment: Alignment.center,
        child: Text(
          name.isEmpty ? '?' : name[0].toUpperCase(),
          style: TextStyle(
            fontSize: fontSize,
            fontWeight: FontWeight.w700,
            color: AppColors.primary,
          ),
        ),
      );
}
