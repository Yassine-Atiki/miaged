import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../auth/authentication.dart';
import '../theme/miaged_components.dart';
import '../theme/miaged_theme.dart';
import 'change_password_dialog.dart';
import 'profile_repository.dart';
import 'user_profile.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({
    super.key,
    required this.userId,
    required this.repository,
    required this.authentication,
    required this.addClothingBuilder,
  });

  final String userId;
  final ProfileRepository repository;
  final Authentication authentication;
  final WidgetBuilder addClothingBuilder;

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  late Future<UserProfile> _profile;

  @override
  void initState() {
    super.initState();
    _profile = widget.repository.load(widget.userId);
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<UserProfile>(
      future: _profile,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(
            child: CircularProgressIndicator(
              semanticsLabel: 'Chargement du profil',
            ),
          );
        }
        if (snapshot.hasError) {
          final error = snapshot.error;
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    error is ProfileFailure
                        ? error.message
                        : 'Impossible de charger le profil.',
                  ),
                  const SizedBox(height: 12),
                  FilledButton(
                    onPressed: () => setState(
                      () => _profile = widget.repository.load(widget.userId),
                    ),
                    child: const Text('Réessayer'),
                  ),
                  TextButton(
                    onPressed: () async {
                      try {
                        await widget.authentication.signOut();
                      } on AuthenticationFailure catch (failure) {
                        if (context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(content: Text(failure.message)),
                          );
                        }
                      }
                    },
                    child: const Text('Se déconnecter'),
                  ),
                ],
              ),
            ),
          );
        }
        return _ProfileForm(
          profile: snapshot.data!,
          repository: widget.repository,
          authentication: widget.authentication,
          addClothingBuilder: widget.addClothingBuilder,
          userId: widget.userId,
        );
      },
    );
  }
}

class _ProfileForm extends StatefulWidget {
  const _ProfileForm({
    required this.profile,
    required this.repository,
    required this.authentication,
    required this.addClothingBuilder,
    required this.userId,
  });

  final UserProfile profile;
  final ProfileRepository repository;
  final Authentication authentication;
  final WidgetBuilder addClothingBuilder;
  final String userId;

  @override
  State<_ProfileForm> createState() => _ProfileFormState();
}

class _ProfileFormState extends State<_ProfileForm> {
  final _form = GlobalKey<FormState>();
  late final _birthday = TextEditingController(
    text: widget.profile.displayBirthday,
  );
  late final _address = TextEditingController(text: widget.profile.address);
  late final _postalCode = TextEditingController(
    text: widget.profile.postalCode,
  );
  late final _city = TextEditingController(text: widget.profile.city);
  bool _saving = false;
  bool _signingOut = false;
  bool _isError = false;
  String? _message;

  bool get _busy => _saving || _signingOut;

  @override
  void dispose() {
    _birthday.dispose();
    _address.dispose();
    _postalCode.dispose();
    _city.dispose();
    super.dispose();
  }

  String? _validateBirthday(String? value) {
    final input = value?.trim() ?? '';
    if (input.isEmpty) return null;
    final date = UserProfile.parseBirthday(input);
    if (date == null) return 'Saisis une date valide au format JJ/MM/AAAA.';
    if (date.isAfter(DateUtils.dateOnly(DateTime.now()))) {
      return 'L’anniversaire doit être dans le passé.';
    }
    return null;
  }

