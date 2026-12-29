# Cuisinons — Recettes & Liste de courses

![Flutter CI](https://github.com/<VOTRE_ORG_OU_COMPTE>/<VOTRE_DEPOT>/actions/workflows/flutter_ci.yml/badge.svg)

Application mobile **Flutter** réalisée dans le cadre du module **Développement mobile Flutter (ING2 / S7)** — **Sujet B : Cuisinons**.

L'application permet à un étudiant de découvrir des recettes via l'API gratuite **TheMealDB**, d'adapter les quantités de 1 à 8 personnes, de cuisiner étape par étape avec un minuteur persistant, et de transformer automatiquement les ingrédients en liste de courses intelligente sauvegardée sur l'appareil.

## Membres du binôme

- **Membre 1** — `<Nom Prénom>` (`<@github>`)
- **Membre 2** — `<Nom Prénom>` (`<@github>`)

## Captures d'écran

> Remplacez ces emplacements par vos captures d'écran avant la soutenance.

| Catégories | Détail recette | Mode cuisine | Liste de courses |
| :---: | :---: | :---: | :---: |
| _À ajouter_ | _À ajouter_ | _À ajouter_ | _À ajouter_ |

## Fonctionnalités

- **Catégories & recherche** : grille responsive de catégories avec photo et recherche par nom (`search.php?s=`).
- **Détail d'une recette** : photo (transition `Hero`), origine, catégorie, ajout/retrait des favoris, adaptation dynamique des quantités pour **1 à 8 personnes**, instructions complètes.
- **Mode cuisine** : une étape par page (`PageView`), détection automatique des durées de cuisson, **minuteur circulaire animé** (`AnimationController`) qui continue de tourner lors du changement d'étape.
- **Favoris** : sauvegardés localement via `shared_preferences`.
- **Liste de courses** :
  - ajout des ingrédients d'une recette ou saisie manuelle ;
  - **aucun doublon** : les quantités compatibles sont cumulées automatiquement (y compris conversions `g`/`kg` et `ml`/`l`) ;
  - les articles cochés passent **en bas de la liste, barrés** ;
  - **confirmation** demandée avant de vider les articles cochés ;
  - persistance locale après fermeture de l'application.
- **Interfaces avancées** : Material 3 (`ColorScheme.fromSeed`), thèmes clair / sombre / système, layout responsive (`NavigationBar` sur téléphone, `NavigationRail` sur tablette ou paysage), `Semantics` sur les images et le minuteur, cibles tactiles ≥ 48 dp.

## Architecture des dossiers (Clean Architecture + MVVM)

```text
lib/
├── main.dart                         # Point d'entrée & injection des dépendances
├── app.dart                          # Racine CuisinonsApp (RepositoryProvider + BlocProvider + GoRouter)
├── domain/                           # Logique métier pure Dart (aucune dépendance UI/API)
│   ├── entities/                     # Category, Ingredient (+ records Dart), Meal, MealSummary, ShoppingItem, CookingStep
│   ├── repositories/                 # Contrats MealRepository, FavoritesRepository, ShoppingListRepository, SettingsRepository
│   └── services/                     # QuantityScaler, ShoppingListMerger, InstructionParser
├── data/                             # Accès réseau et persistance locale
│   ├── exceptions/                   # ApiException
│   ├── models/                       # Modèles JSON (conversion strIngredient1..20 / strMeasure1..20)
│   ├── datasources/                  # MealDbRemoteDataSource (dio), LocalStorageDataSource (shared_preferences)
│   └── repositories/                 # Implémentations des contrats du domain
└── presentation/                     # Interface Material 3, MVVM (Cubits) et navigation
    ├── theme/                        # AppTheme (clair/sombre via ColorScheme.fromSeed)
    ├── router/                       # AppRouter (GoRouter + StatefulShellRoute)
    ├── utils/                        # FrenchLabels (libellés FR & formatage durées)
    ├── cubits/                       # Cubits & états sealed class exhaustifs
    ├── screens/                      # ShellScaffold, Categories, CategoryMeals, Search, MealDetail, CookMode, Favorites, ShoppingList
    └── widgets/                      # CategoryCard, MealCard, ServingsSelector, ShoppingItemTile, CircularTimerWidget, etc.
```

## Routes GoRouter

- `/categories` — onglet **Recettes** (grille des catégories)
- `/category/:name` — recettes d'une catégorie
- `/search` — recherche de recettes par nom
- `/favorites` — onglet **Favoris**
- `/shopping` — onglet **Courses**
- `/meal/:id` — détail d'une recette (plein écran, transition `Hero`)
- `/meal/:id/cook` — mode cuisine étape par étape avec minuteur persistant

## Installation et commandes utiles

### 1. Générer les dossiers plateformes (si non présents)

Si vous ouvrez ce dépôt sans les dossiers `android/`, `ios/`, `web/` :

```bash
flutter create .
```

### 2. Installer les dépendances et lancer l'application

```bash
flutter pub get
flutter run
```

### 3. Analyse statique et tests

```bash
flutter analyze
flutter test
flutter test integration_test/app_test.dart
```

### 4. Générer l'APK de release

```bash
flutter build apk --release
```

L'APK généré se trouve dans `build/app/outputs/flutter-apk/app-release.apk`.

## API utilisée

- [TheMealDB](https://www.themealdb.com/api.php) (clé publique de test `1`) :
  - `categories.php`
  - `filter.php?c=<catégorie>`
  - `lookup.php?i=<id>`
  - `search.php?s=<nom>`

Les recettes retournées par TheMealDB sont en anglais ; l'interface complète de l'application est en français.
