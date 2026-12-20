import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// Ticket #165, AK 3: In `lib/managers/` und `lib/screens/` dürfen keine fest
/// deutsch codierten Benutzer-Meldungen mehr stehen. Log-Texte (`log(…`,
/// `developer.log(…`) und Kommentare sind ausgenommen.
///
/// Der Test sucht die ehemals deutsch codierten Meldungen als Zeichenketten.
/// Er schlägt an, sobald eine davon in einer Code-Zeile wieder auftaucht –
/// damit kann die Lokalisierung nicht unbemerkt zurückfallen.
void main() {
  /// Wortlaut der Meldungen, die vor #165 fest deutsch in `lib/managers/`
  /// gebaut wurden.
  const verboten = <String>[
    'Richtig! Gut gemacht',
    'Leider falsch',
    'Ausgezeichnet',
    'Wort nicht gefunden',
    'Interner Fehler',
    'existiert bereits',
    'wurde erfolgreich erstellt',
    'Die Datenbank ist nicht verfügbar',
    'Übernahme fehlgeschlagen',
    'Fortschritt konnte nicht gespeichert werden',
    'Benutzer konnte nicht',
    'konnte nicht gelöscht werden',
  ];

  bool istLogOderKommentar(String line) {
    final t = line.trimLeft();
    return t.startsWith('//') ||
        t.startsWith('///') ||
        t.startsWith('*') ||
        t.startsWith('log(') ||
        t.startsWith('log(\'') ||
        t.contains('developer.log(') ||
        t.contains(' log(\'');
  }

  test('keine deutsch codierten Benutzer-Meldungen in lib/managers', () {
    _pruefeVerzeichnis('lib/managers', verboten, istLogOderKommentar);
  });

  test('keine deutsch codierten Benutzer-Meldungen in lib/screens', () {
    _pruefeVerzeichnis('lib/screens', verboten, istLogOderKommentar);
  });
}

void _pruefeVerzeichnis(
    String dir, List<String> verboten, bool Function(String) ausgenommen) {
  final verzeichnis = Directory(dir);
  expect(verzeichnis.existsSync(), isTrue, reason: '$dir fehlt');

  final treffer = <String>[];
  for (final entity in verzeichnis.listSync(recursive: true)) {
    if (entity is! File || !entity.path.endsWith('.dart')) continue;
    final zeilen = entity.readAsLinesSync();
    for (var i = 0; i < zeilen.length; i++) {
      final zeile = zeilen[i];
      if (ausgenommen(zeile)) continue;
      for (final wort in verboten) {
        if (zeile.contains(wort)) {
          treffer.add('${entity.path}:${i + 1}: $wort');
        }
      }
    }
  }
  expect(treffer, isEmpty,
      reason: 'Deutsch codierte Benutzer-Meldungen gefunden:\n'
          '${treffer.join('\n')}');
}
