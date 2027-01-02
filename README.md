# assiette

Application iOS de suivi alimentaire (SwiftUI, iOS 17+), dans l'esprit de Yazio
pour le journal et de Mela pour les recettes.

## Ce que fait l'app

- **Journal quotidien** : calories et macros (protéines, lipides, glucides)
  dans 4 repas — petit déjeuner, déjeuner, dîner et collation — avec anneau
  de progression et objectifs personnalisables. Si aujourd'hui est vide,
  une carte propose de reprendre les repas d'hier.
- **Jeûne intermittent** : 16:8, 18:6, 20:4, OMAD ou durée personnalisée,
  avec la fenêtre de repas, un compte à rebours et un rappel doux si vous
  ajoutez un aliment hors fenêtre.
- **Eau** : objectif calculé d'après votre poids (35 ml par kg), suivi en
  verres de 250 ml.
- **Poids** : courbe des 30 derniers jours, variation depuis la première
  mesure, pesée saisissable à la main.
- **Profil personnalisé** : prénom, date de naissance, sexe, taille, poids,
  activité et objectif, demandés un par un au premier lancement. Vos calories et vos
  macros sont calculées automatiquement (formule de Mifflin-St Jeor), et l'app
  vous salue par votre prénom. Tout est modifiable dans Réglages.
