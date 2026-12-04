import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart'
    show FilteringTextInputFormatter, LengthLimitingTextInputFormatter;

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

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return PopScope(
      canPop: !_saving,
      child: Scaffold(
        appBar: AppBar(
          automaticallyImplyLeading: false,
          leadingWidth: 104,
          titleSpacing: 8,
          title: const Text('Ajouter un vêtement'),
          leading: TextButton.icon(
            onPressed: _saving ? null : () => Navigator.of(context).maybePop(),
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
                constraints: const BoxConstraints(maxWidth: 600),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      if (_photo case final photo?) ...[
                        ClipRRect(
                          borderRadius: BorderRadius.circular(14),
                          child: ColoredBox(
                            color: theme.colorScheme.surfaceContainerHigh,
                            child: SizedBox(
                              height: 210,
                              child: Image.memory(
                                photo,
                                fit: BoxFit.contain,
                                semanticLabel: 'Photo importée',
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 12),
                      ],
                      OutlinedButton.icon(
                        onPressed: _busy ? null : _importPhoto,
                        icon: const Icon(Icons.add_photo_alternate_outlined),
                        label: Text(
                          _photo == null
                              ? 'Importer une photo'
                              : 'Changer la photo',
                        ),
                      ),
                      const SizedBox(height: 8),
                      const Text(
                        'Gemini analyse la photo pour déterminer la catégorie.',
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
                      const SizedBox(height: 20),
                      _textField(_title, 'Titre', 100),
                      const SizedBox(height: 14),
                      TextFormField(
                        controller: _categoryText,
                        readOnly: true,
                        enableInteractiveSelection: false,
                        decoration: const InputDecoration(
                          labelText: 'Catégorie',
                          hintText: 'Définie par la photo',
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
                        validator: (value) => int.tryParse(value ?? '') == null
                            ? 'Indique un prix en chiffres.'
                            : null,
                        onFieldSubmitted: (_) => _submit(),
                      ),
                      const SizedBox(height: 20),
                      FilledButton(
                        onPressed: _busy || _category == null ? null : _submit,
                        child: Text(_saving ? 'Enregistrement…' : 'Valider'),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
