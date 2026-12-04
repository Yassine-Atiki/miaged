# MIAGED

MIAGED est une application de vente de vêtements réalisée pour le **TP2 de développement mobile MIAGE-EMSI**. Un utilisateur peut se connecter, consulter le catalogue, gérer son panier et son profil, puis publier un vêtement dont la catégorie est déterminée à partir de sa photo.

| Environnement | Configuration vérifiée |
| --- | --- |
| Framework | Flutter 3.47.6 |
| Langage | Dart 3.13.5 |
| Plateforme cible pour les tests | Web |
| Dispositif de test | Google Chrome |
| Services | Firebase Authentication, Cloud Firestore et Firebase AI Logic |

## Lancer le projet sur Chrome

Installez Git, Flutter et Google Chrome. Une connexion Internet est nécessaire pour accéder au projet Firebase de démonstration `miaged-cc2e2`.

```sh
git clone https://github.com/Yassine-Atiki/miaged.git
cd miaged
flutter pub get
```

Pour tester les **six User Stories**, placez le fichier privé `app-check.local.json` transmis avec le rendu à la racine du projet, à côté de `pubspec.yaml`. Lancez ensuite l’application en mode débogage.

```sh
flutter run -d chrome --dart-define-from-file=app-check.local.json
```

Le fichier contient le jeton de développement App Check utilisé par Firebase AI Logic et se transmet séparément du dépôt. Le lancement simple avec `flutter run -d chrome` permet de vérifier les US#1 à US#5. Pour utiliser le bouton **Run** d’Android Studio avec l’IA, choisissez **Chrome** et ajoutez `--dart-define-from-file=app-check.local.json` dans **Additional run args** de la configuration `main.dart`.

### Comptes de démonstration

Saisissez l’adresse e-mail du tableau dans le champ **Login**. Les deux comptes permettent notamment de comparer deux paniers et deux profils indépendants.

| Compte | Login | Password |
| --- | --- | --- |
| Démo 1 | `demo1-fba30f@miaged.example` | `TP2!jZSPmJVOgdjb2lXD` |
| Démo 2 | `demo2-fba30f@miaged.example` | `TP2!Juiv5kLwIqIp1LXA` |

## Parcours de vérification

Les six User Stories sont réalisées. Le tableau indique les actions à reproduire dans Chrome.

| User Story | Manipulation et résultat attendu |
| --- | --- |
| **US#1 — Connexion** | Lancez MIAGED. Le mot de passe est masqué. Testez un formulaire vide ou un mot de passe incorrect, puis un compte de démonstration. La connexion valide ouvre **Acheter**. |
| **US#2 — Catalogue** | Consultez les vêtements issus de Firestore. Chaque carte présente une photo, un titre, une taille et un prix. La barre de navigation comporte **Acheter**, **Panier** et **Profil**. |
| **US#3 — Détail** | Ouvrez un article. La fiche présente sa photo, sa catégorie, sa taille, sa marque et son prix. **Ajouter au panier** enregistre l’article pour le compte connecté. **Retour** ramène au catalogue. |
| **US#4 — Panier** | Vérifiez le compteur et le total. Retirez un article avec la croix et vérifiez leur mise à jour. Connectez-vous avec le second compte pour vérifier que son panier est distinct. |
| **US#5 — Profil** | Modifiez puis sauvegardez l’anniversaire, l’adresse, le code postal ou la ville. Vérifiez que le login reste en lecture seule, que le mot de passe reste masqué et que le code postal accepte seulement des chiffres. **Se déconnecter** ramène à la connexion. |
| **US#6 — Ajout avec IA** | Depuis **Profil**, ouvrez **Ajouter un vêtement**. Importez une photo, vérifiez la catégorie, renseignez le titre, la taille, la marque et le prix, puis validez. La fiche apparaît dans **Acheter**. |

## Classification d’images avec Gemini

MIAGED transmet la photo redimensionnée à **Gemini 3.5 Flash-Lite** via Firebase AI Logic. Le modèle renvoie une réponse parmi **Haut**, **Pantalon**, **Short**, **Veste** et **Non reconnu**. Le champ **Catégorie** est renseigné automatiquement et reste en lecture seule. Si la photo est refusée, importez-en une autre pour pouvoir valider.

| Fichier fourni | Catégorie attendue |
| --- | --- |
| [`assets/catalog/jean.jpg`](assets/catalog/jean.jpg) | Pantalon |
| [`assets/catalog/veste.jpg`](assets/catalog/veste.jpg) | Veste |

L’import accepte les fichiers JPEG, PNG et WebP jusqu’à 12 Mio. MIAGED stocke la photo publiée en JPEG de 240 Kio au maximum. Le prix s’exprime en dirhams et se saisit en chiffres entiers. La validation rend la fiche visible aux autres comptes connectés. Pour vérifier uniquement le classement, arrêtez-vous au champ **Catégorie**.

## Organisation du projet

| Emplacement | Rôle |
| --- | --- |
| [`lib/main.dart`](lib/main.dart) et [`lib/app.dart`](lib/app.dart) | Initialisation des services Firebase et choix de l’écran selon la session. |
| [`lib/auth/`](lib/auth/) et [`lib/profile/`](lib/profile/) | Connexion, déconnexion, profil et changement de mot de passe avec réauthentification. |
| [`lib/catalog/`](lib/catalog/) et [`lib/cart/`](lib/cart/) | Catalogue, fiche de détail et panier privé avec compteur et total actualisés. |
| [`lib/listing/`](lib/listing/) | Import et compression, classification et publication dans Firestore. |
| [`lib/theme/`](lib/theme/) | Thème et composants communs aux six écrans. |
| [`firestore.rules`](firestore.rules) | Vérification des droits de lecture et d’écriture. |

Firestore conserve les fiches dans `clothes` et les photos importées dans `clothing_images`. L’application écrit la fiche et sa photo dans une même opération. Les profils se trouvent dans `users/{uid}` et les articles du panier dans `users/{uid}/cart_items/{clothingId}`. À la première sauvegarde, l’application crée le document de profil si nécessaire. Firebase Authentication gère les mots de passe.

## Tests et limites

```sh
flutter analyze
flutter test
flutter build web
```

L’environnement de validation est **Flutter Web sur Google Chrome** avec la compilation JavaScript standard. Le contrôle WebAssembly de Flutter signale des incompatibilités dans la dépendance de traitement des images. L’analyse d’image dépend de la disponibilité de Firebase AI Logic et du quota Gemini du projet Spark.

## Aperçu

![Les six écrans de MIAGED dans Chrome en largeur mobile](docs/apercu-miaged.webp)

Les photos des vêtements de démonstration proviennent d’[Unsplash](https://unsplash.com/license) et sont incluses dans [`assets/catalog/`](assets/catalog/). Les deux visuels éditoriaux sont générés pour MIAGED. Les licences des polices [DM Sans](assets/fonts/DMSans-OFL.txt) et [Gloock](assets/fonts/Gloock-OFL.txt) accompagnent les fichiers de police.
