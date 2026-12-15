# MiniShop — Projet de binôme

Application Flutter/Dart développée à partir de la version TP3.

## Fonctionnalités ajoutées

- Recherche par nom ou catégorie, sans distinction de casse ou d'accents.
- Tri par prix croissant, prix décroissant ou meilleure note.
- Filtre « En stock uniquement » combinable avec la recherche et les catégories.
- Favoris partagés entre les cartes et les fiches, avec un onglet dédié.
- Panier : ajout depuis la fiche, compteur, quantités de 1 à 99, suppression et total.
- Blocage de l'ajout des produits en rupture de stock.
- Formulaire de commande avec validation du nom, téléphone et adresse.
- Commandes simulées : récapitulatif, historique et détail des articles commandés.
- Sauvegarde locale du panier, des favoris, du thème et des commandes.
- Mode sombre et interface en français, adaptée aux téléphones et au Web.
- Écrans vides et messages en cas d'erreur de sauvegarde.

## Lancer le projet

```sh
flutter pub get
flutter run -d chrome --web-port 52742
```

Conserver la même adresse et le même port pour retrouver les données Web.
Les données sont propres au navigateur et au profil utilisés. Sur mobile,
elles sont conservées dans le stockage local de l'application.

## Architecture à expliquer à la prof

- `lib/models/product.dart` : modèle des produits conservé du TP3.
- `lib/models/shop_order.dart` : commande et lignes de commande, convertibles en JSON.
- `lib/state/shop_controller.dart` : état partagé, calcul du panier et sauvegarde.
- `lib/state/shop_scope.dart` : accès à cet état avec `InheritedNotifier`.
- `lib/screens/` : catalogue, détail, panier, formulaire et historique.
- `lib/widgets/` : composants réutilisables (carte, favori, image, étoiles, écran vide).

`ShopController` utilise `ChangeNotifier` : chaque modification prévient les
écrans concernés. Les favoris sont associés à l'identifiant du produit, donc
un même produit reste synchronisé partout. Les sauvegardes sont mises en file
afin qu'une ancienne écriture ne remplace pas un changement plus récent.

Les commandes conservent une copie du titre, du prix et de la quantité au moment
de la validation. La création de la commande et le panier vidé sont enregistrés
dans le même document JSON. Si l'écriture échoue, le panier est conservé.

## Démonstration conseillée

1. Rechercher « electronique », filtrer le stock et changer le tri.
2. Ajouter un favori, le retrouver dans son onglet et ouvrir sa fiche.
3. Ajouter deux produits disponibles au panier et changer les quantités.
4. Actualiser la page : le panier et les favoris sont conservés.
5. Montrer la validation du formulaire vide, puis utiliser des données fictives.
6. Confirmer la commande simulée et ouvrir son détail dans l'historique.
7. Montrer que le panier est vide, que l'historique persiste et activer le mode sombre.

## Répartition suggérée du binôme

- Membre 1 : catalogue, recherche, tri, filtres et favoris.
- Membre 2 : panier, formulaire, commandes et historique.
- Ensemble : état partagé, sauvegarde, tests et présentation.

## Vérifications

```sh
flutter analyze
flutter test
flutter build web
```

Les tests couvrent les filtres, les favoris, les stocks, les quantités et totaux,
la restauration des données, la validation du formulaire, l'historique, les
échecs de sauvegarde et la protection contre une double validation.

## Portée du projet

Il s'agit d'une démonstration pédagogique : aucun paiement, aucune livraison
réelle, aucun compte utilisateur et aucun serveur distant. L'historique reste
sur l'appareil. Utiliser des coordonnées fictives pendant la présentation.
La disponibilité des produits provient du catalogue fourni par le TP ; ce
projet ne gère pas un inventaire ou des réservations de stock côté serveur.
