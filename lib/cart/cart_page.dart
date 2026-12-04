import 'package:flutter/material.dart';

import '../catalog/clothing.dart';
import '../catalog/clothing_photo.dart';
import '../theme/miaged_components.dart';
import '../theme/miaged_theme.dart';
import 'cart_write.dart';
import 'shopping_cart.dart';

String cartArticleCount(int count) =>
    count == 1 ? '1 article' : '$count articles';

class CartPage extends StatefulWidget {
  const CartPage({
    super.key,
    required this.cart,
    required this.userId,
    required this.catalog,
    required this.items,
  });

  final ShoppingCart cart;
  final String userId;
  final AsyncSnapshot<List<Clothing>> catalog;
  final AsyncSnapshot<List<String>> items;

  @override
  State<CartPage> createState() => _CartPageState();
}

class _CartPageState extends State<CartPage> {
  final Set<String> _removing = {};
  String? _error;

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
    final snapshot = widget.items;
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
    final articles = ids.isEmpty
        ? const MiagedPanel(
            child: Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.shopping_bag_outlined,
                    color: MiagedPalette.muted,
                    size: 32,
                  ),
                  SizedBox(height: 12),
                  Text('Ton panier est vide.'),
                ],
              ),
            ),
          )
        : ListView.separated(
            key: const PageStorageKey('cart-items'),
            itemCount: ids.length,
            padding: const EdgeInsets.only(bottom: 4),
            separatorBuilder: (_, _) => const Divider(height: 1),
            itemBuilder: (context, index) {
              final id = ids[index];
              return _CartRow(
                key: ValueKey(id),
                clothing: clothesById[id],
                onRemove: _removing.contains(id) ? null : () => _remove(id),
              );
            },
          );
    return MiagedFrame(
      maxWidth: 1050,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (MediaQuery.sizeOf(context).width >= 640)
            Wrap(
              spacing: 12,
              runSpacing: 8,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                MiagedHeading(
                  'Ton panier',
                  style: theme.textTheme.headlineMedium,
                ),
                Semantics(
                  liveRegion: true,
                  child: Text(
                    cartArticleCount(ids.length),
                    style: theme.textTheme.labelLarge?.copyWith(
                      color: MiagedPalette.accent,
                    ),
                  ),
                ),
              ],
            ),
          const SizedBox(height: 12),
          const Divider(height: 1),
          if (_error case final error?)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Semantics(
                liveRegion: true,
                child: Text(
                  error,
                  style: TextStyle(color: theme.colorScheme.error),
                ),
              ),
            ),
          Expanded(
            child: LayoutBuilder(
              builder: (context, constraints) {
                final wide = constraints.maxWidth >= 720;
                final summary = _CartTotal(
                  total: formatMad(totalCents / 100),
                  wide: wide,
                );
                if (wide) {
                  return Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(child: articles),
                      const SizedBox(width: 24),
                      SizedBox(width: 300, child: summary),
                    ],
                  );
                }
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Expanded(child: articles),
                    const SizedBox(height: 12),
                    summary,
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _CartTotal extends StatelessWidget {
  const _CartTotal({required this.total, required this.wide});

  final String total;
  final bool wide;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return MiagedPanel(
      color: wide ? MiagedPalette.surface : MiagedPalette.paper,
      bordered: wide,
      padding: EdgeInsets.symmetric(
        horizontal: wide ? 19 : 0,
        vertical: wide ? 20 : 10,
      ),
      child: Semantics(
        liveRegion: true,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (!wide) ...[
              const Divider(height: 1),
              const SizedBox(height: 12),
            ],
            Row(
              children: [
                Expanded(
                  child: Text('Total', style: theme.textTheme.titleMedium),
                ),
                const SizedBox(width: 8),
                Flexible(
                  child: Text(
                    total,
                    textAlign: TextAlign.end,
                    style: theme.textTheme.titleLarge,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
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
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 13),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: SizedBox.square(
              dimension: 78,
              child: item == null
                  ? ColoredBox(
                      color: colors.surfaceContainerHigh,
                      child: const Icon(Icons.image_not_supported_outlined),
                    )
                  : ClothingPhoto(clothing: item),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: theme.textTheme.titleMedium),
                if (item != null) ...[
                  Text('Taille ${item.size}', style: theme.textTheme.bodySmall),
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
            style: IconButton.styleFrom(foregroundColor: MiagedPalette.accent),
            icon: const Icon(Icons.close, size: 20),
          ),
        ],
      ),
    );
  }
}
