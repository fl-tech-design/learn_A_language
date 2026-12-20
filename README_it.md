# Learn A Language

Una potente app per l'apprendimento delle lingue, **offline** e **senza pubblicità**, ottimizzata per Android, Linux Desktop e Windows 11.

**[English](README.md) | [Deutsch](README_de.md) | [Français](README_fr.md) | [Español](README_es.md) | [Русский](README_ru.md) | [Ελληνικά](README_el.md) | [Português](README_pt.md)**

## Offline-First (Requisito fondamentale)

Questa app **deve** essere completamente funzionante **senza connessione a Internet** dopo l'installazione. È un vincolo di progettazione rigoroso che governa ogni futura funzionalità e dipendenza.

- **Online consentito solo per:** installazione/aggiornamento dell'app e download dei pacchetti lingua (ZIP delle lingue).
- **Online vietato per:** l'uso dell'app, la sincronizzazione, le analisi (analytics), i servizi cloud o qualsiasi chiamata a server/API durante il normale funzionamento.

**Regola:** Nessuna dipendenza deve richiedere Internet durante l'esecuzione. Ogni nuova funzionalità e dipendenza **deve** rispettare questo vincolo — altrimenti non verrà accettata.

> Verifica `pubspec.yaml` (16.12.2026): nessuna dipendenza online nascosta. L'unica libreria di rete (`http`) serve esclusivamente al download consentito dei pacchetti lingua; la riproduzione audio usa solo file locali.

## Stato attuale

| Componente | Valore |
|---|---|
| Hash di commit (stato del codice) | `1789771609742b12ed213759b3c537b22e5210fb` (`1789771`) |
| Branch | `main` |
| Versione dell'app | `1.48.0+95` (`pubspec.yaml`) |
| Data | 17.12.2026 |

