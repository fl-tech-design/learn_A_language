# Learn A Language

Une application puissante d'apprentissage des langues **hors ligne** et **sans publicité**, optimisée pour Android, Linux Desktop et Windows 11.

**[English](README.md) | [Deutsch](README_de.md) | [Español](README_es.md) | [Русский](README_ru.md) | [Ελληνικά](README_el.md) | [Italiano](README_it.md) | [Português](README_pt.md)**

## Offline-First (Exigence fondamentale)

Cette application **doit** être entièrement fonctionnelle **sans connexion Internet** après l'installation. Il s'agit d'une contrainte de conception stricte qui régit chaque fonctionnalité et dépendance future.

- **En ligne autorisé uniquement pour :** l'installation/mise à jour de l'app et le téléchargement des packs de langues (ZIP de langues).
- **En ligne interdit pour :** l'utilisation de l'app, la synchronisation, les analyses (analytics), les services cloud ou tout appel serveur/API en fonctionnement normal.

**Règle :** Aucune dépendance ne doit nécessiter Internet en cours d'exécution. Chaque nouvelle fonctionnalité et dépendance **doit** respecter cette restriction — sinon elle ne sera pas acceptée.

> Vérification `pubspec.yaml` (16.12.2026) : aucune dépendance en ligne cachée. La seule bibliothèque réseau (`http`) sert exclusivement au téléchargement autorisé des packs de langues ; la lecture audio utilise uniquement des fichiers locaux.

## État actuel

| Composant | Valeur |
|---|---|
| Hash de commit (état du code) | `1789771609742b12ed213759b3c537b22e5210fb` (`1789771`) |
| Branche | `main` |
| Version de l'app | `1.48.0+95` (`pubspec.yaml`) |
| Date | 17.12.2026 |

