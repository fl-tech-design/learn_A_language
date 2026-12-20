# Learn A Language

Una potente aplicación de aprendizaje de idiomas **sin conexión** y **sin anuncios**, optimizada para Android, Linux Desktop y Windows 11.

**[English](README.md) | [Deutsch](README_de.md) | [Français](README_fr.md) | [Русский](README_ru.md) | [Ελληνικά](README_el.md) | [Italiano](README_it.md) | [Português](README_pt.md)**

## Offline-First (Requisito fundamental)

Esta aplicación **debe** ser totalmente funcional **sin conexión a Internet** tras la instalación. Es una restricción de diseño estricta que rige cada función y dependencia futura.

- **En línea permitido solo para:** instalación/actualización de la app y descarga de paquetes de idiomas (ZIP de idiomas).
- **En línea prohibido para:** el uso de la app, la sincronización, el análisis (analytics), los servicios en la nube o cualquier llamada a servidor/API durante el funcionamiento normal.

**Regla:** Ninguna dependencia debe requerir Internet en tiempo de ejecución. Cada nueva función y dependencia **debe** cumplir esta restricción; de lo contrario, no se aceptará.

> Comprobación de `pubspec.yaml` (16.12.2026): sin dependencias en línea ocultas. La única biblioteca de red (`http`) se usa exclusivamente para la descarga permitida de paquetes de idiomas; la reproducción de audio usa solo archivos locales.

## Estado actual

| Componente | Valor |
|---|---|
| Hash de commit (estado del código) | `1789771609742b12ed213759b3c537b22e5210fb` (`1789771`) |
| Rama | `main` |
| Versión de la app | `1.47.0+94` (`pubspec.yaml`) |
| Fecha | 17.12.2026 |

