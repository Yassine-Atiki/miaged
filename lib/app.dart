import 'package:flutter/material.dart';

import 'auth/authentication.dart';
import 'auth/login_page.dart';
import 'catalog/catalog_page.dart';
import 'theme/miaged_theme.dart';

class MiagedApp extends StatelessWidget {
  const MiagedApp({super.key, required this.authentication});

  final Authentication authentication;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'MIAGED',
      theme: miagedTheme(),
      debugShowCheckedModeBanner: false,
      home: StreamBuilder<bool>(
        stream: authentication.signedIn,
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return Scaffold(
              appBar: AppBar(title: const Text('MIAGED')),
              body: const Center(
                child: Text('Connexion indisponible. Relance l’application.'),
              ),
            );
          }
          if (!snapshot.hasData) {
            return const Scaffold(
              body: Center(child: CircularProgressIndicator()),
            );
          }
          return snapshot.data!
              ? const CatalogPage()
              : LoginPage(authentication: authentication);
        },
      ),
    );
  }
}
