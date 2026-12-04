import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';

import 'app.dart';
import 'auth/firebase_authentication.dart';
import 'cart/firestore_cart.dart';
import 'catalog/firestore_clothing_catalog.dart';
import 'firebase_options.dart';
import 'profile/firestore_profiles.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  final firestore = FirebaseFirestore.instance;
  final cart = FirestoreCart(firestore);
  runApp(
    MiagedApp(
      authentication: FirebaseAuthentication(),
      catalog: FirestoreClothingCatalog(firestore),
      cart: cart,
      profiles: FirestoreProfiles(firestore, FirebaseAuth.instance),
    ),
  );
}