  Future<void> _save() async {
    if (_busy || !_form.currentState!.validate()) return;
    FocusScope.of(context).unfocus();
    setState(() {
      _saving = true;
      _message = null;
    });
    try {
      await widget.repository.save(
        widget.userId,
        UserProfile(
          login: widget.profile.login,
          birthday: UserProfile.parseBirthday(_birthday.text.trim()),
          address: _address.text.trim(),
          postalCode: _postalCode.text,
          city: _city.text.trim(),
        ),
      );
      if (mounted) _showMessage('Profil enregistré.');
    } on ProfileFailure catch (failure) {
      if (mounted) _showMessage(failure.message, error: true);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _changePassword() async {
    final changed = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (_) => ChangePasswordDialog(
        authentication: widget.authentication,
        userId: widget.userId,
      ),
    );
    if (mounted && changed == true) _showMessage('Mot de passe modifié.');
  }

  Future<void> _signOut() async {
    if (_busy) return;
    setState(() {
      _signingOut = true;
      _message = null;
    });
    try {
      await widget.authentication.signOut();
    } on AuthenticationFailure catch (failure) {
      if (mounted) _showMessage(failure.message, error: true);
    } finally {
      if (mounted) setState(() => _signingOut = false);
    }
  }

  void _showMessage(String message, {bool error = false}) {
    setState(() {
      _message = message;
      _isError = error;
    });
  }

  void _openAddClothing() {
    Navigator.of(
      context,
    ).push<void>(MaterialPageRoute<void>(builder: widget.addClothingBuilder));
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final inputs = Form(
      key: _form,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          MiagedHeading(
            'Mes informations',
            style: theme.textTheme.headlineSmall,
          ),
          const SizedBox(height: 20),
          TextFormField(
            initialValue: widget.profile.login,
            readOnly: true,
            decoration: const InputDecoration(labelText: 'Login'),
          ),
          const SizedBox(height: 14),
          TextFormField(
            initialValue: '********',
            readOnly: true,
            obscureText: true,
            enableInteractiveSelection: false,
            decoration: InputDecoration(
              labelText: 'Password',
              suffixIcon: IconButton(
                tooltip: 'Modifier le mot de passe',
                onPressed: _busy ? null : _changePassword,
                icon: const Icon(Icons.edit_outlined),
              ),
            ),
          ),
          const SizedBox(height: 14),
          TextFormField(
            controller: _birthday,
            enabled: !_busy,
            decoration: const InputDecoration(
              labelText: 'Anniversaire',
              hintText: 'JJ/MM/AAAA',
            ),
            keyboardType: TextInputType.datetime,
            textInputAction: TextInputAction.next,
            inputFormatters: [
              FilteringTextInputFormatter.allow(RegExp(r'[0-9/]')),
              LengthLimitingTextInputFormatter(10),
            ],
            validator: _validateBirthday,
          ),
          const SizedBox(height: 14),
          TextFormField(
            controller: _address,
            enabled: !_busy,
            decoration: const InputDecoration(labelText: 'Adresse'),
            textInputAction: TextInputAction.next,
            inputFormatters: [LengthLimitingTextInputFormatter(200)],
          ),
          const SizedBox(height: 14),
          TextFormField(
            controller: _postalCode,
            enabled: !_busy,
            decoration: const InputDecoration(labelText: 'Code postal'),
            keyboardType: TextInputType.number,
            textInputAction: TextInputAction.next,
            inputFormatters: [
              FilteringTextInputFormatter.digitsOnly,
              LengthLimitingTextInputFormatter(16),
            ],
          ),
          const SizedBox(height: 14),
          TextFormField(
            controller: _city,
            enabled: !_busy,
            decoration: const InputDecoration(labelText: 'Ville'),
            textInputAction: TextInputAction.done,
            inputFormatters: [LengthLimitingTextInputFormatter(80)],
            onFieldSubmitted: (_) => _save(),
          ),
          const SizedBox(height: 20),
          FilledButton(
            onPressed: _busy ? null : _save,
            child: Text(_saving ? 'Enregistrement…' : 'Valider'),
          ),
          if (_message case final message?)
            Padding(
              padding: const EdgeInsets.only(top: 12),
              child: Semantics(
                liveRegion: true,
                child: Text(
                  message,
                  style: TextStyle(
                    color: _isError
                        ? theme.colorScheme.error
                        : theme.colorScheme.primary,
                  ),
                ),
              ),
            ),
        ],
      ),
    );

    const identity = Center(
      child: CircleAvatar(
        radius: 34,
        backgroundColor: MiagedPalette.sand,
        foregroundColor: MiagedPalette.accent,
        child: Icon(Icons.person_outline_rounded, size: 32),
      ),
    );
    final actions = MiagedPanel(
      padding: const EdgeInsets.all(15),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          OutlinedButton.icon(
            onPressed: _busy ? null : _openAddClothing,
            icon: const Icon(Icons.add, size: 18),
            label: const Text('Ajouter un vêtement'),
          ),
          const SizedBox(height: 8),
          OutlinedButton.icon(
            onPressed: _busy ? null : _signOut,
            icon: const Icon(Icons.logout_outlined, size: 18),
            label: Text(_signingOut ? 'Déconnexion…' : 'Se déconnecter'),
          ),
        ],
      ),
    );

    return SingleChildScrollView(
      child: MiagedFrame(
        maxWidth: 990,
        child: LayoutBuilder(
          builder: (context, constraints) {
            final wide = constraints.maxWidth >= 730;
            final panel = MiagedPanel(
              padding: EdgeInsets.all(wide ? 28 : 18),
              child: inputs,
            );
            if (wide) {
              return Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(flex: 7, child: panel),
                  const SizedBox(width: 24),
                  Expanded(
                    flex: 4,
                    child: Column(
                      children: [identity, const SizedBox(height: 18), actions],
                    ),
                  ),
                ],
              );
            }
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                identity,
                const SizedBox(height: 16),
                panel,
                const SizedBox(height: 14),
                actions,
              ],
            );
          },
        ),
      ),
    );
  }
}
