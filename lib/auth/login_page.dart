import 'package:flutter/material.dart';

import '../theme/miaged_components.dart';
import '../theme/miaged_theme.dart';
import 'authentication.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key, required this.authentication});

  final Authentication authentication;

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _formKey = GlobalKey<FormState>();
  final _login = TextEditingController();
  final _password = TextEditingController();
  bool _submitting = false;
  String? _error;

  @override
  void dispose() {
    _login.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_submitting) return;
    setState(() => _error = null);
    if (!_formKey.currentState!.validate()) return;

    FocusScope.of(context).unfocus();
    setState(() => _submitting = true);
    try {
      await widget.authentication.signIn(
        email: _login.text.trim(),
        password: _password.text,
      );
    } on AuthenticationFailure catch (error) {
      if (mounted) setState(() => _error = error.message);
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final form = Form(
      key: _formKey,
      child: AutofillGroup(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            MiagedHeading(
              'Connexion à MIAGED',
              style: theme.textTheme.headlineSmall,
            ),
            const SizedBox(height: 8),
            Text(
              'Connecte-toi pour accéder au catalogue.',
              style: theme.textTheme.bodyMedium,
            ),
            const SizedBox(height: 18),
            TextFormField(
              controller: _login,
              enabled: !_submitting,
              decoration: const InputDecoration(
                labelText: 'Login',
                prefixIcon: Icon(Icons.mail_outline, size: 19),
                helperText: 'Adresse e-mail de ton compte',
              ),
              keyboardType: TextInputType.emailAddress,
              textInputAction: TextInputAction.next,
              autofillHints: const [AutofillHints.username],
              autocorrect: false,
              validator: (value) => value == null || value.trim().isEmpty
                  ? 'Saisis ton login.'
                  : null,
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _password,
              enabled: !_submitting,
              decoration: const InputDecoration(
                labelText: 'Password',
                prefixIcon: Icon(Icons.lock_outline, size: 19),
              ),
              obscureText: true,
              textInputAction: TextInputAction.done,
              autofillHints: const [AutofillHints.password],
              autocorrect: false,
              enableSuggestions: false,
              validator: (value) => value == null || value.isEmpty
                  ? 'Saisis ton mot de passe.'
                  : null,
              onFieldSubmitted: (_) => _submit(),
            ),
            if (_error case final error?) ...[
              const SizedBox(height: 16),
              Semantics(
                liveRegion: true,
                child: Text(
                  error,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.error,
                  ),
                ),
              ),
            ],
            const SizedBox(height: 24),
            FilledButton(
              onPressed: _submitting ? null : _submit,
              child: Text(_submitting ? 'Connexion en cours…' : 'Se connecter'),
            ),
          ],
        ),
      ),
    );

    final viewport = MediaQuery.sizeOf(context);
    final wide = viewport.width >= 760;
    final loginSheet = DecoratedBox(
      decoration: BoxDecoration(
        color: MiagedPalette.surface,
        borderRadius: BorderRadius.circular(wide ? 22 : 28),
        border: wide ? Border.all(color: MiagedPalette.line) : null,
      ),
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          wide ? 34 : 22,
          wide ? 34 : 25,
          wide ? 34 : 22,
          32,
        ),
        child: form,
      ),
    );

    if (!wide) {
      return Scaffold(
        backgroundColor: MiagedPalette.surface,
        body: SafeArea(
          child: Align(
            alignment: Alignment.topCenter,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 500),
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Stack(
                      children: [
                        _LoginPhoto(
                          height: (viewport.height * .42).clamp(230.0, 355.0),
                        ),
                        const Positioned(
                          top: 48,
                          left: 0,
                          right: 0,
                          child: SizedBox(height: 58, child: _LoginHeader()),
                        ),
                      ],
                    ),
                    Transform.translate(
                      offset: const Offset(0, -26),
                      child: loginSheet,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const MiagedBrand(),
        bottom: const PreferredSize(
          preferredSize: Size.fromHeight(1),
          child: Divider(height: 1),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          child: MiagedFrame(
            maxWidth: 1030,
            child: Row(
              children: [
                Expanded(
                  flex: 6,
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(22),
                    child: _LoginPhoto(
                      height: viewport.height >= 740 ? 526 : 410,
                    ),
                  ),
                ),
                const SizedBox(width: 28),
                Expanded(flex: 5, child: loginSheet),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _LoginHeader extends StatelessWidget {
  const _LoginHeader();

  @override
  Widget build(BuildContext context) {
    return AppBar(
      primary: false,
      automaticallyImplyLeading: false,
      backgroundColor: Colors.transparent,
      forceMaterialTransparency: true,
      title: const MiagedBrand(fontSize: 26),
    );
  }
}

class _LoginPhoto extends StatelessWidget {
  const _LoginPhoto({required this.height});

  final double height;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: height,
      width: double.infinity,
      child: Image.asset(
        miagedLoginPhoto,
        fit: BoxFit.cover,
        alignment: const Alignment(.28, -.05),
        excludeFromSemantics: true,
      ),
    );
  }
}
