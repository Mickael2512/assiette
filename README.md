# Assiette

Application iOS de suivi alimentaire (SwiftUI, iOS 17+), dans l'esprit de Yazio
pour le journal et de Mela pour les recettes.

## Ce que fait l'app

- **Journal quotidien** : calories et macros (protéines, lipides, glucides) par repas,
  avec anneau de progression et objectifs personnalisables.
- **Ajouter un aliment** : recherche dynamique, scan de code-barres, photo du plat
  ou description en texte, avec estimation par IA.
- **Recettes personnelles** : import depuis un lien (blog, Instagram, TikTok),
  depuis une photo de page de livre, ou création à partir du contenu du frigo.
- **Historique** : calories des 7 derniers jours et répartition des macros.

## Bases alimentaires

La recherche combine trois sources, sans compte :

| Source | Contenu | Accès |
| --- | --- | --- |
| CIQUAL 2025 (ANSES) | 3 341 aliments génériques français | Embarquée dans l'app, hors ligne |
| Open Food Facts | Produits du commerce (code-barres, marques) | En ligne, nouvelle API de recherche |
| USDA FoodData Central | Base américaine, en anglais | En ligne, seulement avec votre propre clé API |

La base CIQUAL embarquée (`ciqual-compact-1.csv` et `ciqual-compact-2.csv`) vient de la table officielle
ANSES, DOI [10.57745/RDMHWY](https://doi.org/10.57745/RDMHWY) (19/11/2025),
Licence Ouverte Etalab 2.0. Vous pouvez importer une table CIQUAL plus récente
au format CSV depuis Réglages : elle remplacera la base embarquée.

Open Food Facts est sous licence ODbL. USDA est dans le domaine public américain.

## Intelligence artificielle (optionnelle)

La photo d'un plat, l'estimation d'un repas en texte et l'import de recettes
utilisent Gemini (Google). Sans clé, la recherche, le code-barres et les
recettes manuelles fonctionnent quand même.

1. Créez une clé gratuite sur [Google AI Studio](https://aistudio.google.com).
2. Collez-la dans Réglages (ou lors du premier lancement).
3. La clé est conservée dans le trousseau de votre iPhone, jamais en clair.

Le palier gratuit de Gemini est limité en débit, et Google peut utiliser les
textes et photos envoyés.

## Générer le projet

```sh
brew install xcodegen
xcodegen generate
open Assiette.xcodeproj
```

Le projet se génère avec XcodeGen (`project.yml`) : pas de fichier `.xcodeproj`
versionné. Cible iOS 17, Swift 5, aucune dépendance externe.

## Récupérer l'IPA

À chaque push sur `main` (et sur chaque pull request), la CI GitHub Actions
construit un IPA non signé : onglet **Actions** → run **Build IPA** →
artefact **Assiette-ipa**. À installer avec AltStore, SideStore ou Apple
Configurator.

## Données

Le journal et les recettes sont stockés localement sur l'iPhone
(`assiette.json` dans Documents, images des recettes dans
`Documents/recipe-images/`). Aucun compte, aucune donnée envoyée ailleurs que
vers Open Food Facts, USDA et Gemini selon les fonctions utilisées.
