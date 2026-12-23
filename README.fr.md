<p align="center">
  <img src="assets/icon/constellate_icon_A.png" alt="Logo de Constellate" width="120">
</p>

# Constellate

[English](README.md) | **Français**

**Tes cours deviennent un ciel.** Constellate est une application Android, développée avec Flutter, qui transforme les
cours d'un étudiant en un univers personnel : un cours est une étoile, un concept est une planète, et une relation
entre deux concepts est une ligne entre leurs planètes. Les planètes à revoir paraissent sèches ou fissurées, et une
séance de révision de deux minutes les remet en orbite.

Projet du cours de développement mobile, Sup'COM, 2026. L'interface de l'application est en français.

## Sommaire

1. [Fonctionnalités](#1-fonctionnalités)
2. [Architecture](#2-architecture)
3. [Prérequis](#3-prérequis)
4. [Exécuter le frontend](#4-exécuter-le-frontend)
5. [Exécuter le backend](#5-exécuter-le-backend)
6. [Générer et installer l'APK](#6-générer-et-installer-lapk)
7. [Tests](#7-tests)
8. [Structure du projet](#8-structure-du-projet)
9. [Limites connues](#9-limites-connues)
10. [Documentation](#10-documentation)
11. [Équipe](#11-équipe)

## 1. Fonctionnalités

**Capturer**
- Ajouter un concept en l'écrivant, en photographiant une page, ou en important des images et des PDF. Le texte est lu
  sur le téléphone (ML Kit).
- Un repérage fondé sur des règles propose les concepts trouvés ; l'étudiant les corrige et les confirme.
- « Import intelligent » trie plusieurs fichiers à la fois : document de cours ou photo personnelle, et dans quel cours.
- « Partager vers Constellate » reçoit des images et des PDF depuis d'autres applications.
- « Photos de cours automatiques » (désactivé par défaut) classe les nouvelles photos de cours de la galerie quand
  l'application est ouverte.

**Explorer**
- « Galaxie » : tous les cours et leurs planètes sur une seule carte. « Mode Ciel » : le même ciel, orienté avec la boussole.
- « Planète » : la définition d'un concept, ses sources, ses relations typées et son historique de révision.
- « Chercher sur Wikipédia » : un court résumé choisi selon le cours du concept, uniquement à la demande.
- « Bibliothèque » : rechercher, modifier, fusionner les doublons, archiver un cours.

**Réviser**
- « Liste » : ce qui est à revoir aujourd'hui, par ordre de priorité, avec la raison à chaque fois.
- Des séances de cartes avec quatre notes et quatre formats : définition, texte à trous, comparaison, relation.
- « Mode examen » : fixer une date d'examen et revoir tout le cours avant cette date.
- Des rappels quotidiens, et un widget d'écran d'accueil qui montre le concept le plus urgent.

**Données**
- Aucun compte. Tout est stocké sur le téléphone et fonctionne hors ligne, sauf la recherche Wikipédia.
- Export en JSON, CSV ou Markdown ; suppression de toutes les données en une seule action.

## 2. Architecture

Constellate fonctionne d'abord hors ligne et **n'a pas de serveur distant**. Son backend, c'est-à-dire les règles métier,
l'accès aux données et la base SQLite, est embarqué dans l'application et s'exécute sur le téléphone.

```mermaid
flowchart TB
  subgraph Phone["Téléphone"]
    UI["Frontend : écrans Flutter"] <--> VM["ViewModels (Provider)"]
    VM <--> R["Backend : règles métier et interfaces des repositories"]
    R <--> D["Repositories Drift"]
    D <--> DB[("Base SQLite")]
    VM --> S["Services du téléphone : OCR ML Kit, PDF, galerie, capteurs, notifications"]
  end
  VM -->|"HTTPS, à la demande"| W["API Wikipédia"]
```

**Communication entre le frontend et le backend.** Un écran appelle son ViewModel, qui appelle une interface de
repository ou une règle métier. L'implémentation Drift lit ou écrit dans SQLite. Les changements reviennent sous forme
de flux (*streams*), et les écrans se mettent à jour tout seuls. Tous les éléments sont reliés dans `lib/providers.dart`.

| Partie | Technologie |
| --- | --- |
| Frontend | Flutter, Dart, Provider (MVVM), go_router |
| Backend (embarqué) | Règles métier en Dart pur, repositories Drift |
| Base de données | SQLite avec Drift, version 3 du schéma, migrations testées |
| Texte et documents | Reconnaissance de texte Google ML Kit (sur le téléphone), pdfrx |
| Intégration Android | Notifications, widget d'écran d'accueil, cible de partage, capteurs, galerie |

### API externe

La seule API réseau appelée par notre code est celle de Wikipédia, à l'adresse `https://{fr|en}.wikipedia.org`. Elle ne
demande aucune clé.

| Endpoint (GET) | Utilisation |
| --- | --- |
| `/w/rest.php/v1/search/title` | Articles dont le titre correspond au concept |
| `/w/api.php?action=query&generator=search` | Articles correspondant au concept et à son cours |
| `/w/api.php?action=query&titles=…` | Résumé d'un article choisi |
| `/w/api.php?action=query&list=search` (`morelike:`) | Notions voisines |

Seuls le nom du concept, le nom de son cours et les titres des articles sont envoyés.

### Règles de révision

Les révisions suivent un planificateur de Leitner déterministe à cinq boîtes (0, 1, 3, 7 et 14 jours) :

| Note | Effet |
| --- | --- |
| Oublié | Retour à la boîte 1, à revoir le jour même |
| Hésitant | Même boîte, la moitié de l'intervalle (au moins 1 jour) |
| Bien | Une boîte de plus |
| Facile | Deux boîtes de plus |

Les concepts à revoir sont classés selon `P = 0.40 U + 0.25 I + 0.20 F + 0.10 C + 0.05 D` : l'urgence, l'importance dans
le cours, la fragilité, le nombre de concepts qui en dépendent, et le choix « Revoir en priorité » de l'étudiant.

## 3. Prérequis

| Outil | Version |
| --- | --- |
| Flutter (stable) | 3.47.9, avec Dart 3.13.7 ou plus récent |
| Android Studio | Avec le SDK Android (plateforme 37), les build-tools et les command-line tools |
| Java | 17 ou plus récent (celui d'Android Studio convient) |
| Téléphone Android ou émulateur | Android 10 (API 29) ou plus récent |

Vérifier l'installation avec `flutter doctor`, et accepter les licences avec `flutter doctor --android-licenses`.

## 4. Exécuter le frontend

```bash
git clone https://github.com/ayoubboudhrioua/Constellate.git
cd Constellate
flutter pub get
flutter devices                # noter l'identifiant du téléphone ou de l'émulateur
flutter run -d <device-id>
```

Sur un téléphone, activer d'abord le *débogage USB* dans les options pour les développeurs. La première compilation peut
prendre plus de 20 minutes, le temps que Gradle télécharge le NDK Android et CMake ; les suivantes sont bien plus
rapides. Aucune clé de signature n'est nécessaire pour une exécution en mode debug.

Au premier lancement, « Explorer un cours démo » charge deux cours d'exemple, « Réseaux IP » et « Réseaux cellulaires ».

Android est la seule cible prise en charge : l'application utilise des fonctions propres à Android et ne s'exécute donc
pas dans un navigateur.

## 5. Exécuter le backend

Il n'y a **aucun serveur à installer ni à démarrer**. Le backend embarqué démarre avec l'application :

1. `flutter pub get` installe Drift et SQLite avec les autres paquets.
2. Au premier lancement, l'application crée sa base `constellate.sqlite` sur le téléphone.
3. Après une mise à jour, les migrations de la base s'exécutent toutes seules.

Le backend peut s'exécuter seul, sans téléphone, grâce à ses tests :

```bash
flutter test test/core/database test/drift     # base de données, contraintes, migrations
flutter test test/features/review              # planificateur, priorité, séances de révision
```

Le code généré de la base est déjà dans le dépôt. Il faut le régénérer seulement après avoir modifié une table :

```bash
dart run build_runner build
```

## 6. Générer et installer l'APK

Une version release doit être signée avec sa propre clé ; sans `android/key.properties`, la compilation s'arrête avec un
message explicite. [docs/security.md](docs/security.md#2-release-signing) explique comment créer la clé. Ensuite :

```bash
flutter build apk --release --split-per-abi --obfuscate --split-debug-info=build/symbols
adb install build/app/outputs/flutter-apk/app-arm64-v8a-release.apk
```

`arm64-v8a` convient à la plupart des téléphones récents. Les autres APK, `armeabi-v7a` et `x86_64` (émulateurs), sont
dans le même dossier.

Pour essayer l'application sans clé, générer un APK de debug avec `flutter build apk --debug`.

## 7. Tests

```bash
flutter analyze
flutter test
flutter test integration_test -d <device-id>   # nécessite un téléphone ou un émulateur
```

- **Tests unitaires et de widgets** (plus de 600) : règles métier, repositories sur une base en mémoire, migrations,
  tous les écrans principaux, accessibilité et contraste des couleurs.
- **Tests d'intégration** (6 fichiers) : la boucle d'apprentissage complète, l'OCR, l'import de PDF, la surveillance de la
  galerie, les rappels et le widget.
- **Tests manuels** sur un vrai téléphone : [docs/manual-test-checklist.md](docs/manual-test-checklist.md).

## 8. Structure du projet

```
lib/
  main.dart, app.dart     démarrage et widget racine
  providers.dart          relie les interfaces à leurs implémentations
  core/                   code partagé : thème, composants, entités, routeur, réglages, base de données
  features/<feature>/
    domain/               règles métier et interfaces des repositories
    data/                 implémentations Drift, Android et réseau
    presentation/         écrans et ViewModels
android/                  projet Android : manifeste, widget, réception des partages (Kotlin)
drift_schemas/            une copie du schéma par version de la base
test/                     tests unitaires et de widgets, même organisation que lib/
integration_test/         tests sur un appareil
docs/                     documentation du projet
```

Fonctionnalités : `capture`, `concept_detail`, `gallery_watch`, `home_widget`, `library`, `onboarding`, `reminders`,
`review`, `settings`, `sky`, `today`, `wikipedia`.

## 9. Limites connues

- Les données restent sur un seul téléphone : il n'y a ni compte ni synchronisation.
- La reconnaissance de texte couvre l'alphabet latin, pas l'arabe. L'écriture manuscrite est moins bien lue que
  l'imprimé ; l'application demande donc toujours à l'étudiant de vérifier le résultat.
- Les photos de cours automatiques ne sont lues que lorsque l'application est ouverte.
- Il n'y a pas de version iOS.

## 10. Documentation

Ces documents sont rédigés en anglais.

| Document | Contenu |
| --- | --- |
| [docs/design-brief.md](docs/design-brief.md) | Identité visuelle, navigation et description de chaque écran |
| [docs/security.md](docs/security.md) | Résultats MobSF, signature de l'APK, permissions et gestion des données |
| [docs/manual-test-checklist.md](docs/manual-test-checklist.md) | Tests pas à pas sur un vrai téléphone |
| [docs/progress.md](docs/progress.md) | Journal de développement : décisions, fonctionnalités et résultats des tests |

## 11. Équipe

| Membre | Domaines principaux |
| --- | --- |
| Ayoub Boudhrioua | Navigation, base de données, Galaxie et Mode Ciel, fiabilité de l'OCR, intégration, release |
| Mohamed Amine El Ghezal | Bibliothèque, page d'un concept, capture (OCR, PDF, import intelligent, partage, galerie) |
| Abdelaziz Addali | Séances de révision, Liste, formats de cartes, mode examen, widget, Wikipédia |
| Rana Touati | Onboarding, réglages, composants d'interface, accessibilité, rappels, exports |

**Outils d'IA.** L'équipe a utilisé Claude Code pendant le développement.

## Crédits

Polices : Instrument Serif et Nunito, sous licence SIL Open Font License (textes dans `assets/fonts/`).
Résumés d'articles : Wikipédia, CC BY-SA.
