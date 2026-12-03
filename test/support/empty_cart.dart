import 'package:miaged2/cart/shopping_cart.dart';

class EmptyCart implements ShoppingCart {
  const EmptyCart();

  @override
  Stream<List<String>> watchClothingIds(String userId) =>
      Stream.value(const []);

  @override
  Future<void> add(String userId, String clothingId) async {}

  @override
  Future<void> remove(String userId, String clothingId) async {}
}
