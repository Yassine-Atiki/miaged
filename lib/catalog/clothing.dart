class Clothing {
  const Clothing({
    required this.id,
    required this.title,
    required this.category,
    required this.brand,
    required this.size,
    required this.price,
    required this.imageUrl,
  });

  final String id;
  final String title;
  final String category;
  final String brand;
  final String size;
  final num price;
  final String imageUrl;

  factory Clothing.fromDocument(String id, Map<String, dynamic> data) {
    String readText(String field) {
      final value = data[field];
      if (value is! String || value.trim().isEmpty) {
        throw FormatException('Champ manquant ou invalide : $field');
      }
      return value.trim();
    }

    final price = data['price'];
    if (price is! num || !price.isFinite || price < 0) {
      throw const FormatException('Prix invalide');
    }

    return Clothing(
      id: id,
      title: readText('title'),
      category: readText('category'),
      brand: readText('brand'),
      size: readText('size'),
      price: price,
      imageUrl: readText('imageUrl'),
    );
  }

  String get priceLabel => formatMad(price);
}

String formatMad(num price) {
  final amount = price == price.truncate()
      ? price.toStringAsFixed(0)
      : price.toStringAsFixed(2).replaceFirst('.', ',');
  return '$amount MAD';
}
