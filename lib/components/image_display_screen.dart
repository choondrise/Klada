import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

class ImageDisplayScreen extends StatelessWidget {

  final String imageUrl;

  const ImageDisplayScreen({
    super.key,
    required this.imageUrl,
  });

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(8),
      child: CachedNetworkImage(
        imageUrl: imageUrl,
        placeholder: (context, url) => Container(
          color: Colors.grey[300], // Placeholder color
          width: 1000, // Adjust placeholder width
          height: 500, // Adjust placeholder height
          child: Icon(Icons.image, size: 50, color: Colors.grey[600]), // Placeholder icon
        ), // Placeholder widget while loading
        errorWidget: (context, url, error) => const Icon(Icons.error), // Error widget if image fails to load
      ),
    );
  }
}