> Esta sección se actualiza con cada cambio relevante (p. ej., antes de los informes de análisis) para que el estado documentado del código siga siendo reproducible (Ticket #57). La versión se gestiona exclusivamente en `pubspec.yaml` (`<version>+<build>`).

## Funciones principales

- **100 % sin conexión y sin anuncios**: Todos los datos se almacenan localmente en el dispositivo. Sin rastreadores, sin anuncios, sin dependencias externas para la funcionalidad principal.
- **Sistema de repetición espaciada**: 9 niveles (0–8) con intervalos de repetición lineales de 1 a 8 días; a partir del nivel 8 una palabra cuenta como aprendida y sigue en circulación (16, 32, 64, 128, 256 días – tope 256).
- **Examen por curso**: se desbloquea cuando todas las palabras están en verde; 30 tareas de comprensión lectora, gramática y vocabulario (60 % para aprobar, offline, sin límite de tiempo).
- **Lógica de racha diaria**: Seguimiento motivacional y visualización de días consecutivos de aprendizaje.
- **Modos de aprendizaje**: Por categoría, palabras nuevas, pendientes y ya aprendidas; el tamaño de la sesión es seleccionable (3, 5 o 10 palabras).
- **Resumen de progreso**: Una tabla de palabras de solo lectura por categoría que muestra el nivel actual de cada palabra con insignias de nivel de colores (gris = nueva, verde = aprendida).
- **Modos de juego**: Un cuestionario «Turbo» para vocabulario ya aprendido, más crucigrama, ahorcado, completar huecos y sopa de letras, cada uno con su propia selección de dificultad.
- **Gramática**: Lista de temas con filtro opcional por nivel MCER y una vista de detalle por tema.
- **Diálogos**: Los diálogos del curso en forma de lista; cada intervención se puede reproducir como audio.
- **Textos de lectura**: Textos agrupados con preguntas de comprensión que se evalúan al instante (no se guarda progreso).
- **Gestión local de usuarios**: Registro, inicio de sesión y gestión de varios perfiles directamente en el dispositivo.
- **Gestión de paquetes de idiomas**: Los idiomas se instalan, actualizan y eliminan a demanda como ZIP de cursos: ningún idioma está preinstalado.
- **Multiplataforma**: Funciona de forma nativa en Android, Linux Desktop y Windows 11 (x64).

## Tecnologías utilizadas

- **Framework**: Flutter (Dart, SDK >= 3.1.0; la CI compila con Flutter 3.47.9)
- **Gestión de estado**: Provider (ChangeNotifier)
- **Navegación**: tabla de rutas `MaterialApp.routes` con `Navigator.pushNamed` (enrutamiento declarativo)
- **Persistencia de datos**: Almacenamiento local en JSON mediante path_provider (con copia automática de assets en el primer inicio)
- **Audio**: `audioplayers`, solo archivos locales
- **Red**: `http` exclusivamente para la descarga de paquetes de idiomas; `archive` descomprime los ZIP de cursos
- **Localización**: l10n de Flutter (`lib/l10n/app_<lang>.arb`, `generate: true`); idiomas de la interfaz: de, en, es, fr, ru, el, it, pt
- **UI/Diseño**: Fuentes predeterminadas de la plataforma con cadena de respaldo (sin fuentes integradas, Ticket #112) y un AppTheme personalizado para una apariencia consistente.

## Plataformas compatibles

| Plataforma | Estado | Notas |
|---|---|---|
| Android | compatible | ID de aplicación `io.github.fltechdesign.learn_a_language`; instalación vía ADB, la depuración inalámbrica funciona en Android 11+ |
| Linux Desktop | compatible | La compilación necesita los paquetes de desarrollo de GTK 3 y GStreamer indicados en el flujo de CI |
| Windows 11 (x64) | compatible | Una compilación release solo es posible en Windows; se distribuye la carpeta completa del bundle |

## Arquitectura

- **Arranque**: `main.dart` solo conecta los servicios y estados; el `LoadingScreen` (ruta `/`) realiza la inicialización del sistema de archivos, la copia de assets, el auto-login y exactamente una pasada de inicialización/migración de vocabulario.
- **Estado (Provider/ChangeNotifier)**: `DataState` (datos base/app, idioma de la interfaz, colores, diccionarios instalados), `NavigationState` (modo de palabra, categoría seleccionada, curso activo) y `UserState` (usuario activo y progreso). Los problemas de almacenamiento se difunden por el `StorageErrorBus`.
- **Servicios**: `FileService` (E/S JSON, contención de rutas, detección de layouts de diccionario), `UserManager`, `VocabManager`/`VocabQueries` (niveles y vencimientos), `PackManager` (manifiestos, instalación/desinstalación, recovery), `AudioService`, `GrammarManager`, `DialogueService`, `ReadingService`, `SessionManager` (restauración de sesión) y `StorageSpace` (comprobación de espacio libre).
- **Enrutamiento**: `lib/routes.dart` es la única fuente de verdad (constantes `AppRoutes` y tabla `appRoutes`); deliberadamente sin GoRouter.
- **Ubicación de datos**: el directorio de documentos de la app (resuelto vía `path_provider`) contiene `data_base/base_data.json`, `data_app/app_data.json`, los perfiles en `data_app/files_user/data_<user>.json`, el estado de sesión `data_app/last_session.json`, además de `language_dict/`, `audio/`, `grammar/` y los marcadores de paquetes.
- **Contexto del curso**: el idioma objetivo sigue el curso abierto, no la lengua materna; los accesos al diccionario y el audio usan el mismo contexto de curso.
- **Errores**: los problemas de E/S lanzan `PersistenceException`/`PathRejectedException` y se muestran por el `StorageErrorBus`; un `app_data.json` defectuoso se reconstruye al arrancar.

## Estructura del proyecto

El proyecto sigue una arquitectura limpia y modular dentro del directorio `lib/`, garantizando mantenibilidad y escalabilidad:

```
lib/
├── main.dart                          # Punto de entrada (servicios + cableado de Provider)
├── routes.dart                        # Tabla de rutas central (AppRoutes + appRoutes)
├── managers/                          # DataState, NavigationState, UserState y los managers
│                                      # (user, vocab, vocab_queries, grammar, session)
├── models/                            # Modelos JSON (app, vocab, grammar, dialogue,
│                                      # reading, alphabet, registro de idiomas)
├── screens/                           # Pantallas y motores de juego en Dart puro
│   ├── loading_screen.dart            # Carga/init, copia de assets, auto-login, migración de vocabulario
│   ├── start_screen.dart              # Menú principal / página de inicio
│   ├── learning_screen.dart           # Selección de curso y categoría
│   ├── top_category_screen.dart       # Lista de colecciones de una categoría superior
│   ├── collection_screen.dart         # Colección que muestra sus subcategorías
│   ├── category_screen.dart           # Categoría con modos (Nuevas/Pendientes/Aprendidas)
│   ├── word_screen.dart               # Tarjetas de palabras (visualización y comprobación)
│   ├── due_word_screen.dart           # Repaso de palabras pendientes (repetición espaciada)
│   ├── progress_group_screen.dart     # Tabla de solo lectura por categoría con insignias
│   ├── dialogue_screen.dart           # Diálogos del curso con audio por intervención
│   ├── reading_screen.dart            # Textos de lectura con preguntas de comprensión
│   ├── grammar_screen.dart            # Lista de temas de gramática (filtro opcional por nivel)
│   ├── grammar_detail_screen.dart     # Vista de detalle de un tema de gramática
│   ├── game_choose_screen.dart        # Centro «Elegir juego»
│   ├── game_screen.dart               # Quiz Turbo (vidas, puntos, temporizador)
│   ├── turbo_lv_select_screen.dart    # Selección de dificultad Turbo
│   ├── crossword_screen.dart          # Pantalla del juego de crucigrama
│   ├── crossword_lv_select_screen.dart# Selección de dificultad del crucigrama
│   ├── hangman_screen.dart            # Juego del ahorcado
│   ├── hangman_lv_select_screen.dart  # Selección de dificultad del ahorcado
│   ├── fill_in_screen.dart            # Juego de completar huecos (frases con huecos)
│   ├── fill_in_lv_select_screen.dart  # Selección de dificultad de completar huecos
│   ├── word_search_screen.dart        # Juego de sopa de letras
│   ├── word_search_lv_select_screen.dart  # Selección de dificultad de la sopa de letras
│   ├── crossword_engine.dart          # Lógica del crucigrama (Dart puro, sin Flutter)
│   ├── fill_in_engine.dart            # Lógica de completar huecos (Dart puro, sin Flutter)
│   ├── hangman_engine.dart            # Lógica del ahorcado (Dart puro, sin Flutter)
│   ├── word_search_engine.dart        # Lógica de sopa de letras (Dart puro, sin Flutter)
│   ├── settings_screen.dart           # Ajustes (auto-login, palabras por sesión, usuarios)
│   └── word_labels.dart               # Ayudas de etiquetas para la interfaz de palabras
├── services/                          # FileService, PackManager, AudioService, GrammarManager,
│                                      # DialogueService, ReadingService, StorageSpace,
│                                      # StorageErrorBus y las convenciones de rutas de paquetes
├── widgets/                           # Componentes de UI reutilizables (app_widgets, version_label)
├── dialogs/                           # Diálogos de info, login, usuario, límite, game over,
│                                      # confirmación
├── theme/                             # Paleta de colores central y ThemeData
└── l10n/                              # Archivos ARB + AppLocalizations generadas

test/                                  # Pruebas unitarias y de widgets (flutter test)
assets/                                # data_app, data_base, fonts, game_assets, images
```

## Primeros pasos

### Requisitos previos
- Flutter SDK (>= 3.1.0) instalado
- Un editor de tu elección (p. ej. VS Code o Android Studio)

### Instalación y ejecución

1. Clonar el repositorio:
   git clone https://github.com/fl-tech-design/learn_A_language.git
   cd learn_A_language

2. Instalar dependencias:
   flutter pub get

3. Ejecutar la aplicación (p. ej. en Linux Desktop o un dispositivo/emulador Android conectado):
   flutter run

### Instalación mediante depuración Wi-Fi (Android 11+, conserva los datos)

> Instalar sobre una aplicación existente nunca elimina tus datos. Los datos
> solo se pierden cuando la aplicación se **desinstala**. Actualizar con
> `install -r` conserva todos los datos locales del usuario (palabras, niveles,
> rachas).

**Política de compilación:** usa siempre la compilación **release**. Una compilación **debug**
solo como excepción, si una compilación release no se puede instalar o si se
necesita depurar explícitamente.

> Las compilaciones release se firman con el **keystore release** del proyecto,
> leído de `android/key.properties` (nunca versionado; consulta
> [RELEASE_SIGNING.md](RELEASE_SIGNING.md) para configuración, copia de
> seguridad y notas de tienda). Las compilaciones debug siguen usando el
> **keystore debug** de Android. Por tanto, release y debug tienen firmas
> *distintas*: un APK release no se puede instalar sobre una compilación debug
> — ni sobre compilaciones antiguas `com.example…` firmadas en debug — sin
> desinstalar antes (desinstalar elimina datos locales). Sin
> `android/key.properties`, los APK release vuelven a la firma debug y las
> compilaciones bundle (AAB) se rechazan.

Funciona en Android 11+ con **Depuración inalámbrica** activada. El puerto de
emparejamiento es **dinámico** — usa siempre la IP/puerto que muestra el móvil.

1. Activa en el teléfono **Opciones de desarrollador → Depuración inalámbrica**
   y pulsa **«Emparejar dispositivo con código»**. El móvil muestra ahora una
   IP, un puerto y un código de emparejamiento de 6 dígitos.
2. En el ordenador, empareja y conecta:
   adb pair IP:PORT <código-de-6-dígitos>
   adb connect IP:PORT            # usa el puerto que muestra el móvil
3. Verifica que el dispositivo está conectado (debe aparecer en la lista):
   adb devices
4. Compila el **APK release** e instálalo sobre la aplicación actual (conserva
   todos los datos):
   flutter build apk --release
   adb -s IP:PORT install -r build/app/outputs/flutter-apk/app-release.apk

Solo como excepción (p. ej. si falla la instalación release o para depurar):
   flutter build apk --debug
   adb -s IP:PORT install -r build/app/outputs/flutter-apk/app-debug.apk

> `-r` reemplaza la aplicación conservando sus datos. Si aparece «signature
> mismatch», la aplicación instalada tiene otra firma — **no desinstales** (eso
> borra datos de usuario); usa más bien el tipo de compilación/keystore
> correspondiente.

## Gestión de usuarios

- Los perfiles se guardan localmente en `data_app/files_user/data_<user>.json`; la lista de usuarios registrados y el inicio de sesión activo están en `data_app/app_data.json`. Nada sale del dispositivo.
- Los perfiles se crean, inician sesión y eliminan en los ajustes; varios perfiles pueden convivir en un mismo dispositivo.
- El auto-login opcional («mantener sesión iniciada») evita el diálogo de inicio de sesión al arrancar.
- La lengua materna y el tamaño de la sesión (3, 5 o 10 palabras) también se configuran en los ajustes.
- Al eliminar un perfil se borra su archivo de progreso (`data_<user>.json` y su copia de seguridad). Los paquetes de idiomas instalados y los datos de la app no se tocan.

## Sistema de aprendizaje

- Cada entrada de vocabulario tiene un nivel desde 0: 0 = nueva, 1–8 = espera de 1 a 8 días, desde 9 = 16, 32, 64, 128, 256 días (tope 256); aprendida desde el nivel 8 (marca verde, sigue en circulación).
- Una categoría ofrece las palabras nuevas, las pendientes (repetición espaciada) y las aprendidas; la lista de pendientes se deriva del nivel y de la fecha `review_due` guardada.
- El tamaño de la sesión (3, 5 o 10 palabras) se ajusta en los ajustes y limita cuántas tarjetas muestra una sesión.
- La racha diaria cuenta los días consecutivos con actividad y se muestra en la página de inicio.
- La tabla de progreso por categoría es de solo lectura y muestra cada palabra con su insignia de nivel (gris = nueva, verde = aprendida).

## Modos de juego

- **Turbo** pregunta solo vocabulario ya aprendido y funciona con vidas, puntos y temporizador.
- **Crucigrama**, **Ahorcado**, **Completar huecos** y **Sopa de letras** tienen cada uno su propia selección de dificultad y usan el vocabulario del curso activo.
- Toda la lógica de juego está en motores Dart puros (`crossword_engine.dart`, `fill_in_engine.dart`, `hangman_engine.dart`, `word_search_engine.dart`) y se prueba sin Flutter.
- **Gramática** es independiente del SRS: una lista de temas (opcionalmente filtrada por nivel MCER) abre una vista de detalle.
- **Diálogos** lista los diálogos del curso activo; cada intervención reproduce su audio.
- **Textos de lectura** funciona en tres pasos (grupos → textos → texto con preguntas); las respuestas se evalúan al instante y no se guarda progreso.

## Gestión de paquetes de idiomas

- Ningún idioma está preinstalado (Ticket #68). Un idioma se instala, actualiza y elimina a demanda dentro de la app.
- Fuente: un repositorio por idioma (`fl-tech-design/learn_A_language_packs_<lang>`). La app carga el manifiesto `main/manifest/manifest.json` de todos los idiomas de curso en paralelo y los fusiona en un catálogo único; si un repositorio no está disponible, solo faltan sus cursos.
- Un paquete de curso por idioma y nivel (ID `<lang>_<level>`). Una entrada del manifiesto contiene versión, tamaño, SHA-256, URL de release y `min_app_version`.
- Secuencia de instalación: comprobación de `min_app_version` → comprobación de espacio libre → descarga en streaming → verificación de tamaño y SHA-256 → extracción. La instalación es transaccional (staging + copia de seguridad + journal) y las operaciones interrumpidas se recuperan en el siguiente arranque.
- Los diccionarios instalados usan el layout plano `language_dict/<lang>_<category>/…`; los archivos de audio y gramática están al lado.
- La app compara la versión del manifiesto con el marcador instalado y ofrece actualizaciones por curso. La desinstalación se basa en marcadores: los archivos compartidos con otros cursos permanecen, el progreso del usuario no se toca.
- Tras la instalación la app funciona completamente sin conexión; las fuentes, formatos y el proceso de release de los paquetes están documentados en el repositorio `learn_A_language_packs`.

## Desarrollo y pruebas

- Requisitos: Flutter SDK (Dart >= 3.1.0); la CI fija Flutter **3.47.9** para que los resultados locales y de CI coincidan.
- `flutter pub get` instala las dependencias; la localización se genera desde `lib/l10n/app_*.arb` (`generate: true` en `pubspec.yaml`, configuración en `l10n.yaml`).
- `flutter analyze` aplica las reglas de `analysis_options.yaml` (`flutter_lints` más reglas del proyecto).
- `flutter test` ejecuta las pruebas unitarias y de widgets en `test/`. Los servicios aceptan dependencias inyectadas (`baseDirOverride`, clientes de assets/HTTP propios), por lo que las pruebas no necesitan ni almacenamiento del dispositivo ni red.
- `.github/workflows/ci.yml` ejecuta analyze + pruebas y compila Linux (release), Android (APK debug — la CI no tiene keystore) y Windows (release). El job de Linux instala GTK 3, CMake/Ninja/Clang y los paquetes de desarrollo de GStreamer; el job de Windows instala `unzip`.
- `CONTRIBUTING.md` exige un `flutter test` correcto antes de cada pull request.

## Proceso de release

- **Versión**: se gestiona exclusivamente en `pubspec.yaml` como `<version>+<build>`; la parte build es el `versionCode` de Android y nunca debe disminuir. Gradle toma `versionName`/`versionCode` de Flutter.
- **Android**: ID de aplicación `io.github.fltechdesign.learn_a_language`. La firma se lee de `android/key.properties` (nunca versionado). Con ese archivo, APK y AAB se firman con la clave real; sin él, un APK release queda firmado en debug y una compilación AAB se rechaza. Configuración, copias de seguridad y notas de tienda: [`RELEASE_SIGNING.md`](RELEASE_SIGNING.md).
- **Compilaciones**: `flutter build apk --release`, `flutter build appbundle --release` (requiere `key.properties`), `flutter build linux --release`, `flutter build windows --release` (solo en un host Windows; se distribuye la carpeta completa del bundle).
- **Instalación/actualización en el dispositivo**: preferiblemente la compilación release con `adb install -r` (conserva los datos); ver la sección Wi-Fi arriba.
- **Paquetes de idiomas** se publican por separado en los repositorios de idioma y se resumen en `learn_A_language_packs`; cada paquete declara la `min_app_version` necesaria.

## Licencia

Este proyecto se desarrolla como una aplicación sin anuncios y offline-first, centrada en un aprendizaje efectivo y sin distracciones.