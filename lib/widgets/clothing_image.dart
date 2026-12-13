import 'dart:convert';

import 'package:flutter/material.dart';

class ClothingImage extends StatelessWidget {
  const ClothingImage({
    super.key,
    required this.image,
    this.fit = BoxFit.cover,
    this.width,
    this.height,
    this.placeholder,
    this.errorWidget,
  });

  final String image;
  final BoxFit fit;
  final double? width;
  final double? height;
  final Widget? placeholder;
  final Widget? errorWidget;

  Widget _fallback(BuildContext context, {bool error = false}) {
    return error
        ? errorWidget ??
              const Center(
                child: Icon(
                  Icons.image_not_supported_outlined,
                  color: Color(0xFFB3A69B),
                  size: 32,
                ),
              )
        : placeholder ??
              const Center(
                child: Icon(
                  Icons.checkroom_outlined,
                  color: Color(0xFFB3A69B),
                  size: 32,
                ),
              );
  }

  @override
  Widget build(BuildContext context) {
    final path = image.trim();

    if (path.isEmpty) {
      return _fallback(context);
    }

    if (path.startsWith('assets/')) {
      return Image.asset(
        path,
        width: width,
        height: height,
        fit: fit,
        errorBuilder: (_, __, ___) => _fallback(context, error: true),
      );
    }

    if (path.startsWith('data:image/')) {
      try {
        final commaIndex = path.indexOf(',');
        if (commaIndex < 0) {
          return _fallback(context, error: true);
        }

        final bytes = base64Decode(path.substring(commaIndex + 1));

        return Image.memory(
          bytes,
          width: width,
          height: height,
          fit: fit,
          errorBuilder: (_, __, ___) => _fallback(context, error: true),
        );
      } catch (_) {
        return _fallback(context, error: true);
      }
    }

    return Image.network(
      path,
      width: width,
      height: height,
      fit: fit,
      errorBuilder: (_, __, ___) => _fallback(context, error: true),
    );
  }
}