- **Ajouter un aliment** : recherche dynamique, scan de code-barres, photo du plat
  ou description en texte, avec estimation par IA. La quantité se choisit en
  grammes, en ml, en cuillère à café, en cuillère à soupe, en tasse ou à l'unité
  (1 œuf ≈ 60 g, 1 c. à soupe d'huile ≈ 13,5 g). Les estimations IA se règlent
  par portion (×0,5 / ×1 / ×1,5 / ×2) avant l'ajout.
- **Aliments personnalisés et favoris** : créez vos propres aliments (valeurs pour
  100 g), retrouvez-les dans la recherche, et mettez une étoile sur n'importe quel
  résultat, récent ou aliment perso pour le retrouver en favori.
- **Recettes personnelles** : import depuis un lien (blog, Instagram, TikTok),
  depuis une photo de page de livre, ou création à partir du contenu du frigo.
- **Planificateur de semaine** : choisissez une recette pour le déjeuner et le
  dîner de chaque jour ; la liste de courses se génère toute seule (ingrédients
  regroupés, lignes à cocher) et s'envoie dans l'app Rappels.
- **Apple Santé** : vos calories et macros sont écrites dans l'app Santé
  (optionnel, nouveaux repas seulement).
- **Partager vers assiette** : depuis Safari ou Instagram, « Partager →
  assiette » envoie le lien vers l'app, qui ouvre l'import de recette.
- **Historique** : résumé de la semaine (moyenne kcal/jour, jours suivis, série),
  calories des 7 derniers jours et répartition des macros.

## Bases alimentaires

La recherche combine trois sources, sans compte :

| Source | Contenu | Accès |
| --- | --- | --- |
| CIQUAL 2025 (ANSES) | 3 341 aliments génériques français | Embarquée dans l'app, hors ligne |
| Open Food Facts | Produits du commerce (code-barres, marques) | En ligne, nouvelle API de recherche |
| USDA FoodData Central | Base américaine, en anglais | Embarquée dans l'app, hors ligne |
| BLS 4.0 | Base allemande | Embarquée dans l'app, hors ligne |
| CREA | Base italienne | Embarquée dans l'app, hors ligne |
| MEXT | Base japonaise | Embarquée dans l'app, hors ligne |

La base CIQUAL embarquée (3 341 aliments) vient de la table officielle
ANSES, DOI [10.57745/RDMHWY](https://doi.org/10.57745/RDMHWY) (19/11/2025),
Licence Ouverte Etalab 2.0.

Attributions : Open Food Facts, données © les contributeurs, sous licence
Open Database License (ODbL). USDA FoodData Central, domaine public (CC0).
BLS 4.0 (Max Rubner-Institut), CC BY 4.0, données modifiées par affranchi
(sélection, conversion, intégration). CREA — Centro di ricerca Alimenti e
Nutrizione, Tabelle di composizione degli alimenti, aggiornamento 2019
(Marletta et Camilli, alimentinutrizione.it). 日本食品標準成分表（八訂）増補2023年
（文部科学省）を加工して作成. Les portions fast-food, boulangerie
et restaurant sont indicatives, issues des informations publiques des
enseignes.

## Intelligence artificielle (premium)

La photo d'un plat, l'estimation d'un repas en texte, l'analyse de journée
ou de repas, le résumé hebdomadaire et l'aide à l'import de recettes
utilisent l'intelligence artificielle, incluse dans assiette premium :
aucune clé à saisir, rien à configurer. Ces fonctions demandent votre
consentement (modifiable dans Réglages → Intelligence artificielle) ; le
contenu que vous soumettez est alors envoyé, via notre serveur relais, à
des services d'intelligence artificielle tiers, uniquement pour produire
la réponse. Selon le service qui répond, il peut être conservé
temporairement conformément à ses conditions, et certains services
gratuits peuvent utiliser les données pour améliorer leurs modèles. Sans
consentement, la recherche, le code-barres et les recettes manuelles
fonctionnent normalement.

## Profil et objectifs calculés

Au premier lancement, l'app demande votre prénom, votre date de naissance,
votre sexe, votre taille, votre poids, votre niveau d'activité et votre
objectif. Tout est modifiable ensuite dans Réglages → « Mon profil », et le
bouton « Recalculer mes objectifs » applique le nouveau calcul.

**Formule de Mifflin-St Jeor** (métabolisme de base, ce que vous brûlez au repos) :

```
BMR = (10 × poids en kg) + (6,25 × taille en cm) − (5 × âge) + 5 (homme) ou − 161 (femme)
```

La dépense totale multiplie ce métabolisme par le facteur d'activité :
Sédentaire × 1,2 (« je travaille assis(e) au bureau et je marche peu »),
Peu actif × 1,375 (« je marche un peu chaque jour »),
Moyennement actif × 1,55 (« je suis souvent debout ou je marche beaucoup »),
Très actif × 1,725 (« métier physique ou sport intense régulier »).

L'objectif ajuste ensuite la dépense : perdre du poids = dépense − rythme × 7700 / 7
(déficit plafonné à 25 % de la dépense, plancher 1 200 kcal),
prendre du poids = dépense + rythme × 7700 / 7 (surplus plafonné à 25 %),
se muscler = dépense × 1,05, stabiliser = dépense. Le rythme se choisit
(0,25 / 0,5 / 0,75 kg par semaine) ; un poids cible facultatif affiche la durée
estimée en semaines.

**Répartition des macros** : protéines 1,8 g par kg de poids (2,0 g pour
se muscler) ; lipides 25 % des kcal (divisés par 9) ; glucides = les kcal
restantes (divisées par 4). Les kcal sont arrondies à la dizaine, les macros à
l'unité.

Exemple : homme de 30 ans, 180 cm, 80 kg, moyennement actif, perdre 0,5 kg/sem.
BMR = 800 + 1125 − 150 + 5 = 1780 ; dépense = 1780 × 1,55 = 2759 ;
déficit = 0,5 × 7700 / 7 = 550 → **2210 kcal** ;
protéines 144 g ; lipides 61 g ; glucides 271 g. Les objectifs calculés restent
modifiables à la main (page d'objectifs du premier lancement, ou Réglages).

## Repas, jeûne, eau et poids

- **4 repas** : petit déjeuner, déjeuner, dîner et collation, chacun avec son
  total de calories et son bouton « Ajouter » qui présélectionne le repas
  (modifiable dans l’écran d’ajout). Une section vide affiche
  « Ajouter un aliment ».
- **Jeûne intermittent** : dans Réglages, choisissez 16:8, 18:6, 20:4,
  OMAD (23:1) ou une durée personnalisée (jeûne de 12 à 23 h), et l'heure
  de début de votre fenêtre de repas (12:00 par défaut pour 16:8). Une
  carte en haut de l'écran du jour indique l'état (« Fenêtre de repas
  ouverte, ferme dans 2 h 15 » / « Jeûne en cours, reprise à 12:00 ») avec
  un compte à rebours. Si vous ajoutez un aliment hors fenêtre, l'app
  vous le signale par une alerte et vous laisse choisir : rien n'est
  jamais refusé. Le jeûne ne change pas vos objectifs de calories.
- **Eau** : objectif de 35 ml par kg de poids du profil (2000 ml sans
  profil). Touchez un verre vide pour ajouter 250 ml, un verre plein
  pour en retirer 250 ml.
- **Poids** : dans l'Historique, courbe des 30 derniers jours, poids
  actuel et variation depuis la première mesure. Le bouton « + » saisit
  une pesée (au dixième de kg, avec date) ; la case « Utiliser comme
  poids actuel » met à jour le poids de votre profil, sans recalculer
  vos objectifs (le bouton « Recalculer » des Réglages s'en charge).

## Aliments personnalisés et favoris

- **Créer un aliment** : dans l'écran d'ajout, section « Mes aliments » →
  « Créer un aliment ». Nom et valeurs pour 100 g (kcal, protéines, lipides,
  glucides). L'aliment apparaît ensuite dans la recherche, avec sélecteur de
  quantité ; balayez sa ligne pour le supprimer.
- **Favoris** : étoile sur un résultat de recherche (Open Food Facts, CIQUAL,
  USDA), sur un récent ou sur un aliment perso. Les favoris apparaissent en haut
  de l'écran d'ajout ; toucher un favori ouvre le sélecteur de quantité.
- **Portions IA** : chaque estimation par IA (texte ou photo) propose ×0,5 / ×1 /
  ×1,5 / ×2 ; les valeurs affichées et ajoutées suivent la portion choisie.
- **Reprendre hier** : si le journal d'aujourd'hui est vide, une carte propose
  de recopier les repas d'hier (après confirmation).
- **Résumé hebdomadaire** : en haut de l'Historique, moyenne des calories sur les
  jours suivis des 7 derniers jours, nombre de jours suivis et série de jours
  consécutifs.

## Apple Santé et partage

- **Apple Santé** : activez « Synchroniser avec Apple Santé » dans Réglages.
  assiette lit votre poids et votre activité, et écrit votre eau, vos
  pesées, votre taille et les nutriments de vos repas (calories, macros,
  fibres, vitamines et minéraux connus). Supprimer ou modifier une entrée
  supprime aussi les échantillons Santé écrits par assiette pour cette
  entrée. L'historique déjà saisi n'est pas renvoyé. Les données restent
  sur votre iPhone.
- **Partager vers assiette** : dans Safari, Instagram ou un blog, touchez
  Partager puis « assiette ». Le lien est déposé dans l'app, qui ouvre
  l'import de recette au prochain lancement (ou retour au premier plan). Si le
  groupe d'apps n'est pas configuré (installation par sideload), le lien est
  copié dans le presse-papiers : collez-le dans l'onglet Recettes.

## Générer le projet

```sh
brew install xcodegen
xcodegen generate
open Assiette.xcodeproj
```

Le projet se génère avec XcodeGen (`project.yml`) : pas de fichier `.xcodeproj`
versionné. Cible iOS 17, Swift 5, aucune dépendance externe. Le fichier
`Config/Info.plist` est versionné : sans lui, `xcodegen generate` puis le
build échouent.

## Récupérer l'IPA

À chaque push sur `main`, la CI GitHub Actions construit un IPA non signé :
onglet **Actions** → run **Build IPA** → artefact **Assiette-ipa**. À installer
avec AltStore, SideStore ou Apple Configurator. La CI ne se déclenche pas sur
les pull requests : pour l'activer, ajouter `on: pull_request` dans
`.github/workflows/build.yml` via l'éditeur web GitHub (l'app GitHub ne demande
pas la permission Actions, elle ne peut donc pas modifier ce fichier).

## Données

Le journal et les recettes sont stockés localement sur l'iPhone
(`assiette.json` dans Documents, images des recettes dans
`Documents/recipe-images/`). Aucun compte. Les seules données envoyées sont le terme de recherche ou le
code-barres vers Open Food Facts, et, avec votre consentement, le contenu
soumis aux fonctions d'IA via notre serveur relais.

## Droits

© 2026 Mickaël Civet / affranchi — tous droits réservés, voir `LICENSE`. Aucune licence open source n'est accordée pour le code, les textes, les visuels et l'identité d'assiette et d'affranchi.


<!-- relance build traductions suite 6 : 2026-12-17 -->

