import 'package:flutter/material.dart';

import '../cart/cart_write.dart';
import '../theme/miaged_components.dart';
import '../theme/miaged_theme.dart';
import 'clothing.dart';
import 'clothing_photo.dart';

class ClothingDetailPage extends StatefulWidget {
  const ClothingDetailPage({
    super.key,
    required this.clothing,
    required this.addToCart,
  });

  final Clothing clothing;
  final AddToCart addToCart;

  @override
  State<ClothingDetailPage> createState() => _ClothingDetailPageState();
}

class _ClothingDetailPageState extends State<ClothingDetailPage> {
  bool _adding = false;
  bool _added = false;
  CartWriteFailure? _failure;

  Future<void> _addToCart() async {
    if (_adding) return;
    setState(() {
      _adding = true;
      _added = false;
      _failure = null;
    });

    CartWriteFailure? failure;
    try {
      await widget.addToCart(widget.clothing.id);
    } on CartWriteFailure catch (error) {
      failure = error;
    }

    if (!mounted) return;
    setState(() {
      _adding = false;
      _added = failure == null;
      _failure = failure;
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final clothing = widget.clothing;
    final photo = ClipRRect(
      borderRadius: BorderRadius.circular(13),
      child: AspectRatio(
        aspectRatio: 1.15,
        child: Semantics(
          image: true,
          label: 'Photo de ${clothing.title}',
          child: ClothingPhoto(clothing: clothing),
        ),
      ),
    );
    final information = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        MiagedHeading(clothing.title, style: theme.textTheme.headlineMedium),
        const SizedBox(height: 18),
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('Prix'),
            const SizedBox(width: 12),
            Flexible(
              child: Text(
                clothing.priceLabel,
                style: theme.textTheme.titleLarge?.copyWith(
                  color: MiagedPalette.accent,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 24),
        const Divider(height: 1),
        _ClothingAttribute(label: 'Catégorie', value: clothing.category),
        _ClothingAttribute(label: 'Taille', value: clothing.size),
        _ClothingAttribute(label: 'Marque', value: clothing.brand),
        const SizedBox(height: 20),
        FilledButton(
          onPressed: _adding ? null : _addToCart,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.shopping_bag_outlined, size: 19),
              const SizedBox(width: 8),
              Flexible(
                child: Text(_adding ? 'Ajout en cours…' : 'Ajouter au panier'),
              ),
            ],
          ),
        ),
        if (_added || _failure != null) ...[
          const SizedBox(height: 12),
          Semantics(
            liveRegion: true,
            child: Text(
              _failure?.message ?? 'Vêtement ajouté au panier.',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: _added
                    ? theme.colorScheme.primary
                    : theme.colorScheme.error,
              ),
            ),
          ),
        ],
      ],
    );

    return Scaffold(
      appBar: MiagedRouteBar(
        title: 'Détail du vêtement',
        showBrand: true,
        onBack: () => Navigator.of(context).maybePop(),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          child: MiagedFrame(
            maxWidth: 1080,
            child: LayoutBuilder(
              builder: (context, constraints) {
                final wide = constraints.maxWidth >= 720;
                final panel = MiagedPanel(
                  padding: EdgeInsets.all(wide ? 26 : 0),
                  color: wide ? MiagedPalette.surface : MiagedPalette.paper,
                  bordered: wide,
                  child: information,
                );
                if (wide) {
                  return Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Expanded(flex: 6, child: photo),
                      const SizedBox(width: 28),
                      Expanded(flex: 5, child: panel),
                    ],
                  );
                }
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [photo, const SizedBox(height: 14), panel],
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}

class _ClothingAttribute extends StatelessWidget {
  const _ClothingAttribute({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 10),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  label,
                  style: TextStyle(color: theme.colorScheme.onSurfaceVariant),
                ),
              ),
              const SizedBox(width: 12),
              Flexible(
                child: Align(
                  alignment: Alignment.centerRight,
                  child: Text(value, textAlign: TextAlign.end),
                ),
              ),
            ],
          ),
        ),
        const Divider(height: 1),
      ],
    );
  }
}
