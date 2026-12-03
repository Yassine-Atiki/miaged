abstract interface class ShoppingCart {
  Stream<List<String>> watchClothingIds(String userId);

  Future<void> add(String userId, String clothingId);

  Future<void> remove(String userId, String clothingId);
}
