import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_app_check/firebase_app_check.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import 'app.dart';
import 'auth/firebase_authentication.dart';
import 'cart/firestore_cart.dart';
import 'catalog/firestore_clothing_catalog.dart';
import 'firebase_options.dart';
import 'listing/add_clothing_page.dart';
import 'listing/clothing_photo_picker.dart';
import 'listing/firestore_clothing_publications.dart';
import 'listing/gemini_clothing_classifier.dart';
import 'profile/firestore_profiles.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  final appCheckReady = await _configureAppCheck();
  final firestore = FirebaseFirestore.instance;
  final publications = FirestoreClothingPublications(firestore);
  final classifier = GeminiClothingClassifier(appCheckReady: appCheckReady);
  runApp(
    MiagedApp(
      authentication: FirebaseAuthentication(),
      catalog: FirestoreClothingCatalog(firestore),
      cart: FirestoreCart(firestore),
      profiles: FirestoreProfiles(firestore, FirebaseAuth.instance),
      loadClothingImage: publications.loadImage,
      createClothing: (userId) => AddClothingPage(
        pickPhoto: pickClothingPhoto,
        classify: classifier.classify,
        publish: (draft) => publications.publish(userId, draft),
      ),
    ),
  );
}

Future<bool> _configureAppCheck() async {
  if (!kIsWeb) return false;
  const debugToken = String.fromEnvironment('MIAGED_APP_CHECK_DEBUG_TOKEN');
  const siteKey = String.fromEnvironment('MIAGED_APP_CHECK_SITE_KEY');
  final WebProvider? provider = kDebugMode && debugToken.isNotEmpty
      ? WebDebugProvider(debugToken: debugToken)
      : siteKey.isNotEmpty
      ? ReCaptchaEnterpriseProvider(siteKey)
      : null;
  if (provider == null) return false;
  try {
    await FirebaseAppCheck.instance.activate(providerWeb: provider);
    return true;
  } on FirebaseException catch (error) {
    debugPrint('Initialisation App Check : ${error.code}');
    return false;
  }
}
