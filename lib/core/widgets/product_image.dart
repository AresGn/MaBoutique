import 'dart:io';

import 'package:flutter/material.dart';

import '../../app/theme/app_theme.dart';

/// Photo d'un produit : adresse web ou fichier du téléphone.
class ProductImageWidget extends StatelessWidget {
  const ProductImageWidget({
    super.key,
    this.imagePath,
    this.size = 56,
  });

  final String? imagePath;
  final double size;

  bool get _isNetworkUrl =>
      imagePath != null &&
      (imagePath!.startsWith('http://') || imagePath!.startsWith('https://'));

  bool get _isLocalFile =>
      imagePath != null &&
      !_isNetworkUrl &&
      imagePath!.isNotEmpty;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    if (_isNetworkUrl) {
      return ClipRRect(
        borderRadius: AppRadii.md,
        child: Image.network(
          imagePath!,
          width: size,
          height: size,
          fit: BoxFit.cover,
          loadingBuilder: (context, child, progress) {
            if (progress == null) return child;
            return _PlaceholderBox(
              size: size,
              colorScheme: colorScheme,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                value: progress.expectedTotalBytes != null
                    ? progress.cumulativeBytesLoaded / progress.expectedTotalBytes!
                    : null,
              ),
            );
          },
          errorBuilder: (context, error, _) =>
              _PlaceholderBox(size: size, colorScheme: colorScheme),
        ),
      );
    }

    if (_isLocalFile) {
      return ClipRRect(
        borderRadius: AppRadii.md,
        child: Image.file(
          File(imagePath!),
          width: size,
          height: size,
          fit: BoxFit.cover,
          errorBuilder: (context, error, _) =>
              _PlaceholderBox(size: size, colorScheme: colorScheme),
        ),
      );
    }

    return _PlaceholderBox(size: size, colorScheme: colorScheme);
  }
}

class _PlaceholderBox extends StatelessWidget {
  const _PlaceholderBox({
    required this.colorScheme,
    required this.size,
    this.child,
  });

  final ColorScheme colorScheme;
  final double size;
  final Widget? child;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: colorScheme.primaryContainer,
        borderRadius: AppRadii.md,
      ),
      child: child ??
          Icon(
            Icons.inventory_2_outlined,
            color: colorScheme.onPrimaryContainer,
            size: size * 0.5,
          ),
    );
  }
}
