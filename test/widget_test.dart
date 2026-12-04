import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:miaged2/app.dart';
import 'package:miaged2/auth/authentication.dart';
import 'package:miaged2/catalog/clothing.dart';
import 'package:miaged2/catalog/clothing_catalog.dart';
import 'package:miaged2/profile/profile_repository.dart';
import 'package:miaged2/profile/user_profile.dart';

import 'support/empty_cart.dart';

void main() {
  late _TestAuthentication auth;

  setUp(() {
    auth = _TestAuthentication();
  });
  tearDown(() async => auth.states.close());

  Future<void> openLogin(WidgetTester tester) async {
    await tester.pumpWidget(
      MiagedApp(
        authentication: auth,
        catalog: _EmptyCatalog(),
        cart: const EmptyCart(),
        profiles: _EmptyProfiles(),
        createClothing: (_) => const SizedBox.shrink(),
      ),
    );
    auth.states.add(null);
    await tester.pumpAndSettle();
  }

  Future<void> enterCredentials(WidgetTester tester) async {
    final fields = find.byType(TextFormField);
    await tester.enterText(fields.at(0), 'demo@miaged.example');
    await tester.enterText(fields.at(1), ' test-password ');
  }

  testWidgets('shows the MIAGED login and masks the password', (tester) async {
    await openLogin(tester);

    expect(find.text('MIAGED'), findsOneWidget);
    expect(find.text('Login'), findsOneWidget);
    expect(find.text('Password'), findsOneWidget);
    expect(find.widgetWithText(FilledButton, 'Se connecter'), findsOneWidget);
    final password = tester.widget<EditableText>(
      find.byType(EditableText).last,
    );
    expect(password.obscureText, isTrue);
  });

  testWidgets('rejects empty fields before contacting Firebase', (
    tester,
  ) async {
    await openLogin(tester);
    await tester.tap(find.text('Se connecter'));
    await tester.pumpAndSettle();

    expect(find.text('Saisis ton login.'), findsOneWidget);
    expect(find.text('Saisis ton mot de passe.'), findsOneWidget);
    expect(auth.attempts, 0);
  });

  testWidgets('displays a rejection and allows a successful retry', (
    tester,
  ) async {
    auth.reject = true;
    await openLogin(tester);
    await enterCredentials(tester);
    await tester.tap(find.text('Se connecter'));
    await tester.pumpAndSettle();

    expect(find.text('Login ou mot de passe incorrect.'), findsOneWidget);
    expect(find.text('Catalogue'), findsNothing);

    auth.reject = false;
    await tester.tap(find.text('Se connecter'));
    await tester.pumpAndSettle();

    expect(auth.attempts, 2);
    expect(auth.password, ' test-password ');
    expect(find.text('Catalogue'), findsOneWidget);
    expect(find.text('Se connecter'), findsNothing);
  });
}

class _EmptyProfiles implements ProfileRepository {
  @override
  Future<UserProfile> load(String userId) async =>
      const UserProfile(login: 'demo@miaged.example');

  @override
  Future<void> save(String userId, UserProfile profile) async {}
}

class _TestAuthentication implements Authentication {
  @override
  Future<void> signOut() async => states.add(null);

  @override
  Future<void> changePassword({
    required String userId,
    required String currentPassword,
    required String newPassword,
  }) async {}

  final states = StreamController<String?>();
  bool reject = false;
  int attempts = 0;
  String? password;

  @override
  Stream<String?> get signedInUserId => states.stream;

  @override
  Future<void> signIn({required String email, required String password}) async {
    attempts++;
    this.password = password;
    if (reject) {
      throw const AuthenticationFailure('Login ou mot de passe incorrect.');
    }
    states.add('demo-user');
  }
}

class _EmptyCatalog implements ClothingCatalog {
  @override
  Stream<List<Clothing>> watchClothes() => Stream.value(const []);
}
