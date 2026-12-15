import 'package:flutter_test/flutter_test.dart';

import 'package:learn_a_language/services/dialogue_service.dart';
import 'package:learn_a_language/services/pack_paths.dart' show collectionFile;

import 'helpers/fakes.dart';

/// Zählt [loadJson]-Aufrufe, um den Cache des Service zu prüfen.
class _CountingFileService extends FakeFileService {
  int loadJsonCount = 0;

  _CountingFileService({super.store});

  @override
  Future<Map<String, dynamic>> loadJson(String relativePath) {
    loadJsonCount++;
    return super.loadJson(relativePath);
  }
}

/// Ticket #134 (Teil A): Laden der Dialog-Datei aus dem installierten Pack.
void main() {
  final path = collectionFile('de', 'dialogues');

  Map<String, dynamic> document() => {
        'language': 'de',
        'category': 'dialogues',
        'level': 'a1',
        'entries': [
          {
            'id': 'greet_01',
            'group': 'greetings',
            'title': 'Informelle Begrüßung',
            'turns': [
              {
                'speaker': 'A',
                'text': 'Hallo, wie geht\'s?',
                'audio':
                    'audio/de/dialogues/de_dialogue_greet_01_turn1_m.mp3',
              },
            ],
            'note': 'du-Form unter Freunden.',
          },
        ],
      };

  test('Pfad-Konvention: Sammeldatei im Kategorie-Ordner', () {
    expect(path, 'language_dict/de_dialogues/de_dialogues_a1.json');
    expect(collectionFile('el', 'dialogues', level: 'A1'.toLowerCase()),
        'language_dict/el_dialogues/el_dialogues_a1.json');
  });

  test('lädt Dialoge der Sprache/Stufe', () async {
    final service = DialogueServiceImpl(
        FakeFileService(store: {path: document()}));

    final doc = await service.load(langCode: 'de', level: 'A1');

    expect(doc.isEmpty, isFalse);
    expect(doc.language, 'de');
    expect(doc.levelLabel, 'A1');
    expect(doc.entries.single.title, 'Informelle Begrüßung');
    expect(doc.entries.single.turns.single.hasAudio, isTrue);
  });

  test('fehlende Datei → leeres Dokument (kein Fehler)', () async {
    final service = DialogueServiceImpl(FakeFileService());

    final doc = await service.load(langCode: 'de');

    expect(doc.isEmpty, isTrue);
  });

  test('korrupte/unlesbare Datei → leeres Dokument (kein Fehler)', () async {
    final service = DialogueServiceImpl(
        FakeFileService(corruptPaths: {path}));

    final doc = await service.load(langCode: 'de');

    expect(doc.isEmpty, isTrue);
  });

  test('cached je Sprache/Stufe (nur ein Datei-Zugriff)', () async {
    final fileService = _CountingFileService(store: {path: document()});
    final service = DialogueServiceImpl(fileService);

    final first = await service.load(langCode: 'de');
    final second = await service.load(langCode: 'de');

    expect(identical(first, second), isTrue);
    expect(fileService.loadJsonCount, 1);
  });
}
