
import 'package:flutter/material.dart';

class CoverImage extends StatelessWidget {
  final String? url;
  final double width;

  const CoverImage({
    super.key,
    required this.url,
    this.width = 65,
  });

  @override
  Widget build(BuildContext context) {
    if (url == null) {
      return SizedBox(
        width: width,
        height: width * 1.4,
        child: const Icon(Icons.menu_book_rounded),
      );
    }

    return Image.network(
      url!,
      width: width,
      height: width * 1.4,
      fit: BoxFit.cover,
      loadingBuilder: (context, child, loadingProgress) {
        if (loadingProgress == null) {
          return child;
        }

        return SizedBox(
          width: width,
          height: width * 1.4,
          child: const Center(
            child: CircularProgressIndicator(strokeWidth: 2),
          ),
        );
      },
      errorBuilder: (context, error, stackTrace) {
        return SizedBox(
          width: width,
          height: width * 1.4,
          child: const Icon(Icons.menu_book_rounded),
        );
      },
    );
  }
}
