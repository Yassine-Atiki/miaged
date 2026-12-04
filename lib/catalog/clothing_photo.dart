import 'dart:typed_data';

import 'package:flutter/material.dart';

import 'clothing.dart';
import 'clothing_photo_scope.dart';

class ClothingPhoto extends StatelessWidget {
  const ClothingPhoto({super.key, required this.clothing});

  final Clothing clothing;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final placeholder = ColoredBox(
      color: colors.surfaceContainerHigh,
      child: Center(
        child: Icon(
          Icons.image_not_supported_outlined,
          color: colors.onSurfaceVariant,
          semanticLabel: 'Image indisponible',
        ),
      ),
    );
    final source = clothing.imageUrl;
    if (source.startsWith('firestore:')) {
      final loader = ClothingPhotoScope.maybeLoaderOf(context);
      final imageId = source.substring('firestore:'.length);
      return loader == null || imageId.isEmpty
          ? placeholder
          : _StoredPhoto(
              key: ValueKey(imageId),
              imageId: imageId,
              loadImage: loader,
              fallback: placeholder,
            );
    }
    final uri = Uri.tryParse(source);
    if (uri != null && uri.scheme == 'https' && uri.host.isNotEmpty) {
      return Image.network(
        source,
        fit: BoxFit.cover,
        excludeFromSemantics: true,
        webHtmlElementStrategy: WebHtmlElementStrategy.fallback,
        errorBuilder: (_, _, _) => placeholder,
      );
    }
    if (source.startsWith('assets/catalog/')) {
      return Image.asset(
        source,
        fit: BoxFit.cover,
        excludeFromSemantics: true,
        errorBuilder: (_, _, _) => placeholder,
      );
    }
    return placeholder;
  }
}

class _StoredPhoto extends StatefulWidget {
  const _StoredPhoto({
    super.key,
    required this.imageId,
    required this.loadImage,
    required this.fallback,
  });

  final String imageId;
  final ClothingImageLoader loadImage;
  final Widget fallback;

  @override
  State<_StoredPhoto> createState() => _StoredPhotoState();
}

class _StoredPhotoState extends State<_StoredPhoto> {
  late final Future<Uint8List> _bytes = widget.loadImage(widget.imageId);

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<Uint8List>(
      future: _bytes,
      builder: (context, snapshot) {
        final bytes = snapshot.data;
        if (bytes == null) return widget.fallback;
        return Image.memory(
          bytes,
          fit: BoxFit.cover,
          excludeFromSemantics: true,
          errorBuilder: (_, _, _) => widget.fallback,
        );
      },
    );
  }
}
