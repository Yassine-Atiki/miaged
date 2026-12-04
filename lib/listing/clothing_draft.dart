import 'dart:typed_data';

enum ClothingCategory {
  top('Haut'),
  pants('Pantalon'),
  shorts('Short'),
  jacket('Veste');

  const ClothingCategory(this.label);

  final String label;
}

class ClothingDraft {
  const ClothingDraft({
    required this.title,
    required this.category,
    required this.size,
    required this.brand,
    required this.price,
    required this.photo,
  });

  final String title;
  final ClothingCategory category;
  final String size;
  final String brand;
  final int price;
  final Uint8List photo;
}

class ClothingCreationFailure implements Exception {
  const ClothingCreationFailure(this.message);

  final String message;
}
