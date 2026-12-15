import 'package:flutter_test/flutter_test.dart';

import 'package:learn_a_language/services/pack_paths.dart' show collectionFile;
import 'package:learn_a_language/services/reading_service.dart';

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

/// Ticket #134 (Teil B): Laden der Lesetext-Datei aus dem installierten Pack.
void main() {
  final path = collectionFile('de', 'reading_texts');

  Map<String, dynamic> document() => {
        'language': 'de',
        'level': 'A1',
        'groups': [
          {
            'id': 'alltag_tagesablauf',
            'title': 'Alltag & Tagesablauf',
            'level': 'A1',
            'texts': [
              {
                'id': 'reading_01_01',
                'text': 'Anna steht um sechs Uhr auf.',
                'questions': [
                  {
                    'q': 'Wann steht Anna auf?',
                    'options': ['Um sechs', 'Um sieben'],
                    'answer': 0,
                  },
                ],
              },
            ],
          },
        ],
      };

  test('Pfad-Konvention: Sammeldatei im Kategorie-Ordner', () {
    expect(path, 'language_dict/de_reading_texts/de_reading_texts_a1.json');
    expect(collectionFile('el', 'reading_texts'),
        'language_dict/el_reading_texts/el_reading_texts_a1.json');
  });

  test('lädt Lesetexte der Sprache/Stufe', () async {
    final service =
        ReadingServiceImpl(FakeFileService(store: {path: document()}));

    final doc = await service.load(langCode: 'de', level: 'A1');

    expect(doc.isEmpty, isFalse);
    expect(doc.levelLabel, 'A1');
    expect(doc.textCount, 1);
    expect(doc.groups.single.texts.single.questions.single.correctOption,
        'Um sechs');
  });

  test('fehlende Datei → leeres Dokument (kein Fehler)', () async {
    final service = ReadingServiceImpl(FakeFileService());

    final doc = await service.load(langCode: 'de');

    expect(doc.isEmpty, isTrue);
  });

  test('korrupte/unlesbare Datei → leeres Dokument (kein Fehler)', () async {
    final service =
        ReadingServiceImpl(FakeFileService(corruptPaths: {path}));

    final doc = await service.load(langCode: 'de');

    expect(doc.isEmpty, isTrue);
  });

  test('cached je Sprache/Stufe (nur ein Datei-Zugriff)', () async {
    final fileService = _CountingFileService(store: {path: document()});
    final service = ReadingServiceImpl(fileService);

    final first = await service.load(langCode: 'de');
    final second = await service.load(langCode: 'de');

    expect(identical(first, second), isTrue);
    expect(fileService.loadJsonCount, 1);
  });
}
