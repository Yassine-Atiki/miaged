import 'package:flutter/material.dart';

import 'clothing.dart';
import 'clothing_photo.dart';

class ClothingPreviewPage extends StatelessWidget {
  const ClothingPreviewPage({super.key, required this.clothing});

  final Clothing clothing;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Détail du vêtement')),
      body: SafeArea(
        child: Align(
          alignment: Alignment.topCenter,
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 480),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(14),
                    child: AspectRatio(
                      aspectRatio: 4 / 3,
                      child: ClothingPhoto(clothing: clothing),
                    ),
                  ),
                  const SizedBox(height: 18),
                  Text(
                    clothing.title,
                    style: Theme.of(context).textTheme.headlineSmall,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
