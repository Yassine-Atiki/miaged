import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart'
    show FilteringTextInputFormatter, LengthLimitingTextInputFormatter;

import '../theme/miaged_components.dart';
import '../theme/miaged_theme.dart';
import 'clothing_draft.dart';

class AddClothingPage extends StatefulWidget {
  const AddClothingPage({
    super.key,
    required this.pickPhoto,
    required this.classify,
    required this.publish,
  });

  final Future<Uint8List?> Function() pickPhoto;
  final Future<ClothingCategory?> Function(Uint8List) classify;
  final Future<void> Function(ClothingDraft) publish;

  @override
  State<AddClothingPage> createState() => _AddClothingPageState();
}

class _AddClothingPageState extends State<AddClothingPage> {
  final _formKey = GlobalKey<FormState>();
  final _title = TextEditingController();
  final _categoryText = TextEditingController();
  final _size = TextEditingController();
  final _brand = TextEditingController();
  final _price = TextEditingController();
  Uint8List? _photo;
  ClothingCategory? _category;
  String? _error;
  bool _picking = false;
  bool _analyzing = false;
  bool _saving = false;

  bool get _busy => _picking || _analyzing || _saving;

  @override
  void dispose() {
    for (final controller in [_title, _categoryText, _size, _brand, _price]) {
      controller.dispose();
    }
    super.dispose();
  }

  Future<void> _importPhoto() async {
    if (_busy) return;
    setState(() => _picking = true);
    try {
      final photo = await widget.pickPhoto();
      if (!mounted || photo == null) return;
      setState(() {
        _photo = photo;
        _category = null;
        _categoryText.clear();
        _error = null;
        _analyzing = true;
      });
      final category = await widget.classify(photo);
      if (!mounted) return;
      setState(() {
        _category = category;
        _categoryText.text = category?.label ?? '';
        if (category == null) {
          _error = 'Vêtement non reconnu. Essaie une autre photo.';
        }
      });
    } on ClothingCreationFailure catch (failure) {
      if (mounted) setState(() => _error = failure.message);
    } finally {
      if (mounted) {
        setState(() {
          _picking = false;
          _analyzing = false;
        });
      }
    }
  }

