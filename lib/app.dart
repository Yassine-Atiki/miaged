import 'package:flutter/material.dart';

import 'auth/authentication.dart';
import 'auth/login_page.dart';
import 'cart/shopping_cart.dart';
import 'catalog/catalog_page.dart';
import 'catalog/clothing_catalog.dart';
import 'catalog/clothing_photo_scope.dart';
import 'profile/profile_page.dart';
import 'profile/profile_repository.dart';
import 'theme/miaged_theme.dart';

class MiagedApp extends StatelessWidget {
  const MiagedApp({
    super.key,
    required this.authentication,
    required this.catalog,
    required this.cart,
    required this.profiles,
    required this.createClothing,
    this.loadClothingImage,
  });

  final Authentication authentication;
  final ClothingCatalog catalog;
  final ShoppingCart cart;
  final ProfileRepository profiles;
  final Widget Function(String) createClothing;
  final ClothingImageLoader? loadClothingImage;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'MIAGED',
      theme: miagedTheme(),
      debugShowCheckedModeBanner: false,
      builder: (context, child) {
        final loader = loadClothingImage;
        return loader == null
            ? child!
            : ClothingPhotoScope(loadImage: loader, child: child!);
      },
      home: StreamBuilder<String?>(
        stream: authentication.signedInUserId,
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return Scaffold(
              appBar: AppBar(title: const Text('MIAGED')),
              body: const Center(
                child: Text('Connexion indisponible. Relance l’application.'),
              ),
            );
          }
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Scaffold(
              body: Center(child: CircularProgressIndicator()),
            );
          }
          final userId = snapshot.data;
          return userId == null
              ? LoginPage(authentication: authentication)
              : CatalogPage(
                  key: ValueKey(userId),
                  catalog: catalog,
                  cart: cart,
                  userId: userId,
                  profileBuilder: (_) => ProfilePage(
                    userId: userId,
                    repository: profiles,
                    addClothingBuilder: (_) => createClothing(userId),
                    authentication: authentication,
                  ),
                );
        },
      ),
    );
  }
}
