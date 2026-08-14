import 'dart:io';

import 'package:flutter/material.dart';

class PlantPhoto extends StatelessWidget {
  final String? source;
  final double width;
  final double height;
  final double radius;
  final double iconSize;

  const PlantPhoto({
    super.key,
    required this.source,
    required this.width,
    required this.height,
    required this.radius,
    required this.iconSize,
  });

  @override
  Widget build(BuildContext context) {
    final imageSource = source?.trim();

    if (imageSource == null || imageSource.isEmpty) {
      return buildDefaultImage();
    }

    if (imageSource.startsWith('http://') ||
        imageSource.startsWith('https://')) {
      return ClipRRect(
        borderRadius: BorderRadius.circular(radius),
        child: Image.network(
          imageSource,
          width: width,
          height: height,
          fit: BoxFit.cover,
          loadingBuilder: (
            BuildContext context,
            Widget child,
            ImageChunkEvent? loadingProgress,
          ) {
            if (loadingProgress == null) {
              return child;
            }

            return buildLoadingImage();
          },
          errorBuilder: (
            BuildContext context,
            Object error,
            StackTrace? stackTrace,
          ) {
            return buildBrokenImage();
          },
        ),
      );
    }

    return ClipRRect(
      borderRadius: BorderRadius.circular(radius),
      child: Image.file(
        File(imageSource),
        width: width,
        height: height,
        fit: BoxFit.cover,
        errorBuilder: (
          BuildContext context,
          Object error,
          StackTrace? stackTrace,
        ) {
          return buildBrokenImage();
        },
      ),
    );
  }

  Widget buildDefaultImage() {
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: const Color(0xFFFBE4EA),
        borderRadius: BorderRadius.circular(radius),
      ),
      child: Icon(
        Icons.local_florist,
        size: iconSize,
        color: const Color(0xFFE88AA5),
      ),
    );
  }

  Widget buildBrokenImage() {
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: const Color(0xFFFBE4EA),
        borderRadius: BorderRadius.circular(radius),
      ),
      child: Icon(
        Icons.broken_image_outlined,
        size: iconSize,
        color: Colors.redAccent,
      ),
    );
  }

  Widget buildLoadingImage() {
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: const Color(0xFFFBE4EA),
        borderRadius: BorderRadius.circular(radius),
      ),
      child: const Center(
        child: SizedBox(
          width: 24,
          height: 24,
          child: CircularProgressIndicator(
            strokeWidth: 2,
            color: Color(0xFFE88AA5),
          ),
        ),
      ),
    );
  }
}
