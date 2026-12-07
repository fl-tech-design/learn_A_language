# Contributing — Learn A Language

## Offline-First ist Pflicht

Diese App **muss** nach der Installation und dem Sprachpaket-Download vollständig **ohne Internetverbindung** funktionieren. Diese Restriktion ist verbindlich für jede neue Funktion und jede neue Abhängigkeit.

- **Online nur erlaubt für:** App-Installation/-Update und den Sprachpaket-Download (Language-ZIPs).
- **Online verboten für:** die App-Nutzung, Sync, Analytics, Crash-Reporting, Remote-Config, Cloud- oder Server-APIs im laufenden Betrieb.

**Regel:** Keine Abhängigkeit darf im laufenden Betrieb Internet voraussetzen. Neue Features und Dependencies, die diese Vorgabe verletzen, werden nicht akzeptiert.

## PR-Prüfkriterien

- [ ] Keine Abhängigkeit setzt im laufenden Betrieb Internet voraus.
- [ ] Neue Features funktionieren offline (nach installiertem Sprachpaket).
- [ ] `pubspec.yaml` enthält kein Analytics-, Crash-Reporting-, Ads- oder Remote-Config-SDK.
- [ ] Netzwerkzugriffe (falls nötig) sind ausschließlich dem Sprachpaket-Download vorbehalten.

## Tests

- `flutter test` vor jedem Pull Request ausführen.
