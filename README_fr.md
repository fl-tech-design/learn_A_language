# Learn A Language

Une application puissante d'apprentissage des langues **hors ligne** et **sans publicité**, optimisée pour Android et Linux Desktop.

**[English](README.md) | [Deutsch](README_de.md) | [Español](README_es.md) | [Русский](README_ru.md) | [Ελληνικά](README_el.md) | [Italiano](README_it.md) | [Português](README_pt.md)**

## Offline-First (Exigence fondamentale)

Cette application **doit** être entièrement fonctionnelle **sans connexion Internet** après l'installation. Il s'agit d'une contrainte de conception stricte qui régit chaque fonctionnalité et dépendance future.

- **En ligne autorisé uniquement pour :** l'installation/mise à jour de l'app et le téléchargement des packs de langues (ZIP de langues).
- **En ligne interdit pour :** l'utilisation de l'app, la synchronisation, les analyses (analytics), les services cloud ou tout appel serveur/API en fonctionnement normal.

**Règle :** Aucune dépendance ne doit nécessiter Internet en cours d'exécution. Chaque nouvelle fonctionnalité et dépendance **doit** respecter cette restriction — sinon elle ne sera pas acceptée.

> Vérification `pubspec.yaml` (07.12.2026) : aucune dépendance en ligne cachée. La seule bibliothèque réseau (`http`) sert exclusivement au téléchargement autorisé des packs de langues ; la lecture audio utilise uniquement des fichiers locaux.

## État actuel

| Composant | Valeur |
|---|---|
| Hash de commit | `95308f9ccc5121eb2e4a8e6172053e98b599018e` (`95308f9`) |
| Branche | `main` |
| Date | 26.11.2026 |

