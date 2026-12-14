# Release-Signierung (Android)

Diese Anleitung beschreibt, wie ein echter Release-Keystore angelegt und für
Play/F-Droid-Builds verwendet wird (Ticket #128). Sie enthält **keine**
Zugangsdaten – Passwörter und Schlüssel gehören niemals ins Repository.

## Aktueller Zustand

- Die endgültige Application ID lautet `io.github.fltechdesign.learn_a_language`
  (`android/app/build.gradle.kts`). Sie ist nach einer Veröffentlichung **nicht
  mehr änderbar**.
- Die Gradle-Konfiguration liest die Signierung aus `android/key.properties`.
- **Ohne** `android/key.properties`:
  - `flutter build apk --release` bleibt wie bisher **debug-signiert**
    (Development-Workflow, Installation über bestehende Builds).
  - `flutter build appbundle --release` wird **abgelehnt** (das Bundle wäre für
    Stores unbrauchbar).
- **Mit** `android/key.properties` werden Release-APK und AAB automatisch mit
  dem echten Schlüssel signiert – ohne weitere Codeänderung.

## Schritt 1: Keystore erzeugen (einmalig)

`keytool` ist im JDK enthalten, es ist keine zusätzliche Installation nötig.
Den Keystore **außerhalb** des Repositories ablegen, z. B. in `~/keystores/`:

```bash
mkdir -p ~/keystores
keytool -genkeypair -v \
  -keystore ~/keystores/learn_a_language-release.keystore \
  -alias learn_a_language \
  -keyalg RSA -keysize 4096 -validity 10000 \
  -dname "CN=fl-tech-design, O=fl-tech-design, C=DE"
```

`keytool` fragt nach einem Keystore-Passwort (mindestens 6 Zeichen). Das
Passwort für den Key entspricht dem Keystore-Passwort, sofern nichts anderes
angegeben wird.

Kontrolle:

```bash
keytool -list -v -keystore ~/keystores/learn_a_language-release.keystore -alias learn_a_language
```

## Schritt 2: `android/key.properties` anlegen

Datei `android/key.properties` erstellen (wird von Git ignoriert, siehe
`.gitignore` und `android/.gitignore`):

```properties
storeFile=/home/BENUTZER/keystores/learn_a_language-release.keystore
storePassword=DEIN_KEYSTORE_PASSWORT
keyAlias=learn_a_language
keyPassword=DEIN_KEY_PASSWORT
```

Hinweise:

- `storeFile` als **absoluten Pfad** angeben (relative Pfade werden gegen
  `android/` aufgelöst).
- Fehlt ein Eintrag, bricht der Release-Build mit einer klaren Meldung ab.
- Die Datei niemals committen, nicht in Chats/Issues kopieren, nicht in
  GitHub Actions ausgeben.

## Schritt 3: Builds

| Ziel | Ohne `key.properties` | Mit `key.properties` |
| --- | --- | --- |
| `flutter build apk --release` | debug-signiert (Dev-Installation) | echt signiert |
| `flutter build appbundle --release` | Abbruch mit Fehlermeldung | echt signiert (AAB für Stores) |

Debug-Builds (`flutter run`, `flutter build apk --debug`) sind von der
Release-Signierung nicht betroffen.

Optionale Signaturkontrolle (Android SDK Build-Tools):

```bash
$ANDROID_HOME/build-tools/<version>/apksigner verify --print-certs \
  build/app/outputs/flutter-apk/app-release.apk
```

## Schritt 4: Schlüssel sicher aufbewahren

Der Verlust des Release-Schlüssels bedeutet: keine Updates der veröffentlichten
App mehr möglich (bei Google Play nur über einen Key-Reset im Play Console).

- Mindestens **zwei** Backups an getrennten Orten (z. B. verschlüsselter
  Datenträger + Passwortmanager-Anhang).
- Passwörter in einem Passwortmanager, nicht in Notizen im Repository.
- Keystore und Passwörter nie in Git, Chats, Screenshots oder CI-Logs.

## Auswirkung auf bestehende Installationen

Sobald der echte Schlüssel aktiv ist, unterscheidet sich die Signatur von den
bisherigen development-signierten Release-APKs. Android akzeptiert dann kein
Update über eine bestehende Installation (`INSTALL_FAILED_UPDATE_INCOMPATIBLE`
bzw. „signature mismatch"). Die App muss **einmalig deinstalliert** werden –
dabei gehen lokale Nutzerdaten verloren (`android:allowBackup="false"`).

Analog gilt für die neue Application ID: Bestehende Development-Installationen
mit `com.example.learn_a_language` werden nicht aktualisiert, sondern erscheinen
als separate App.

## Play / F-Droid

- **Google Play**: Upload als AAB, `versionCode` muss mit jedem Upload steigen.
  Google Play Signing verwaltet den App-Signaturschlüssel; der lokale Keystore
  ist dann der Upload-Key (Rotation möglich). Die Application ID ist dauerhaft
  festgelegt.
- **F-Droid**: F-Droid baut aus dem Quellcode und signiert selbst. Der lokale
  Release-Keystore betrifft dort nur eigene/self-hosted Repositories. Es gelten
  die Inclusion-Policy-Anforderungen (FLOSS, keine proprietären Tracking-/
  Werbe-SDKs) sowie eine eindeutige Application ID.

## Versionierung

- Version wird ausschließlich in `pubspec.yaml` gepflegt: `<version>+<build>`
  (z. B. `1.30.0+63`).
- Gradle übernimmt `versionName`/`versionCode` automatisch aus Flutter.
- Der Build-Teil (`+63`) ist der `versionCode` und darf für Store-Uploads
  niemals kleiner werden.
