typedef AddToCart = Future<void> Function(String clothingId);

class CartWriteFailure implements Exception {
  const CartWriteFailure(this.message);

  final String message;
}
