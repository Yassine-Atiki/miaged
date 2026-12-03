import 'package:flutter/material.dart';

import 'clothing.dart';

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
