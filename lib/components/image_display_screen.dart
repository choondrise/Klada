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
      child: Image.network(
        imageUrl,
        fit: BoxFit.cover,
      )
    );
  }
}