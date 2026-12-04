import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:miaged2/auth/authentication.dart';
import 'package:miaged2/profile/profile_page.dart';
import 'package:miaged2/profile/profile_repository.dart';
import 'package:miaged2/profile/user_profile.dart';

void main() {
  testWidgets('loads the private profile and saves a numeric postal code', (
    tester,
  ) async {
    final repository = _Profiles();
    final auth = _Authentication();
    await _openProfile(tester, repository, auth);
    expect(find.text('demo@miaged.example'), findsOneWidget);
    expect(find.text('Rabat'), findsOneWidget);
    expect(find.text('01/05/1998'), findsOneWidget);
    expect(tester.widget<TextField>(_field('Login')).readOnly, isTrue);
    expect(tester.widget<TextField>(_field('Password')).obscureText, isTrue);
    expect(tester.widget<TextField>(_field('Password')).readOnly, isTrue);

    await tester.enterText(_field('Code postal'), '00a78b5');
    await tester.enterText(_field('Ville'), 'Salé');
    await tester.enterText(_field('Anniversaire'), '31/02/2000');
    await _tap(tester, 'Valider');
    expect(
      find.text('Saisis une date valide au format JJ/MM/AAAA.'),
      findsOneWidget,
    );
    expect(repository.saved, isNull);

    await tester.enterText(_field('Anniversaire'), '29/02/2000');
    await _tap(tester, 'Valider');
    expect(repository.saved?.postalCode, '00785');
    expect(repository.saved?.birthday, DateTime(2000, 2, 29));
    expect(repository.saved?.city, 'Salé');
    expect(find.text('Profil enregistré.'), findsOneWidget);

    await _tap(tester, 'Ajouter un vêtement');
    expect(find.widgetWithText(AppBar, 'Ajouter un vêtement'), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();
    await _tap(tester, 'Se déconnecter');
    expect(auth.signedOut, isTrue);
  });

  testWidgets('uses only the secure password operation and allows a retry', (
    tester,
  ) async {
    final repository = _Profiles();
    final auth = _Authentication()..rejectPassword = true;
    await _openProfile(tester, repository, auth);
    final change = find.byTooltip('Modifier le mot de passe');
    await tester.ensureVisible(change);
    await tester.tap(change);
    await tester.pumpAndSettle();
    await tester.enterText(_field('Mot de passe actuel'), 'wrong-password');
    await tester.enterText(_field('Nouveau mot de passe'), 'new-password');
    expect(
      tester.widget<TextField>(_field('Mot de passe actuel')).obscureText,
      isTrue,
    );
    expect(
      tester.widget<TextField>(_field('Nouveau mot de passe')).obscureText,
      isTrue,
    );
    await _tap(tester, 'Modifier');
    expect(find.text('Mot de passe actuel incorrect.'), findsOneWidget);
    expect(repository.saved, isNull);

    auth.rejectPassword = false;
    await tester.enterText(_field('Mot de passe actuel'), 'current-password');
    await _tap(tester, 'Modifier');
    expect(auth.changedUser, 'demo-user');
    expect(find.text('Mot de passe modifié.'), findsOneWidget);
    expect(repository.saved, isNull);
  });
}

Finder _field(String label) => find.byWidgetPredicate(
  (widget) => widget is TextField && widget.decoration?.labelText == label,
);

Future<void> _tap(WidgetTester tester, String label) async {
  final button = find.text(label);
  await tester.ensureVisible(button);
  await tester.tap(button);
  await tester.pumpAndSettle();
}

Future<void> _openProfile(
  WidgetTester tester,
  _Profiles repository,
  _Authentication auth,
) async {
  await tester.pumpWidget(
    MaterialApp(
      home: Scaffold(
        body: ProfilePage(
          userId: 'demo-user',
          repository: repository,
          authentication: auth,
          addClothingBuilder: (_) => Scaffold(
            appBar: AppBar(title: const Text('Ajouter un vêtement')),
          ),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

class _Profiles implements ProfileRepository {
  UserProfile? saved;

  @override
  Future<UserProfile> load(String userId) async => UserProfile(
    login: 'demo@miaged.example',
    birthday: DateTime(1998, 5, 1),
    address: '10 rue de la Démo',
    postalCode: '00120',
    city: 'Rabat',
  );

  @override
  Future<void> save(String userId, UserProfile profile) async {
    expect(userId, 'demo-user');
    saved = profile;
  }
}

class _Authentication implements Authentication {
  bool signedOut = false;
  bool rejectPassword = false;
  String? changedUser;

  @override
  Stream<String?> get signedInUserId => Stream.value('demo-user');

  @override
  Future<void> signIn({
    required String email,
    required String password,
  }) async {}

  @override
  Future<void> signOut() async {
    signedOut = true;
  }

  @override
  Future<void> changePassword({
    required String userId,
    required String currentPassword,
    required String newPassword,
  }) async {
    if (rejectPassword) {
      throw const AuthenticationFailure('Mot de passe actuel incorrect.');
    }
    expect(currentPassword, 'current-password');
    expect(newPassword, 'new-password');
    changedUser = userId;
  }
}
