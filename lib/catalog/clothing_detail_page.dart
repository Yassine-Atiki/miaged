import 'package:flutter/material.dart';

import '../cart/cart_write.dart';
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
      borderRadius: BorderRadius.circular(14),
      child: AspectRatio(
        aspectRatio: 4 / 3,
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
        Text(clothing.title, style: theme.textTheme.headlineMedium),
        const SizedBox(height: 20),
        _ClothingAttribute(label: 'Catégorie', value: clothing.category),
        _ClothingAttribute(label: 'Taille', value: clothing.size),
        _ClothingAttribute(label: 'Marque', value: clothing.brand),
        _ClothingAttribute(
          label: 'Prix',
          value: clothing.priceLabel,
          highlight: true,
        ),
        const SizedBox(height: 20),
        FilledButton(
          onPressed: _adding ? null : _addToCart,
          child: Text(_adding ? 'Ajout en cours…' : 'Ajouter au panier'),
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
      appBar: AppBar(
        automaticallyImplyLeading: false,
        leadingWidth: 104,
        titleSpacing: 8,
        title: const Text('Détail du vêtement'),
        leading: TextButton.icon(
          onPressed: () => Navigator.of(context).maybePop(),
          style: TextButton.styleFrom(
            foregroundColor: theme.appBarTheme.foregroundColor,
          ),
          icon: const Icon(Icons.arrow_back, size: 18),
          label: const Text('Retour'),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 980),
              child: LayoutBuilder(
                builder: (context, constraints) => constraints.maxWidth >= 720
                    ? Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(child: photo),
                          const SizedBox(width: 32),
                          Expanded(child: information),
                        ],
                      )
                    : Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          photo,
                          const SizedBox(height: 20),
                          information,
                        ],
                      ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _ClothingAttribute extends StatelessWidget {
  const _ClothingAttribute({
    required this.label,
    required this.value,
    this.highlight = false,
  });

  final String label;
  final String value;
  final bool highlight;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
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
                  child: Text(
                    value,
                    textAlign: TextAlign.end,
                    style: highlight
                        ? TextStyle(
                            color: theme.colorScheme.primary,
                            fontWeight: FontWeight.bold,
                          )
                        : null,
                  ),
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
