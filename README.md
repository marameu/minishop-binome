# MiniShop

Application Flutter de démonstration : catalogue, recherche, tri, favoris, panier et commandes simulées.

## Application en ligne

https://marameu.github.io/minishop-binome/

Les fichiers à la racine constituent la version Web compilée. GitHub Pages les publie depuis la branche `codex/minishop`.

## Code source

Le projet Flutter se trouve dans `source/minishop/`.

```sh
cd source/minishop
flutter pub get
flutter run -d chrome
```

Les paniers, favoris et commandes restent dans le navigateur de chaque visiteur. Aucun paiement ni livraison réelle.

## Mettre à jour la version Web

Depuis le projet Flutter :

```sh
flutter build web --base-href /minishop-binome/
```

Recopier ensuite le contenu de `build/web/` à la racine du dépôt, conserver `.nojekyll`, puis pousser les changements sur `codex/minishop`.
