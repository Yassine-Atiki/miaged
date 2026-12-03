import 'clothing.dart';

abstract interface class ClothingCatalog {
  Stream<List<Clothing>> watchClothes();
}
