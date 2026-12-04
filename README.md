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
| US#3 — Détail d’un vêtement | Fiche complète et ajout au panier de l’utilisateur connecté. |
| US#4 — Panier | Liste privée, total et suppression des vêtements dans Firestore. |
| US#5 — Profil | Consultation et sauvegarde privées, mot de passe modifiable avec réauthentification et déconnexion. |
| US#6 — Ajout d’un vêtement avec IA | À réaliser |

## Catalogue Firestore

Le catalogue lit la collection `clothes` du projet `miaged-cc2e2`. La collection contient quatre vêtements de démonstration. Chaque document comporte `title`, `category`, `brand`, `size`, `price` et `imageUrl`. Le prix est exprimé en dirhams. Le champ `imageUrl` contient un chemin d’image inclus dans l’application ou une URL HTTPS.

Le fichier `firestore.rules` autorise la lecture du catalogue aux utilisateurs connectés. L’écriture depuis l’application sera ajoutée avec l’US correspondante.

Les photos illustrent les vêtements de démonstration et proviennent d’[Unsplash](https://unsplash.com/license) : [T-shirt blanc](https://images.unsplash.com/photo-1521572163474-6864f9cf17ab), [Jean en denim](https://images.unsplash.com/photo-1542272604-787c3835535d), [Veste noire](https://images.unsplash.com/photo-1551028719-00167b16eac5), [Sweat à capuche](https://images.unsplash.com/photo-1556821840-3a63f95609a7).

## Détail et ajout au panier

Le catalogue transmet le vêtement sélectionné à la fiche de détail. Le bouton **Ajouter au panier** écrit une référence dans `users/{uid}/cart_items/{clothingId}`. Le document contient le champ `clothingId`. Deux ajouts du même vêtement pour un compte ciblent ainsi le même document. Les règles Firestore vérifient le compte connecté et l’existence du vêtement dans le catalogue.

L’onglet **Panier** écoute les articles de l’utilisateur connecté. Il associe leurs identifiants aux vêtements du catalogue et recalcule le total après une suppression. Un article retiré du catalogue reste supprimable et son prix indisponible est exclu du total.

## Profil et mot de passe

Le profil est lu dans `users/{uid}`. L’anniversaire se saisit au format `JJ/MM/AAAA` et est enregistré sous une date ISO. Le code postal reste une chaîne de chiffres pour conserver les zéros au début. Le compte connecté est le seul à pouvoir lire et sauvegarder son profil.

Le champ **Password** est masqué. Son icône de modification ouvre un formulaire qui demande le mot de passe actuel et le nouveau. Firebase Authentication vérifie le mot de passe actuel avant d’appliquer le changement. Les mots de passe ne sont jamais écrits dans Firestore.