  Future<void> _submit() async {
    final photo = _photo;
    final category = _category;
    if (_busy ||
        photo == null ||
        category == null ||
        !_formKey.currentState!.validate()) {
      return;
    }
    FocusScope.of(context).unfocus();
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      await widget.publish(
        ClothingDraft(
          title: _title.text.trim(),
          category: category,
          size: _size.text.trim(),
          brand: _brand.text.trim(),
          price: int.parse(_price.text),
          photo: photo,
        ),
      );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Vêtement ajouté au catalogue.')),
      );
      Navigator.of(context).pop();
    } on ClothingCreationFailure catch (failure) {
      if (mounted) setState(() => _error = failure.message);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Widget _textField(TextEditingController controller, String label, int max) =>
      TextFormField(
        controller: controller,
        enabled: !_saving,
        decoration: InputDecoration(labelText: label),
        textInputAction: TextInputAction.next,
        inputFormatters: [LengthLimitingTextInputFormatter(max)],
        validator: (value) => value == null || value.trim().isEmpty
            ? 'Renseigne ce champ.'
            : null,
      );

  Widget _photoPanel(BuildContext context, bool wide) {
    final theme = Theme.of(context);
    final photo = _photo;
    final detected = _category != null;
    return CustomPaint(
      painter: const _PhotoOutline(),
      child: Padding(
        padding: EdgeInsets.all(wide ? 18 : 13),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  flex: 5,
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(11),
                    child: ColoredBox(
                      color: MiagedPalette.sand,
                      child: AspectRatio(
                        aspectRatio: 1,
                        child: photo == null
                            ? const Icon(
                                Icons.add_photo_alternate_outlined,
                                size: 32,
                                color: MiagedPalette.muted,
                              )
                            : Image.memory(
                                photo,
                                fit: BoxFit.contain,
                                semanticLabel: 'Photo importée',
                              ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 13),
                Expanded(
                  flex: 6,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Icon(Icons.auto_awesome_outlined, size: 20),
                      const SizedBox(height: 7),
                      const MiagedHeading(
                        'Détection IA',
                        style: TextStyle(fontWeight: FontWeight.w700),
                      ),
                      const SizedBox(height: 6),
                      if (detected)
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: MiagedPalette.successSurface,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            'Catégorie détectée',
                            style: theme.textTheme.labelMedium?.copyWith(
                              color: MiagedPalette.success,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        )
                      else
                        Text(
                          _analyzing
                              ? 'Analyse de la photo…'
                              : 'Importe une photo pour détecter la catégorie.',
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: MiagedPalette.muted,
                          ),
                        ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 11),
            OutlinedButton.icon(
              onPressed: _busy ? null : _importPhoto,
              icon: const Icon(Icons.add_photo_alternate_outlined, size: 18),
              label: Text(
                photo == null ? 'Importer une photo' : 'Changer la photo',
              ),
            ),
            if (_analyzing) ...[
              const SizedBox(height: 10),
              const LinearProgressIndicator(
                semanticsLabel: 'Analyse de la photo',
              ),
            ],
            if (_error case final message?) ...[
              const SizedBox(height: 10),
              Semantics(
                liveRegion: true,
                child: Text(
                  message,
                  style: TextStyle(color: theme.colorScheme.error),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: !_saving,
      child: Scaffold(
        appBar: MiagedRouteBar(
          title: 'Ajouter un vêtement',
          onBack: _saving ? null : () => Navigator.of(context).maybePop(),
        ),
        body: SafeArea(
          child: SingleChildScrollView(
            child: MiagedFrame(
              maxWidth: 1040,
              child: Form(
                key: _formKey,
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    final wide = constraints.maxWidth >= 730;
                    final photo = _photoPanel(context, wide);
                    final details = MiagedPanel(
                      padding: EdgeInsets.all(wide ? 22 : 0),
                      color: wide ? MiagedPalette.surface : MiagedPalette.paper,
                      bordered: wide,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          const MiagedHeading('Fiche du vêtement'),
                          const SizedBox(height: 18),
                          _textField(_title, 'Titre', 100),
                          const SizedBox(height: 14),
                          TextFormField(
                            controller: _categoryText,
                            readOnly: true,
                            enableInteractiveSelection: false,
                            decoration: const InputDecoration(
                              labelText: 'Catégorie',
                              hintText: 'Définie par la photo',
                              prefixIcon: Icon(
                                Icons.checkroom_outlined,
                                size: 18,
                              ),
                            ),
                          ),
                          const SizedBox(height: 14),
                          _textField(_size, 'Taille', 30),
                          const SizedBox(height: 14),
                          _textField(_brand, 'Marque', 80),
                          const SizedBox(height: 14),
                          TextFormField(
                            controller: _price,
                            enabled: !_saving,
                            decoration: const InputDecoration(
                              labelText: 'Prix',
                              suffixText: 'MAD',
                            ),
                            keyboardType: TextInputType.number,
                            textInputAction: TextInputAction.done,
                            inputFormatters: [
                              FilteringTextInputFormatter.digitsOnly,
                              LengthLimitingTextInputFormatter(9),
                            ],
                            validator: (value) =>
                                int.tryParse(value ?? '') == null
                                ? 'Indique un prix en chiffres.'
                                : null,
                            onFieldSubmitted: (_) => _submit(),
                          ),
                          const SizedBox(height: 20),
                          FilledButton(
                            onPressed: _busy || _category == null
                                ? null
                                : _submit,
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(Icons.add, size: 19),
                                const SizedBox(width: 7),
                                Text(_saving ? 'Enregistrement…' : 'Valider'),
                              ],
                            ),
                          ),
                        ],
                      ),
                    );
                    if (wide) {
                      return Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(flex: 5, child: photo),
                          const SizedBox(width: 24),
                          Expanded(flex: 6, child: details),
                        ],
                      );
                    }
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [photo, const SizedBox(height: 14), details],
                    );
                  },
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _PhotoOutline extends CustomPainter {
  const _PhotoOutline();

  @override
  void paint(Canvas canvas, Size size) {
    final border = Path()
      ..addRRect(
        RRect.fromRectAndRadius(
          (Offset.zero & size).deflate(.5),
          const Radius.circular(13),
        ),
      );
    final paint = Paint()
      ..color = const Color(0xFFBBAEA1)
      ..style = PaintingStyle.stroke;
    for (final segment in border.computeMetrics()) {
      for (double start = 0; start < segment.length; start += 8) {
        final end = (start + 4).clamp(0.0, segment.length);
        canvas.drawPath(segment.extractPath(start, end), paint);
      }
    }
  }

  @override
  bool shouldRepaint(_PhotoOutline oldDelegate) => false;
}