> Questa sezione viene aggiornata a ogni modifica rilevante (ad es., prima dei report di analisi) affinché lo stato documentato del codice resti riproducibile (Ticket #57). La versione è gestita esclusivamente in `pubspec.yaml` (`<version>+<build>`).

## Caratteristiche principali

- **100% offline e senza pubblicità**: Tutti i dati sono salvati localmente sul dispositivo. Nessun tracker, nessuna pubblicità, nessuna dipendenza esterna per le funzionalità principali.
- **Sistema di ripetizione spaziata**: 9 livelli (0–8) con intervalli di ripetizione lineari da 1 a 8 giorni; dal livello 8 una parola è considerata appresa e resta in circolazione (16, 32, 64, 128, 256 giorni – tetto 256).
- **Esame per corso**: si sblocca quando tutte le parole sono verdi; 30 esercizi di comprensione scritta, grammatica e vocabolario (60 % per superare, offline, senza limite di tempo).
- **Logica delle serie giornaliere**: Monitoraggio motivazionale e visualizzazione dei giorni di apprendimento consecutivi.
- **Modalità di apprendimento**: Per categoria, parole nuove, parole in scadenza e parole già apprese; la dimensione della sessione è selezionabile (3, 5 o 10 parole).
- **Panoramica dei progressi**: Una tabella di parole di sola lettura per categoria che mostra il livello attuale di ogni parola con badge colorati (grigio = nuova, verde = appresa).
- **Modalità di gioco**: Un quiz «Turbo» per il vocabolario già appreso, più cruciverba, impiccato, completamento e ricerca di parole, ognuno con la propria selezione di difficoltà.
- **Grammatica**: Elenco degli argomenti con filtro opzionale per livello QCER e vista di dettaglio per argomento.
- **Dialoghi**: I dialoghi del corso come elenco; ogni battuta è riproducibile come audio.
- **Testi di lettura**: Testi di lettura raggruppati con domande di comprensione valutate subito (non viene salvato alcun progresso).
- **Gestione utenti locale**: Registrazione, accesso e gestione di più profili utente direttamente sul dispositivo.
- **Gestione dei pacchetti lingua**: Le lingue vengono installate, aggiornate e rimosse su richiesta come ZIP di corsi — nessuna lingua è preinstallata.
- **Multi-piattaforma**: Funziona nativamente su Android, Linux Desktop e Windows 11 (x64).

## Stack tecnologico

- **Framework**: Flutter (Dart, SDK >= 3.1.0; la CI compila con Flutter 3.47.9)
- **Gestione stato**: Provider (ChangeNotifier)
- **Navigazione**: Tabella di route `MaterialApp.routes` con `Navigator.pushNamed` (routing dichiarativo)
- **Persistenza dati**: Salvataggio JSON locale tramite path_provider (con copia automatica degli asset al primo avvio)
- **Audio**: `audioplayers`, solo file locali
- **Rete**: `http` esclusivamente per il download dei pacchetti lingua; `archive` decomprime gli ZIP dei corsi
- **Localizzazione**: l10n di Flutter (`lib/l10n/app_<lang>.arb`, `generate: true`); lingue dell'interfaccia: de, en, es, fr, ru, el, it, pt
- **UI/Design**: Font predefiniti della piattaforma con catena di fallback (nessun font incluso, Ticket #112) e un AppTheme personalizzato per un aspetto coerente.

## Piattaforme supportate

| Piattaforma | Stato | Note |
|---|---|---|
| Android | supportata | Application ID `io.github.fltechdesign.learn_a_language`; installazione via ADB, il debug wireless funziona da Android 11 |
| Linux Desktop | supportata | La build richiede i pacchetti di sviluppo GTK 3 e GStreamer elencati nel workflow CI |
| Windows 11 (x64) | supportata | Una build release è possibile solo su Windows; si distribuisce la cartella completa del bundle |

## Architettura

- **Avvio**: `main.dart` collega solo servizi e stati; il `LoadingScreen` (route `/`) esegue l'inizializzazione del file system, la copia degli asset, l'auto-login e esattamente un passaggio di inizializzazione/migrazione del vocabolario.
- **Stato (Provider/ChangeNotifier)**: `DataState` (dati base/app, lingua dell'interfaccia, colori, dizionari installati), `NavigationState` (modalità parola, categoria selezionata, corso attivo) e `UserState` (utente attivo e progressi). I problemi di archiviazione passano dal `StorageErrorBus`.
- **Servizi**: `FileService` (I/O JSON, contenimento dei percorsi, rilevamento dei layout dei dizionari), `UserManager`, `VocabManager`/`VocabQueries` (livelli e scadenze), `PackManager` (manifest, installazione/disinstallazione, recovery), `AudioService`, `GrammarManager`, `DialogueService`, `ReadingService`, `SessionManager` (ripristino sessione) e `StorageSpace` (verifica spazio libero).
- **Routing**: `lib/routes.dart` è l'unica fonte di verità (costanti `AppRoutes` e tabella `appRoutes`); deliberatamente nessun GoRouter.
- **Posizione dei dati**: la directory dei documenti dell'app (risolta via `path_provider`) contiene `data_base/base_data.json`, `data_app/app_data.json`, i profili in `data_app/files_user/data_<user>.json`, lo stato di sessione `data_app/last_session.json`, oltre a `language_dict/`, `audio/`, `grammar/` e i marker dei pacchetti.
- **Contesto del corso**: la lingua di destinazione segue il corso aperto, non la lingua madre; accessi al dizionario e audio usano lo stesso contesto di corso.
- **Errori**: problemi di I/O generano `PersistenceException`/`PathRejectedException` e vengono mostrati tramite il `StorageErrorBus`; un `app_data.json` difettoso viene ricostruito all'avvio.

## Struttura del progetto

Il progetto segue un'architettura pulita e modulare all'interno della directory `lib/`, che ne garantisce manutenibilità e scalabilità:

```
lib/
├── main.dart                          # Punto di ingresso (servizi + cablaggio Provider)
├── routes.dart                        # Tabella di route centrale (AppRoutes + appRoutes)
├── managers/                          # DataState, NavigationState, UserState e i manager
│                                      # (user, vocab, vocab_queries, grammar, session)
├── models/                            # Modelli JSON (app, vocab, grammar, dialogue,
│                                      # reading, alphabet, registro delle lingue)
├── screens/                           # Schermate e motori di gioco in Dart puro
│   ├── loading_screen.dart            # Caricamento/init, copia asset, auto-login, migrazione vocabolario
│   ├── start_screen.dart              # Menu principale / pagina iniziale
│   ├── learning_screen.dart           # Selezione di corso e categoria
│   ├── top_category_screen.dart       # Elenco delle raccolte di una categoria principale
│   ├── collection_screen.dart         # Raccolta che elenca le sue sottocategorie
│   ├── category_screen.dart           # Categoria con modalità (Nuove/In scadenza/Apprese)
│   ├── word_screen.dart               # Carte-parola (visualizzazione e verifica della risposta)
│   ├── due_word_screen.dart           # Ripasso delle parole in scadenza (ripetizione spaziata)
│   ├── progress_group_screen.dart     # Tabella di sola lettura per categoria con badge
│   ├── dialogue_screen.dart           # Dialoghi del corso con audio per battuta
│   ├── reading_screen.dart            # Testi di lettura con domande di comprensione
│   ├── grammar_screen.dart            # Elenco degli argomenti di grammatica (filtro opzionale per livello)
│   ├── grammar_detail_screen.dart     # Dettaglio di un argomento di grammatica
│   ├── game_choose_screen.dart        # Hub «Scegli il gioco»
│   ├── game_screen.dart               # Quiz Turbo (vite, punteggio, timer)
│   ├── turbo_lv_select_screen.dart    # Selezione difficoltà Turbo
│   ├── crossword_screen.dart          # Schermata del gioco del cruciverba
│   ├── crossword_lv_select_screen.dart# Selezione difficoltà cruciverba
│   ├── hangman_screen.dart            # Gioco dell'impiccato
│   ├── hangman_lv_select_screen.dart  # Selezione difficoltà impiccato
│   ├── fill_in_screen.dart            # Gioco di completamento (frasi con lacune)
│   ├── fill_in_lv_select_screen.dart  # Selezione difficoltà completamento
│   ├── word_search_screen.dart        # Gioco della ricerca di parole
│   ├── word_search_lv_select_screen.dart  # Selezione difficoltà ricerca di parole
│   ├── crossword_engine.dart          # Logica del cruciverba (Dart puro, senza Flutter)
│   ├── fill_in_engine.dart            # Logica di completamento (Dart puro, senza Flutter)
│   ├── hangman_engine.dart            # Logica dell'impiccato (Dart puro, senza Flutter)
│   ├── word_search_engine.dart        # Logica della griglia di ricerca parole (Dart puro, senza Flutter)
│   ├── settings_screen.dart           # Impostazioni (auto-login, parole per sessione, utenti)
│   └── word_labels.dart               # Helper di etichette per la UI delle parole
├── services/                          # FileService, PackManager, AudioService, GrammarManager,
│                                      # DialogueService, ReadingService, StorageSpace,
│                                      # StorageErrorBus e le convenzioni dei percorsi dei pacchetti
├── widgets/                           # Componenti UI riutilizzabili (app_widgets, version_label)
├── dialogs/                           # Dialoghi info, login, utente, limite, game over,
│                                      # conferma
├── theme/                             # Tavolozza colori centrale e ThemeData
└── l10n/                              # File ARB + AppLocalizations generate

test/                                  # Test unitari e dei widget (flutter test)
assets/                                # data_app, data_base, fonts, game_assets, images
```

## Per iniziare

### Prerequisiti
- Flutter SDK (>= 3.1.0) installato
- Un editor a scelta (p. es. VS Code o Android Studio)

### Installazione ed esecuzione

1. Clona il repository:
   git clone https://github.com/fl-tech-design/learn_A_language.git
   cd learn_A_language

2. Installa le dipendenze:
   flutter pub get

3. Esegui l'app (p. es. su Linux Desktop o su un dispositivo Android collegato/emulatore):
   flutter run

### Installazione tramite debug wireless (Android 11+, mantiene i dati utente)

> L'installazione sopra un'app esistente **non cancella mai** i tuoi dati. I dati
> vengono persi solo se l'app viene **disinstallata**. Aggiornare una build con
> `install -r` mantiene tutti i dati locali (parole, livelli, serie).

**Policy di build:** usa sempre la build **release**. Una build **debug** solo
come eccezione, se una build release non è installabile o se serve un debug
esplicito.

> Le build release sono firmate con il **keystore release** del progetto, letto
> da `android/key.properties` (mai committato; vedi
> [RELEASE_SIGNING.md](RELEASE_SIGNING.md) per configurazione, backup e note
> per gli store). Le build debug continuano a usare il **keystore debug** di
> Android. Release e debug hanno quindi firme *diverse*: un APK release non può
> essere installato sopra una build debug — o sopra vecchie build
> `com.example…` firmate in debug — senza prima disinstallare (la
> disinstallazione cancella i dati locali). Senza `android/key.properties`, gli
> APK release tornano alla firma debug e le build bundle (AAB) vengono rifiutate.

Funziona su Android 11+ con **debug wireless** attivato. La porta di associazione è
**dinamica** — usa sempre l'indirizzo IP/porta mostrati sul telefono.

1. Sul telefono attiva **Opzioni sviluppatore → Debug wireless** e tocca
   **Associa dispositivo con codice**. Il telefono mostra ora un IP, una porta e un
   codice di associazione a 6 cifre.
2. Sul computer esegui l'associazione e la connessione:
   adb pair IP:PORTA <codice-a-6-cifre>
   adb connect IP:PORTA            # usa la porta mostrata sul telefono
3. Verifica che il dispositivo sia collegato (deve essere elencato):
   adb devices
4. Compila l'**APK release** e installalo sopra l'app attuale (mantiene tutti i
   dati):
   flutter build apk --release
   adb -s IP:PORTA install -r build/app/outputs/flutter-apk/app-release.apk

Solo come eccezione (p. es. se l'installazione release fallisce o per il debug):
   flutter build apk --debug
   adb -s IP:PORTA install -r build/app/outputs/flutter-apk/app-debug.apk

> `-r` sostituisce l'app mantenendo i dati. Un errore "firma non corrispondente"
> significa che l'app installata ha un'altra firma — **non disinstallare** (così
> si cancellano i dati utente); usa invece il tipo di build/keystore
> corrispondente.

## Gestione degli utenti

- I profili sono salvati localmente in `data_app/files_user/data_<user>.json`; l'elenco degli utenti registrati e l'accesso attivo sono in `data_app/app_data.json`. Nulla lascia il dispositivo.
- I profili vengono creati, connessi ed eliminati nelle impostazioni; più profili possono coesistere sullo stesso dispositivo.
- L'auto-login opzionale («resta connesso») evita la finestra di accesso all'avvio.
- La lingua madre e la dimensione della sessione (3, 5 o 10 parole) si impostano anch'esse nelle impostazioni.
- Eliminando un profilo si rimuove il suo file di progressi (`data_<user>.json` più backup). I pacchetti lingua installati e i dati dell'app restano intatti.

## Sistema di apprendimento

- Ogni voce di vocabolario ha un livello da 0: 0 = nuova, 1–8 = attesa da 1 a 8 giorni, da 9 = 16, 32, 64, 128, 256 giorni (tetto 256); appresa dal livello 8 (segno verde, resta in circolazione).
- Una categoria offre le parole nuove, quelle in scadenza (ripetizione spaziata) e quelle apprese; l'elenco delle scadenze deriva dal livello e dalla data `review_due` salvata.
- La dimensione della sessione (3, 5 o 10 parole) si imposta nelle impostazioni e limita quante carte mostra una sessione.
- La serie giornaliera conta i giorni consecutivi con attività ed è mostrata nella pagina iniziale.
- La tabella dei progressi per categoria è di sola lettura e mostra ogni parola con il suo badge di livello (grigio = nuova, verde = appresa).

## Modalità di gioco

- **Turbo** interroga solo il vocabolario già appreso e funziona con vite, punteggio e timer.
- **Cruciverba**, **Impiccato**, **Completamento** e **Ricerca di parole** hanno ciascuno la propria selezione di difficoltà e usano il vocabolario del corso attivo.
- Tutta la logica di gioco sta in motori Dart puri (`crossword_engine.dart`, `fill_in_engine.dart`, `hangman_engine.dart`, `word_search_engine.dart`) ed è testata senza Flutter.
- **Grammatica** è indipendente dall'SRS: un elenco di argomenti (filtrabile per livello QCER) apre una vista di dettaglio.
- **Dialoghi** elenca i dialoghi del corso attivo; ogni battuta riproduce il suo audio.
- **Testi di lettura** funziona in tre passaggi (gruppi → testi → testo con domande); le risposte sono valutate subito e non viene salvato alcun progresso.

## Gestione dei pacchetti lingua

- Nessuna lingua è preinstallata (Ticket #68). Una lingua viene installata, aggiornata e rimossa su richiesta nell'app.
- Fonte: un repository per lingua (`fl-tech-design/learn_A_language_packs_<lang>`). L'app carica il manifest `main/manifest/manifest.json` di tutte le lingue dei corsi in parallelo e li unisce in un unico catalogo; se un repository non è disponibile, mancano solo i suoi corsi.
- Un pacchetto corso per lingua e livello (ID `<lang>_<level>`). Una voce del manifest contiene versione, dimensione, SHA-256, URL di release e `min_app_version`.
- Sequenza di installazione: verifica di `min_app_version` → verifica dello spazio libero → download in streaming → verifica di dimensione e SHA-256 → estrazione. L'installazione è transazionale (staging + backup + journal) e le operazioni interrotte vengono ripristinate all'avvio successivo.
- I dizionari installati usano il layout piatto `language_dict/<lang>_<category>/…`; i file audio e di grammatica sono accanto.
- L'app confronta la versione del manifest con il marker installato e propone aggiornamenti per corso. La disinstallazione è basata su marker: i file condivisi con altri corsi restano, i progressi dell'utente non vengono toccati.
- Dopo l'installazione l'app funziona completamente offline; fonti, formati e processo di release dei pacchetti sono documentati nel repository `learn_A_language_packs`.

## Sviluppo e test

- Requisiti: Flutter SDK (Dart >= 3.1.0); la CI usa Flutter **3.47.9** in modo fisso, così i risultati locali e della CI coincidono.
- `flutter pub get` installa le dipendenze; la localizzazione viene generata da `lib/l10n/app_*.arb` (`generate: true` in `pubspec.yaml`, configurazione in `l10n.yaml`).
- `flutter analyze` applica le regole di `analysis_options.yaml` (`flutter_lints` più regole del progetto).
- `flutter test` esegue i test unitari e dei widget in `test/`. I servizi accettano dipendenze iniettate (`baseDirOverride`, client asset/HTTP propri), quindi i test non richiedono né archiviazione del dispositivo né rete.
- `.github/workflows/ci.yml` esegue analyze + test e compila Linux (release), Android (APK debug — la CI non ha keystore) e Windows (release). Il job Linux installa GTK 3, CMake/Ninja/Clang e i pacchetti di sviluppo GStreamer; il job Windows installa `unzip`.
- `CONTRIBUTING.md` richiede un `flutter test` superato prima di ogni pull request.

## Processo di release

- **Versione**: gestita esclusivamente in `pubspec.yaml` come `<version>+<build>`; la parte build è il `versionCode` Android e non deve mai diminuire. Gradle prende `versionName`/`versionCode` da Flutter.
- **Android**: Application ID `io.github.fltechdesign.learn_a_language`. La firma è letta da `android/key.properties` (mai committato). Con quel file, APK e AAB sono firmati con la chiave reale; senza, un APK release resta firmato in debug e una build AAB viene rifiutata. Configurazione, backup e note per gli store: [`RELEASE_SIGNING.md`](RELEASE_SIGNING.md).
- **Build**: `flutter build apk --release`, `flutter build appbundle --release` (richiede `key.properties`), `flutter build linux --release`, `flutter build windows --release` (solo su host Windows; si distribuisce la cartella completa del bundle).
- **Installazione/aggiornamento sul dispositivo**: preferire la build release con `adb install -r` (mantiene i dati); vedi la sezione wireless sopra.
- **Pacchetti lingua** vengono rilasciati separatamente nei repository delle lingue e riassunti in `learn_A_language_packs`; ogni pacchetto dichiara la `min_app_version` necessaria.

## Licenza

Questo progetto è sviluppato come applicazione senza pubblicità, offline-first, focalizzata su un apprendimento efficace e senza distrazioni.
