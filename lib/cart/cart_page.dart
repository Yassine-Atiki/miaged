import 'package:flutter/material.dart';

import '../catalog/clothing.dart';
import '../catalog/clothing_photo.dart';
import 'cart_write.dart';
import 'shopping_cart.dart';

class CartPage extends StatefulWidget {
  const CartPage({
    super.key,
    required this.cart,
    required this.userId,
    required this.catalog,
  });

  final ShoppingCart cart;
  final String userId;
  final AsyncSnapshot<List<Clothing>> catalog;

  @override
  State<CartPage> createState() => _CartPageState();
}

class _CartPageState extends State<CartPage> {
  late Stream<List<String>> _items;
  final Set<String> _removing = {};
  String? _error;

  @override
  void initState() {
    super.initState();
    _items = widget.cart.watchClothingIds(widget.userId);
  }

  @override
  void didUpdateWidget(covariant CartPage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.cart != widget.cart || oldWidget.userId != widget.userId) {
      _items = widget.cart.watchClothingIds(widget.userId);
    }
  }

  Future<void> _remove(String id) async {
    if (_removing.contains(id)) return;
    setState(() {
      _removing.add(id);
      _error = null;
    });
    try {
      await widget.cart.remove(widget.userId, id);
    } on CartWriteFailure catch (failure) {
      if (mounted) setState(() => _error = failure.message);
    } finally {
      if (mounted) setState(() => _removing.remove(id));
    }
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<List<String>>(
      stream: _items,
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return const Center(child: Text('Impossible de charger le panier.'));
        }
        final ids = snapshot.data;
        if (ids == null ||
            (ids.isNotEmpty &&
                !widget.catalog.hasData &&
                !widget.catalog.hasError)) {
          return const Center(
            child: CircularProgressIndicator(
              semanticsLabel: 'Chargement du panier',
            ),
          );
        }
        if (ids.isNotEmpty && widget.catalog.hasError) {
          return const Center(
            child: Text('Impossible de charger les vêtements du panier.'),
          );
        }

        final clothesById = {
          for (final clothing in widget.catalog.data ?? const <Clothing>[])
            clothing.id: clothing,
        };
        final totalCents = ids.fold<int>(
          0,
          (total, id) => total + ((clothesById[id]?.price ?? 0) * 100).round(),
        );
        final theme = Theme.of(context);
        final colors = theme.colorScheme;
        return Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 820),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (_error case final error?)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: Semantics(
                        liveRegion: true,
                        child: Text(
                          error,
                          style: TextStyle(color: colors.error),
                        ),
                      ),
                    ),
                  Expanded(
                    child: ids.isEmpty
                        ? const Center(child: Text('Ton panier est vide.'))
                        : ListView.separated(
                            key: const PageStorageKey('cart-items'),
                            itemCount: ids.length,
                            padding: const EdgeInsets.only(bottom: 12),
                            separatorBuilder: (_, _) =>
                                const SizedBox(height: 10),
                            itemBuilder: (context, index) {
                              final id = ids[index];
                              return _CartRow(
                                key: ValueKey(id),
                                clothing: clothesById[id],
                                onRemove: _removing.contains(id)
                                    ? null
                                    : () => _remove(id),
                              );
                            },
                          ),
                  ),
                  const Divider(height: 1),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(4, 14, 4, 2),
                    child: Semantics(
                      liveRegion: true,
                      child: Row(
                        children: [
                          Expanded(
                            child: Text(
                              'Total',
                              style: theme.textTheme.titleMedium,
                            ),
                          ),
                          Flexible(
                            child: Align(
                              alignment: Alignment.centerRight,
                              child: Text(
                                formatMad(totalCents / 100),
                                textAlign: TextAlign.end,
                                style: theme.textTheme.titleLarge?.copyWith(
                                  color: colors.primary,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class _CartRow extends StatelessWidget {
  const _CartRow({super.key, required this.clothing, required this.onRemove});

  final Clothing? clothing;
  final VoidCallback? onRemove;

  @override
  Widget build(BuildContext context) {
    final item = clothing;
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final title = item?.title ?? 'Article indisponible';
    return Card(
      margin: EdgeInsets.zero,
      color: colors.surfaceContainerLowest,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(color: colors.outlineVariant),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 12, 6, 12),
        child: Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: SizedBox.square(
                dimension: 76,
                child: item == null
                    ? ColoredBox(
                        color: colors.surfaceContainerHigh,
                        child: const Icon(Icons.image_not_supported_outlined),
                      )
                    : ClothingPhoto(clothing: item),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: theme.textTheme.titleMedium),
                  if (item != null) ...[
                    Text(
                      'Taille ${item.size}',
                      style: theme.textTheme.bodySmall,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      item.priceLabel,
                      style: TextStyle(color: colors.primary),
                    ),
                  ] else
                    Text('Prix indisponible', style: theme.textTheme.bodySmall),
                ],
              ),
            ),
            IconButton(
              tooltip: 'Retirer $title',
              onPressed: onRemove,
              icon: const Icon(Icons.close),
            ),
          ],
        ),
      ),
    );
  }
}