> Cette section est mise à jour à chaque changement pertinent (p. ex., avant les rapports d'analyse) afin que l'état documenté du code reste reproductible (Ticket #57).

## Fonctionnalités principales

- **100% Hors ligne et sans publicité**: Toutes les données sont stockées localement sur l'appareil. Aucun traqueur, aucune publicité, aucune dépendance externe pour les fonctionnalités de base.
- **Système de répétition espacée**: Rythme d'apprentissage scientifiquement fondé avec 9 niveaux (0–8) pour une rétention optimale de la mémoire.
- **Logique de série quotidienne**: Suivi motivationnel et affichage des jours d'apprentissage consécutifs.
- **Modes d'apprentissage et de jeu**: Comprend un jeu "Turbo" qui interroge spécifiquement le vocabulaire déjà appris pour renforcer les connaissances.
- **Gestion locale des utilisateurs**: Inscription simple, connexion et gestion de plusieurs profils utilisateur directement sur l'appareil.
- **Aperçu de la progression**: Un tableau de mots en lecture seule par catégorie de verbes montrant le niveau actuel de chaque mot avec des badges de niveau colorés (gris = nouveau, vert = maîtrisé).
- **Multiplateforme**: Fonctionne de manière native et stable sur Android et Linux Desktop.

## Technologies utilisées

- **Framework**: Flutter (Dart, SDK >= 3.1.0)
- **Gestion d'état**: Provider (ChangeNotifier)
- **Navigation**: table de routes `MaterialApp.routes` avec `Navigator.pushNamed` (routage déclaratif)
- **Persistance des données**: Stockage local en JSON via path_provider (avec copie automatique des assets au premier lancement)
- **UI/Design**: Polices intégrées (Jura, Boycott, LiberationSerif) et un AppTheme personnalisé pour une apparence cohérente.

## Structure du projet

Le projet suit une architecture propre et modulaire au sein du répertoire `lib/`, garantissant la maintenabilité et l'évolutivité :

lib/
├── main.dart            # Point d'entrée de l'application
├── managers/            # Logique métier (AppState, User, Vocab, Language)
├── screens/             # Vues de l'interface (Loading, Start, Learning, Settings, etc.)
│   ├── loading_screen.dart            # Écran de chargement avec init asynchrone et auto-login
│   ├── start_screen.dart              # Menu principal / page de démarrage
│   ├── category_screen.dart           # Sous-catégorie avec modes d'apprentissage (Nouvelles/À réviser/Apprises)
│   ├── collection_screen.dart         # Collection avec ses sous-catégories
│   ├── learning_screen.dart           # Sélection des catégories d'apprentissage
│   ├── word_screen.dart               # Cartes de mots (affichage et vérification de réponse)
│   ├── due_word_screen.dart           # Révision des mots à réviser (répétition espacée)
│   ├── progress_screen.dart           # Aperçu de la progression (collections en lecture seule)
│   ├── progress_group_screen.dart     # Tableau en lecture seule par catégorie avec niveaux
│   ├── settings_screen.dart           # Paramètres (auto-login, mots par session, utilisateurs)
│   ├── game_choose_screen.dart        # Hub « Choisir un jeu »
│   ├── game_screen.dart               # Jeu-quiz Turbo (vies, points, minuterie)
│   ├── turbo_lv_select_screen.dart    # Sélection de difficulté Turbo
│   ├── grammar_screen.dart            # Liste des thèmes de grammaire (filtre facultatif par niveau)
│   ├── grammar_detail_screen.dart     # Détail d'un thème de grammaire
│   ├── crossword_screen.dart          # Écran du jeu de mots croisés
│   ├── crossword_lv_select_screen.dart# Sélection de difficulté des mots croisés
│   ├── fill_in_screen.dart            # Jeu de complétion (phrases à trous)
│   ├── fill_in_lv_select_screen.dart  # Sélection de difficulté de la complétion
│   ├── hangman_screen.dart            # Jeu du pendu
│   ├── hangman_lv_select_screen.dart  # Sélection de difficulté du pendu
│   ├── word_search_screen.dart        # Jeu de mots cachés
│   ├── crossword_engine.dart          # Logique des mots croisés (Dart pur, sans Flutter)
│   ├── fill_in_engine.dart            # Logique de complétion (Dart pur, sans Flutter)
│   ├── hangman_engine.dart            # Logique du pendu (Dart pur, sans Flutter)
│   └── word_search_engine.dart        # Logique de grille de mots cachés (Dart pur, sans Flutter)
├── services/            # Services (p. ex. FileService pour la persistance JSON)
├── models/              # Modèles de données
├── widgets/             # Composants d'interface réutilisables
├── dialogs/             # Fenêtres contextuelles et dialogues (Info, Login, GameOver, etc.)
└── test/                # Tests unitaires et de widgets (flutter test)
├── theme/               # Palette de couleurs centrale et ThemeData

## Premiers pas

### Prérequis
- Flutter SDK (>= 3.1.0) installé
- Un éditeur de votre choix (p. ex. VS Code ou Android Studio)

### Installation et démarrage

1. Cloner le dépôt :
   git clone https://github.com/fl-tech-design/learn_A_language.git
   cd learn_A_language

2. Installer les dépendances :
   flutter pub get

3. Lancer l'application (p. ex. sur Linux Desktop ou un appareil/émulateur Android connecté) :
   flutter run

### Installer via le débogage Wi-Fi (Android 11+, conserve les données)

> Installer par-dessus une application existante ne supprime jamais vos données.
> Les données ne sont perdues que si l'application est **désinstallée**.
> Actualiser avec `install -r` conserve toutes les données locales de
> l'utilisateur (mots, niveaux, séries).

Fonctionne sur Android 11+ avec **Débogage sans fil** activé. Le port de
couplage est **dynamique** — utilisez toujours l'IP et le port affichés sur le
téléphone.

1. Sur le téléphone, activez **Options développeur → Débogage sans fil**, puis
   touchez **« Associer l'appareil avec un code »**. Le téléphone affiche une
   IP, un port et un code de couplage à 6 chiffres.
2. Sur l'ordinateur, couplez et connectez :
   adb pair IP:PORT <code-à-6-chiffres>
   adb connect IP:PORT            # utilisez le port affiché sur le téléphone
3. Vérifiez que l'appareil est connecté (il doit apparaître dans la liste) :
   adb devices
4. Compilez l'APK debug et installez-la par-dessus l'application actuelle
   (conserve toutes les données) :
   flutter build apk --debug
   adb -s IP:PORT install -r build/app/outputs/flutter-apk/app-debug.apk

> `-r` remplace l'application en conservant ses données. En cas d'erreur
> « signature mismatch », l'application installée a une signature différente
> (p. ex. une version release) — une désinstallation serait nécessaire, donc
> utilisez toujours le type de build correspondant (debug → debug).

## Licence

Ce projet est développé en tant qu'application sans publicité et offline-first, axée sur un apprentissage efficace et sans distraction.