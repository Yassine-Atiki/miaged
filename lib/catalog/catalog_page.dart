import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../cart/cart_page.dart';
import '../cart/cart_write.dart';
import '../cart/shopping_cart.dart';
import 'clothing.dart';
import 'clothing_card.dart';
import 'clothing_catalog.dart';
import 'clothing_detail_page.dart';

class CatalogPage extends StatefulWidget {
  const CatalogPage({
    super.key,
    required this.catalog,
    required this.cart,
    required this.userId,
    required this.profileBuilder,
  });

  final ClothingCatalog catalog;
  final ShoppingCart cart;
  final String userId;
  final WidgetBuilder profileBuilder;

  @override
  State<CatalogPage> createState() => _CatalogPageState();
}

class _CatalogPageState extends State<CatalogPage> {
  int _tab = 0;
  late Stream<List<Clothing>> _clothes;

  @override
  void initState() {
    super.initState();
    _clothes = widget.catalog.watchClothes();
  }

  @override
  void didUpdateWidget(covariant CatalogPage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.catalog != widget.catalog) {
      _clothes = widget.catalog.watchClothes();
    }
  }

  Widget _buildCatalog(AsyncSnapshot<List<Clothing>> snapshot) {
    if (snapshot.hasError) {
      return _CatalogMessage(
        message: 'Impossible de charger le catalogue.',
        onRetry: () => setState(() => _clothes = widget.catalog.watchClothes()),
      );
    }
    final clothes = snapshot.data;
    if (clothes == null) {
      return const Center(
        child: CircularProgressIndicator(
          semanticsLabel: 'Chargement du catalogue',
        ),
      );
    }
    return clothes.isEmpty
        ? const _CatalogMessage(message: 'Aucun vêtement disponible.')
        : _ClothingGrid(
            clothes: clothes,
            addToCart: (id) => widget.cart.add(widget.userId, id),
          );
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(
        title: Text(const ['Catalogue', 'Panier', 'Profil'][_tab]),
      ),
      body: SafeArea(
        child: StreamBuilder<List<Clothing>>(
          stream: _clothes,
          builder: (context, snapshot) => IndexedStack(
            index: _tab,
            children: [
              _buildCatalog(snapshot),
              if (_tab == 1)
                CartPage(
                  key: ValueKey(widget.userId),
                  cart: widget.cart,
                  userId: widget.userId,
                  catalog: snapshot,
                )
              else
                const SizedBox.shrink(),
              if (_tab == 2)
                Builder(builder: widget.profileBuilder)
              else
                const SizedBox.shrink(),
            ],
          ),
        ),
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _tab,
        type: BottomNavigationBarType.fixed,
        selectedItemColor: colors.primary,
        unselectedItemColor: colors.onSurfaceVariant,
        showUnselectedLabels: true,
        onTap: (tab) => setState(() => _tab = tab),
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.checkroom_outlined),
            activeIcon: Icon(Icons.checkroom),
            label: 'Acheter',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.shopping_cart_outlined),
            activeIcon: Icon(Icons.shopping_cart),
            label: 'Panier',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.person_outline),
            activeIcon: Icon(Icons.person),
            label: 'Profil',
          ),
        ],
      ),
    );
  }
}

class _ClothingGrid extends StatelessWidget {
  const _ClothingGrid({required this.clothes, required this.addToCart});

  final List<Clothing> clothes;
  final AddToCart addToCart;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 1088),
        child: LayoutBuilder(
          builder: (context, constraints) {
            final columns = switch (constraints.maxWidth) {
              >= 960 => 3,
              >= 600 => 2,
              _ => 1,
            };
            final textScale = math.max(
              1.0,
              MediaQuery.textScalerOf(context).scale(16) / 16,
            );
            final imageHeight =
                ((constraints.maxWidth - 48 - (columns - 1) * 20) /
                        columns *
                        0.72)
                    .clamp(150.0, 320.0);
            return GridView.builder(
              key: const PageStorageKey('catalog-clothes'),
              padding: const EdgeInsets.all(24),
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: columns,
                crossAxisSpacing: 20,
                mainAxisSpacing: 20,
                mainAxisExtent: imageHeight + 126 * textScale,
              ),
              itemCount: clothes.length,
              itemBuilder: (context, index) {
                final item = clothes[index];
                return ClothingCard(
                  key: ValueKey(item.id),
                  clothing: item,
                  onTap: () => Navigator.of(context).push<void>(
                    MaterialPageRoute<void>(
                      builder: (_) => ClothingDetailPage(
                        clothing: item,
                        addToCart: addToCart,
                      ),
                    ),
                  ),
                );
              },
            );
          },
        ),
      ),
    );
  }
}

class _CatalogMessage extends StatelessWidget {
  const _CatalogMessage({required this.message, this.onRetry});

  final String message;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(message, textAlign: TextAlign.center),
            if (onRetry != null) ...[
              const SizedBox(height: 16),
              FilledButton(onPressed: onRetry, child: const Text('Réessayer')),
            ],
          ],
        ),
      ),
    );
  }
}