> Cette section est mise à jour à chaque changement pertinent (p. ex., avant les rapports d'analyse) afin que l'état documenté du code reste reproductible (Ticket #57). La version est gérée exclusivement dans `pubspec.yaml` (`<version>+<build>`).

## Fonctionnalités principales

- **100 % hors ligne et sans publicité** : Toutes les données sont stockées localement sur l'appareil. Aucun traqueur, aucune publicité, aucune dépendance externe pour les fonctionnalités de base.
- **Système de répétition espacée** : 9 niveaux (0–8) avec des intervalles de répétition linéaires de 1 à 8 jours ; à partir du niveau 8 un mot est considéré comme appris et reste en circulation (16, 32, 64, 128, 256 jours – plafond 256).
- **Examen par cours** : débloqué dès que tous les mots sont en vert ; 30 exercices de compréhension écrite, grammaire et vocabulaire (60 % pour réussir, hors ligne, sans limite de temps).
- **Logique de série quotidienne** : Suivi motivationnel et affichage des jours d'apprentissage consécutifs.
- **Modes d'apprentissage** : Par catégorie, mots nouveaux, mots à réviser et mots déjà appris ; la taille de session est réglable (3, 5 ou 10 mots).
- **Aperçu de la progression** : Un tableau de mots en lecture seule par catégorie montrant le niveau actuel de chaque mot avec des badges de niveau colorés (gris = nouveau, vert = appris).
- **Modes de jeu** : Un quiz « Turbo » pour le vocabulaire déjà appris, plus mots croisés, pendu, phrases à trous et mots cachés, chacun avec sa propre sélection de difficulté.
- **Grammaire** : Liste des thèmes avec un filtre facultatif par niveau CECRL et une vue détaillée par thème.
- **Dialogues** : Les dialogues du cours sous forme de liste ; chaque réplique peut être écoutée.
- **Textes de lecture** : Textes de lecture groupés avec des questions de compréhension évaluées immédiatement (aucune progression n'est enregistrée).
- **Gestion locale des utilisateurs** : Inscription, connexion et gestion de plusieurs profils utilisateur directement sur l'appareil.
- **Gestion des packs de langues** : Les langues sont installées, mises à jour et supprimées à la demande sous forme de ZIP de cours — aucune langue n'est préinstallée.
- **Multiplateforme** : Fonctionne nativement sur Android, Linux Desktop et Windows 11 (x64).

## Technologies utilisées

- **Framework** : Flutter (Dart, SDK >= 3.1.0 ; la CI compile avec Flutter 3.47.9)
- **Gestion d'état** : Provider (ChangeNotifier)
- **Navigation** : table de routes `MaterialApp.routes` avec `Navigator.pushNamed` (routage déclaratif)
- **Persistance des données** : Stockage local en JSON via path_provider (avec copie automatique des assets au premier lancement)
- **Audio** : `audioplayers`, uniquement des fichiers locaux
- **Réseau** : `http` exclusivement pour le téléchargement des packs de langues ; `archive` décompresse les ZIP de cours
- **Localisation** : l10n de Flutter (`lib/l10n/app_<lang>.arb`, `generate: true`) ; langues de l'interface : de, en, es, fr, ru, el, it, pt
- **UI/Design** : Polices par défaut de la plateforme avec chaîne de secours (aucune police intégrée, Ticket #112) et un AppTheme personnalisé pour une apparence cohérente.

## Plateformes prises en charge

| Plateforme | Statut | Remarques |
|---|---|---|
| Android | prise en charge | ID d'application `io.github.fltechdesign.learn_a_language` ; installation via ADB, le débogage sans fil fonctionne sous Android 11+ |
| Linux Desktop | prise en charge | La compilation nécessite les paquets de développement GTK 3 et GStreamer listés dans le workflow CI |
| Windows 11 (x64) | prise en charge | Une compilation release n'est possible que sous Windows ; distribuez le dossier complet du bundle |

## Architecture

- **Démarrage** : `main.dart` ne fait que câbler les services et les états ; le `LoadingScreen` (route `/`) effectue l'initialisation du système de fichiers, la copie des assets, l'auto-login et exactement une passe d'initialisation/migration du vocabulaire.
- **État (Provider/ChangeNotifier)** : `DataState` (données de base et de l'app, langue de l'interface, couleurs, dictionnaires installés), `NavigationState` (mode de mot, catégorie sélectionnée, cours actif) et `UserState` (utilisateur actif et progression). Les problèmes de stockage passent par le `StorageErrorBus`.
- **Services** : `FileService` (E/S JSON, confinement des chemins, détection des layouts de dictionnaire), `UserManager`, `VocabManager`/`VocabQueries` (niveaux et échéances), `PackManager` (manifestes, installation/désinstallation, recovery), `AudioService`, `GrammarManager`, `DialogueService`, `ReadingService`, `SessionManager` (restauration de session) et `StorageSpace` (vérification de l'espace libre).
- **Routage** : `lib/routes.dart` est l'unique source de vérité (constantes `AppRoutes` et table `appRoutes`) ; volontairement pas de GoRouter.
- **Emplacement des données** : le répertoire de documents de l'app (résolu via `path_provider`) contient `data_base/base_data.json`, `data_app/app_data.json`, les profils dans `data_app/files_user/data_<user>.json`, l'état de session `data_app/last_session.json`, ainsi que `language_dict/`, `audio/`, `grammar/` et les marqueurs de packs.
- **Contexte du cours** : la langue cible suit le cours ouvert, pas la langue maternelle ; les accès au dictionnaire et l'audio utilisent le même contexte de cours.
- **Erreurs** : les problèmes d'E/S déclenchent `PersistenceException`/`PathRejectedException` et sont affichés via le `StorageErrorBus` ; un `app_data.json` défectueux est reconstruit au démarrage.

## Structure du projet

Le projet suit une architecture propre et modulaire au sein du répertoire `lib/`, garantissant la maintenabilité et l'évolutivité :

```
lib/
├── main.dart                          # Point d'entrée (services + câblage Provider)
├── routes.dart                        # Table de routes centrale (AppRoutes + appRoutes)
├── managers/                          # DataState, NavigationState, UserState et les managers
│                                      # (user, vocab, vocab_queries, grammar, session)
├── models/                            # Modèles JSON (app, vocab, grammar, dialogue,
│                                      # reading, alphabet, registre des langues)
├── screens/                           # Écrans et moteurs de jeu en Dart pur
│   ├── loading_screen.dart            # Chargement/init, copie des assets, auto-login, migration du vocabulaire
│   ├── start_screen.dart              # Menu principal / page de démarrage
│   ├── learning_screen.dart           # Sélection du cours et de la catégorie
│   ├── top_category_screen.dart       # Liste des collections d'une catégorie principale
│   ├── collection_screen.dart         # Collection avec ses sous-catégories
│   ├── category_screen.dart           # Catégorie avec modes (Nouvelles/À réviser/Apprises)
│   ├── word_screen.dart               # Cartes de mots (affichage et vérification de réponse)
│   ├── due_word_screen.dart           # Révision des mots à réviser (répétition espacée)
│   ├── progress_group_screen.dart     # Tableau en lecture seule par catégorie avec badges
│   ├── dialogue_screen.dart           # Dialogues du cours avec audio par réplique
│   ├── reading_screen.dart            # Textes de lecture avec questions de compréhension
│   ├── grammar_screen.dart            # Liste des thèmes de grammaire (filtre facultatif par niveau)
│   ├── grammar_detail_screen.dart     # Détail d'un thème de grammaire
│   ├── game_choose_screen.dart        # Hub « Choisir un jeu »
│   ├── game_screen.dart               # Quiz Turbo (vies, points, minuterie)
│   ├── turbo_lv_select_screen.dart    # Sélection de difficulté Turbo
│   ├── crossword_screen.dart          # Écran du jeu de mots croisés
│   ├── crossword_lv_select_screen.dart# Sélection de difficulté des mots croisés
│   ├── hangman_screen.dart            # Jeu du pendu
│   ├── hangman_lv_select_screen.dart  # Sélection de difficulté du pendu
│   ├── fill_in_screen.dart            # Jeu de complétion (phrases à trous)
│   ├── fill_in_lv_select_screen.dart  # Sélection de difficulté de la complétion
│   ├── word_search_screen.dart        # Jeu de mots cachés
│   ├── word_search_lv_select_screen.dart  # Sélection de difficulté des mots cachés
│   ├── crossword_engine.dart          # Logique des mots croisés (Dart pur, sans Flutter)
│   ├── fill_in_engine.dart            # Logique de complétion (Dart pur, sans Flutter)
│   ├── hangman_engine.dart            # Logique du pendu (Dart pur, sans Flutter)
│   ├── word_search_engine.dart        # Logique de grille de mots cachés (Dart pur, sans Flutter)
│   ├── settings_screen.dart           # Paramètres (auto-login, mots par session, utilisateurs)
│   └── word_labels.dart               # Aides de libellés pour l'interface des mots
├── services/                          # FileService, PackManager, AudioService, GrammarManager,
│                                      # DialogueService, ReadingService, StorageSpace,
│                                      # StorageErrorBus et les conventions de chemins des packs
├── widgets/                           # Composants d'interface réutilisables (app_widgets, version_label)
├── dialogs/                           # Dialogues d'info, login, utilisateur, limite, game over,
│                                      # confirmation
├── theme/                             # Palette de couleurs centrale et ThemeData
└── l10n/                              # Fichiers ARB + AppLocalizations générées

test/                                  # Tests unitaires et de widgets (flutter test)
assets/                                # data_app, data_base, fonts, game_assets, images
```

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

**Politique de build :** utilisez toujours la build **release**. Une build **debug**
uniquement en secours, si une build release ne peut pas être installée ou si un
débogage est explicitement nécessaire.

> Les builds release sont signées avec le **keystore release** du projet, lu
> depuis `android/key.properties` (jamais commité ; voir
> [RELEASE_SIGNING.md](RELEASE_SIGNING.md) pour la configuration, la sauvegarde
> et les notes de store). Les builds debug utilisent toujours le **keystore
> debug** Android. Les builds release et debug ont donc des signatures
> *différentes* : un APK release ne peut pas être installé par-dessus une build
> debug — ou par-dessus d'anciennes builds `com.example…` signées en debug —
> sans désinstallation préalable (la désinstallation supprime les données
> locales). Sans `android/key.properties`, les APK release retombent sur la
> signature debug et les builds de bundle (AAB) sont refusées.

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
4. Compilez l'**APK release** et installez-la par-dessus l'application actuelle
   (conserve toutes les données) :
   flutter build apk --release
   adb -s IP:PORT install -r build/app/outputs/flutter-apk/app-release.apk

En secours uniquement (p. ex. si l'installation release échoue ou pour déboguer) :
   flutter build apk --debug
   adb -s IP:PORT install -r build/app/outputs/flutter-apk/app-debug.apk

> `-r` remplace l'application en conservant ses données. En cas d'erreur
> « signature mismatch », l'application installée a une autre signature — **ne
> désinstallez pas** (cela supprime les données utilisateur) ; utilisez plutôt
> le type de build/keystore correspondant.

## Gestion des utilisateurs

- Les profils sont stockés localement dans `data_app/files_user/data_<user>.json` ; la liste des utilisateurs enregistrés et la connexion active se trouvent dans `data_app/app_data.json`. Rien ne quitte l'appareil.
- Les profils sont créés, connectés et supprimés dans les paramètres ; plusieurs profils peuvent coexister sur un même appareil.
- L'auto-login facultatif (« rester connecté ») évite la boîte de connexion au démarrage.
- La langue maternelle et la taille de session (3, 5 ou 10 mots) sont également réglées dans les paramètres.
- Supprimer un profil supprime son fichier de progression (`data_<user>.json` et sa sauvegarde). Les packs de langues installés et les données de l'app restent intacts.

## Système d'apprentissage

- Chaque entrée de vocabulaire a un niveau à partir de 0 : 0 = nouveau, 1–8 = attente de 1 à 8 jours, dès 9 = 16, 32, 64, 128, 256 jours (plafond 256) ; appris à partir du niveau 8 (coche verte, reste en circulation).
- Une catégorie propose les mots nouveaux, les mots à réviser (répétition espacée) et les mots appris ; la liste des mots à réviser découle du niveau et de la date `review_due` enregistrée.
- La taille de session (3, 5 ou 10 mots) se règle dans les paramètres et limite le nombre de cartes d'une session.
- La série quotidienne compte les jours consécutifs d'activité et est affichée sur la page de démarrage.
- Le tableau de progression par catégorie est en lecture seule et montre chaque mot avec son badge de niveau (gris = nouveau, vert = appris).

## Modes de jeu

- **Turbo** interroge uniquement le vocabulaire déjà appris et fonctionne avec des vies, des points et une minuterie.
- **Mots croisés**, **Pendu**, **Phrases à trous** et **Mots cachés** disposent chacun de leur propre sélection de difficulté et utilisent le vocabulaire du cours actif.
- Toute la logique de jeu réside dans des moteurs Dart purs (`crossword_engine.dart`, `fill_in_engine.dart`, `hangman_engine.dart`, `word_search_engine.dart`) et est testée sans Flutter.
- **Grammaire** est indépendante du SRS : une liste de thèmes (filtrable par niveau CECRL) ouvre une vue détaillée.
- **Dialogues** liste les dialogues du cours actif ; chaque réplique joue son audio.
- **Textes de lecture** fonctionne en trois étapes (groupes → textes → texte avec questions) ; les réponses sont évaluées immédiatement et aucune progression n'est enregistrée.

## Gestion des packs de langues

- Aucune langue n'est préinstallée (Ticket #68). Une langue est installée, mise à jour et supprimée à la demande dans l'app.
- Source : un dépôt par langue (`fl-tech-design/learn_A_language_packs_<lang>`). L'app charge le manifeste `main/manifest/manifest.json` de toutes les langues de cours en parallèle et les fusionne en un catalogue unique ; si un dépôt est indisponible, seuls ses cours manquent.
- Un pack de cours par langue et niveau (ID `<lang>_<level>`). Une entrée de manifeste contient la version, la taille, le SHA-256, l'URL de release et `min_app_version`.
- Séquence d'installation : vérification de `min_app_version` → vérification de l'espace libre → téléchargement en flux → vérification de la taille et du SHA-256 → extraction. L'installation est transactionnelle (staging + sauvegarde + journal) et les opérations interrompues sont restaurées au démarrage suivant.
- Les dictionnaires installés utilisent le layout plat `language_dict/<lang>_<category>/…` ; les fichiers audio et de grammaire se trouvent à côté.
- L'app compare la version du manifeste avec le marqueur installé et propose des mises à jour par cours. La désinstallation repose sur des marqueurs : les fichiers partagés avec d'autres cours restent, la progression de l'utilisateur n'est pas touchée.
- Après l'installation, l'app fonctionne entièrement hors ligne ; les sources, formats et le processus de release des packs sont documentés dans le dépôt `learn_A_language_packs`.

## Développement et tests

- Prérequis : Flutter SDK (Dart >= 3.1.0) ; la CI utilise Flutter **3.47.9** de manière fixe pour que les résultats locaux et CI concordent.
- `flutter pub get` installe les dépendances ; la localisation est générée à partir de `lib/l10n/app_*.arb` (`generate: true` dans `pubspec.yaml`, configuration dans `l10n.yaml`).
- `flutter analyze` applique les règles de `analysis_options.yaml` (`flutter_lints` plus règles du projet).
- `flutter test` exécute les tests unitaires et de widgets dans `test/`. Les services acceptent des dépendances injectées (`baseDirOverride`, clients asset/HTTP personnalisés), de sorte que les tests n'ont besoin ni de stockage de l'appareil ni de réseau.
- `.github/workflows/ci.yml` exécute analyze + tests et compile Linux (release), Android (APK debug — la CI n'a pas de keystore) et Windows (release). Le job Linux installe GTK 3, CMake/Ninja/Clang et les paquets de développement GStreamer ; le job Windows installe `unzip`.
- `CONTRIBUTING.md` exige un `flutter test` réussi avant chaque pull request.

## Processus de release

- **Version** : gérée exclusivement dans `pubspec.yaml` sous `<version>+<build>` ; la partie build est le `versionCode` Android et ne doit jamais diminuer. Gradle reprend `versionName`/`versionCode` de Flutter.
- **Android** : ID d'application `io.github.fltechdesign.learn_a_language`. La signature est lue depuis `android/key.properties` (jamais commité). Avec ce fichier, APK et AAB sont signés avec la vraie clé ; sans lui, un APK release reste signé en debug et une build AAB est refusée. Configuration, sauvegardes et notes de store : [`RELEASE_SIGNING.md`](RELEASE_SIGNING.md).
- **Builds** : `flutter build apk --release`, `flutter build appbundle --release` (nécessite `key.properties`), `flutter build linux --release`, `flutter build windows --release` (uniquement sur un hôte Windows ; distribuez le dossier complet du bundle).
- **Installation/mise à jour sur l'appareil** : préférez la build release avec `adb install -r` (conserve les données) ; voir la section Wi-Fi ci-dessus.
- **Packs de langues** : publiés séparément dans les dépôts de langue et regroupés dans `learn_A_language_packs` ; chaque pack déclare la `min_app_version` nécessaire.

## Licence

Ce projet est développé en tant qu'application sans publicité et offline-first, axée sur un apprentissage efficace et sans distraction.