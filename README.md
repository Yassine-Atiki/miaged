# MIAGED

MIAGED est une application Flutter de vente de vêtements réalisée pour le TP2 de développement mobile MIAGE-EMSI.

| Environnement | Choix |
| --- | --- |
| Framework | Flutter |
| Langage | Dart |
| Plateforme cible pour les tests | Web |
| Dispositif de test | Google Chrome |

## Lancer sur Chrome

Depuis la racine du projet, avec Flutter et Google Chrome installés :

~~~powershell
flutter pub get
flutter run -d chrome
~~~

MIAGED utilise Firebase Authentication avec le fournisseur **E-mail/Mot de passe**. Dans le formulaire, **Login** correspond à l’adresse e-mail d’un compte Firebase de démonstration.

## Avancement du TP

| User Story | État |
| --- | --- |
| US#1 — Connexion | Formulaire relié à Firebase Authentication. Une connexion réussie ouvre le catalogue. |
| US#2 — Liste des vêtements | Catalogue Firestore, onglets Acheter, Panier et Profil, accès au vêtement sélectionné. |
| US#3 — Détail d’un vêtement | À réaliser |
| US#4 — Panier | À réaliser |
| US#5 — Profil | À réaliser |
| US#6 — Ajout d’un vêtement avec IA | À réaliser |

## Catalogue Firestore

Le catalogue lit la collection `clothes` du projet `miaged-cc2e2`. La collection contient quatre vêtements de démonstration. Chaque document comporte `title`, `category`, `brand`, `size`, `price` et `imageUrl`. Le prix est exprimé en dirhams. Le champ `imageUrl` contient un chemin d’image inclus dans l’application ou une URL HTTPS.

Le fichier `firestore.rules` autorise la lecture du catalogue aux utilisateurs connectés. L’écriture depuis l’application sera ajoutée avec l’US correspondante.

Les photos illustrent les vêtements de démonstration et proviennent d’[Unsplash](https://unsplash.com/license) : [T-shirt blanc](https://images.unsplash.com/photo-1521572163474-6864f9cf17ab), [Jean en denim](https://images.unsplash.com/photo-1542272604-787c3835535d), [Veste noire](https://images.unsplash.com/photo-1551028719-00167b16eac5), [Sweat à capuche](https://images.unsplash.com/photo-1556821840-3a63f95609a7).
