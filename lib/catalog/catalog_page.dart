import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../cart/cart_page.dart';
import '../cart/cart_write.dart';
import '../cart/shopping_cart.dart';
import '../theme/miaged_components.dart';
import '../theme/miaged_theme.dart';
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
  late Stream<List<String>> _cartItems;

  @override
  void initState() {
    super.initState();
    _clothes = widget.catalog.watchClothes();
    _cartItems = widget.cart.watchClothingIds(widget.userId);
  }

  @override
  void didUpdateWidget(covariant CatalogPage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.catalog != widget.catalog) {
      _clothes = widget.catalog.watchClothes();
    }
    if (oldWidget.cart != widget.cart || oldWidget.userId != widget.userId) {
      _cartItems = widget.cart.watchClothingIds(widget.userId);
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
    return StreamBuilder<List<String>>(
      key: ValueKey(widget.userId),
      stream: _cartItems,
      builder: (context, items) {
        final count = items.hasError ? null : items.data?.length;
        final compact = MediaQuery.sizeOf(context).width < 640;
        return Scaffold(
          appBar: AppBar(
            centerTitle: true,
            title: compact && _tab == 1
                ? Text(count == null ? 'Ton panier' : 'Ton panier ($count)')
                : compact && _tab == 2
                ? const Text('Profil')
                : const MiagedBrand(),
            actions: [
              if (_tab == 0 && !compact)
                const Padding(
                  padding: EdgeInsets.only(right: 24),
                  child: Center(child: Text('Catalogue')),
                ),
            ],
            bottom: const PreferredSize(
              preferredSize: Size.fromHeight(1),
              child: Divider(height: 1),
            ),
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
                      items: items,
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
          bottomNavigationBar: DecoratedBox(
            decoration: const BoxDecoration(
              color: MiagedPalette.surface,
              border: Border(top: BorderSide(color: MiagedPalette.line)),
            ),
            child: Align(
              alignment: Alignment.center,
              heightFactor: 1,
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 548),
                child: BottomNavigationBar(
                  backgroundColor: MiagedPalette.surface,
                  currentIndex: _tab,
                  type: BottomNavigationBarType.fixed,
                  selectedItemColor: MiagedPalette.accent,
                  unselectedItemColor: MiagedPalette.muted,
                  showUnselectedLabels: true,
                  onTap: (tab) => setState(() => _tab = tab),
                  items: [
                    const BottomNavigationBarItem(
                      icon: _TabIcon(Icons.checkroom_outlined),
                      activeIcon: _TabIcon(Icons.checkroom_rounded),
                      label: 'Acheter',
                    ),
                    BottomNavigationBarItem(
                      icon: _TabIcon(Icons.shopping_bag_outlined, count: count),
                      activeIcon: _TabIcon(
                        Icons.shopping_bag_rounded,
                        count: count,
                      ),
                      label: 'Panier',
                    ),
                    const BottomNavigationBarItem(
                      icon: _TabIcon(Icons.person_outline),
                      activeIcon: _TabIcon(Icons.person_rounded),
                      label: 'Profil',
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

class _TabIcon extends StatelessWidget {
  const _TabIcon(this.icon, {this.count});

  final IconData icon;
  final int? count;

  @override
  Widget build(BuildContext context) {
    final total = count;
    return Padding(
      padding: const EdgeInsets.only(bottom: 3, top: 2),
      child: Badge(
        isLabelVisible: total != null,
        backgroundColor: MiagedPalette.accent,
        textColor: MiagedPalette.surface,
        label: total == null
            ? null
            : Semantics(
                label: cartArticleCount(total),
                excludeSemantics: true,
                child: Text('$total'),
              ),
        child: Icon(icon, size: 22),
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
        constraints: const BoxConstraints(maxWidth: 1160),
        child: LayoutBuilder(
          builder: (context, constraints) {
            final width = constraints.maxWidth;
            final gutter = width >= 850 ? 30.0 : 14.0;
            final gap = width >= 850 ? 18.0 : 12.0;
            final textScale = math.max(
              1.0,
              MediaQuery.textScalerOf(context).scale(16) / 16,
            );
            final columns = switch (width) {
              >= 1050 => 4,
              >= 690 => 3,
              >= 350 when textScale < 1.7 => 2,
              _ => 1,
            };
            final cardWidth =
                (width - 2 * gutter - (columns - 1) * gap) / columns;
            final shortViewport = MediaQuery.sizeOf(context).height < 760;
            final imageHeight = (cardWidth * .92).clamp(
              123.0,
              shortViewport ? 214.0 : 250.0,
            );
            final count = clothes.length;
            return CustomScrollView(
              key: const PageStorageKey('catalog-clothes'),
              slivers: [
                SliverPadding(
                  padding: EdgeInsets.fromLTRB(
                    gutter,
                    8,
                    gutter,
                    width >= 850 ? 21 : 16,
                  ),
                  sliver: const SliverToBoxAdapter(child: _CatalogEditorial()),
                ),
                SliverPadding(
                  padding: EdgeInsets.fromLTRB(gutter, 0, gutter, 15),
                  sliver: SliverToBoxAdapter(
                    child: Wrap(
                      alignment: WrapAlignment.spaceBetween,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      spacing: 10,
                      runSpacing: 6,
                      children: [
                        const MiagedHeading('Tous les vêtements'),
                        Text(
                          count == 1 ? '1 pièce' : '$count pièces',
                          style: Theme.of(context).textTheme.labelLarge
                              ?.copyWith(color: MiagedPalette.accent),
                        ),
                      ],
                    ),
                  ),
                ),
                SliverPadding(
                  padding: EdgeInsets.fromLTRB(gutter, 0, gutter, 24),
                  sliver: SliverGrid.builder(
                    gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: columns,
                      crossAxisSpacing: gap,
                      mainAxisSpacing: gap,
                      mainAxisExtent: imageHeight + 73 * textScale,
                    ),
                    itemCount: count,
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
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _CatalogEditorial extends StatelessWidget {
  const _CatalogEditorial();

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return LayoutBuilder(
      builder: (context, constraints) {
        final compact = constraints.maxWidth < 540;
        final wide = constraints.maxWidth >= 900;
        final shortViewport = MediaQuery.sizeOf(context).height < 760;
        final height = compact
            ? 186.0
            : (wide && !shortViewport ? 250.0 : 192.0);
        return ClipRRect(
          borderRadius: BorderRadius.circular(16),
          child: ColoredBox(
            color: const Color(0xFFE8DED3),
            child: Stack(
              children: [
                Positioned.fill(
                  child: Align(
                    alignment: Alignment.centerRight,
                    child: FractionallySizedBox(
                      widthFactor: compact ? 1 : .76,
                      heightFactor: 1,
                      child: const DecoratedBox(
                        decoration: BoxDecoration(
                          image: DecorationImage(
                            image: AssetImage(miagedCatalogPhoto),
                            fit: BoxFit.cover,
                            alignment: Alignment(.70, -.83),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                const Positioned.fill(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          Color(0xFFE8DED3),
                          Color(0xECE8DED3),
                          Color(0x00E8DED3),
                        ],
                        stops: [.04, .37, .72],
                      ),
                    ),
                  ),
                ),
                ConstrainedBox(
                  constraints: BoxConstraints(minHeight: height),
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: FractionallySizedBox(
                      widthFactor: compact ? .65 : .51,
                      child: Padding(
                        padding: EdgeInsets.symmetric(
                          horizontal: compact ? 18 : 38,
                          vertical: 17,
                        ),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            MiagedHeading(
                              compact ? 'Le\nvestiaire' : 'Le vestiaire',
                              style:
                                  (compact
                                          ? text.displaySmall
                                          : text.displayMedium)
                                      ?.copyWith(
                                        fontSize: compact
                                            ? 31
                                            : (wide ? 54 : 40),
                                      ),
                            ),
                            const SizedBox(height: 9),
                            Text(
                              'Mode de seconde main',
                              style: text.bodyMedium?.copyWith(
                                color: MiagedPalette.muted,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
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
      child: MiagedPanel(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.checkroom_outlined,
              size: 32,
              color: MiagedPalette.accent,
            ),
            const SizedBox(height: 12),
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
