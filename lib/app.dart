import 'package:flutter/material.dart';

import 'auth/authentication.dart';
import 'auth/login_page.dart';
import 'cart/cart_write.dart';
import 'catalog/catalog_page.dart';
import 'catalog/clothing_catalog.dart';
import 'theme/miaged_theme.dart';

class MiagedApp extends StatelessWidget {
  const MiagedApp({
    super.key,
    required this.authentication,
    required this.catalog,
    required this.addToCart,
  });

  final Authentication authentication;
  final ClothingCatalog catalog;
  final AddToCart addToCart;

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
              ? CatalogPage(catalog: catalog, addToCart: addToCart)
              : LoginPage(authentication: authentication);
        },
      ),
    );
  }
}
