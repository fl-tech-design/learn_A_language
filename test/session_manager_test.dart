import 'package:flutter_test/flutter_test.dart';

import 'package:learn_a_language/managers/grammar_manager.dart';
import 'package:learn_a_language/managers/navigation_state.dart';
import 'package:learn_a_language/managers/session_manager.dart';
import 'package:learn_a_language/models/app_models.dart';
import 'package:learn_a_language/models/grammar_models.dart';

import 'helpers/fakes.dart';

const _sessionPath = 'data_app/last_session.json';

void main() {
  group('SessionManager', () {
    test('save -> load: Rundtrip mit allen Argument-Typen', () async {
      final store = <String, Map<String, dynamic>>{};
      final fs = FakeFileService(store: store);
      final manager = SessionManager(fs, GrammarManagerImpl(fs));

      await manager.save(
        user: 'alice',
        navigationState: NavigationState()
          ..setWordMode('read')
          ..setSelectedCategoryId('grp_alltag'),
        routes: const [
          SessionRoute(name: '/learning'),
          SessionRoute(name: '/category', arguments: 'grp_alltag'),
          SessionRoute(
              name: '/collection',
              arguments: CollectionScreenArgs(collectionId: 'weitere_verben')),
        ],
      );

      final snapshot = await manager.loadSnapshotForUser('alice');
      expect(snapshot, isNotNull);
      expect(snapshot!.user, 'alice');
      expect(snapshot.wordMode, 'read');
      expect(snapshot.selectedCategoryId, 'grp_alltag');
      expect(snapshot.routes, hasLength(3));
      expect(snapshot.routes[0].name, '/learning');
      expect(snapshot.routes[0].arguments, isNull);
      expect(snapshot.routes[1].name, '/category');
      expect(snapshot.routes[1].arguments, 'grp_alltag');
      final collectionArgs = snapshot.routes[2].arguments;
      expect(collectionArgs, isA<CollectionScreenArgs>());
      expect((collectionArgs! as CollectionScreenArgs).collectionId,
          'weitere_verben');
    });

    test('E3: Session-Restore /category → /progress_group mit Kategorie-Id '
        'und activeCourseId', () async {
      final store = <String, Map<String, dynamic>>{};
      final fs = FakeFileService(store: store);
      final manager = SessionManager(fs, GrammarManagerImpl(fs));

      final nav = NavigationState()
        ..setActiveCourse(const LanguageCourse(
          id: 'de_verben_a1',
          languageCode: 'de',
          languageName: 'Deutsch',
          level: 'A1',
          category: 'Verben',
          flagAsset: 'assets/images/flag_germany.png',
        ))
        ..setSelectedCategoryId('erste_verben');

      await manager.save(
        user: 'alice',
        navigationState: nav,
        routes: const [
          SessionRoute(name: '/learning'),
          SessionRoute(name: '/category', arguments: 'erste_verben'),
          SessionRoute(name: '/progress_group', arguments: 'grp_alltag'),
        ],
      );

      final snapshot = await manager.loadSnapshotForUser('alice');
      expect(snapshot, isNotNull);
      expect(snapshot!.activeCourseId, 'de_verben_a1');
      expect(snapshot.selectedCategoryId, 'erste_verben');
      expect(snapshot.routes, hasLength(3));
      expect(snapshot.routes[2].name, '/progress_group');
      expect(snapshot.routes[2].arguments, 'grp_alltag');
    });


    test('GrammarBlock-Argument wird per Id aufgelöst', () async {
      final store = <String, Map<String, dynamic>>{
        // Grammatik liegt seit der Sprachpaket-Auslagerung (Ticket #68) im
        // App-Speicher; Pfad seit Schema 2.0.0 (Ticket #145):
        // grammar/grammar_de/grammar_de_<level>/grammar_<level>_de_<l2>.json.
        GrammarManagerImpl.pathFor('A1', 'en'): {
          'schema_version': '1.0.0',
          'content_version': '1',
          'framework': 'CEFR',
          'levels': ['A1'],
          'blocks': [
            {
              'id': 'b1',
              'level': 'A1',
              'category': 'cat',
              'order': 1,
              'title': {'de': 'Titel', 'en': 'Title'},
              'summary': {'de': 'Zusammenfassung', 'en': 'Summary'},
              'explanation': {'de': 'Erklaerung', 'en': 'Explanation'},
            },
          ],
        },
      };
      final fs = FakeFileService(store: store);
      final manager = SessionManager(fs, GrammarManagerImpl(fs));

      await manager.save(
        user: 'alice',
        navigationState: NavigationState(),
        routes: const [
          SessionRoute(name: '/grammardetail'),
        ],
      );

      // Ohne Argument ist /grammardetail ungültig -> wird verworfen.
      final snapshot = await manager.loadSnapshotForUser('alice');
      expect(snapshot, isNull);

      // Mit gültiger Block-Id (per Hand geschrieben, wie der Observer es tut):
      store[_sessionPath] = {
        'version': 1,
        'user': 'alice',
        'wordMode': 'new',
        'selectedCategoryId': null,
        'routes': [
          {
            'name': '/grammardetail',
            'args': {
              'type': 'grammar_block',
              'id': 'b1',
              'level': 'A1',
              'language': 'en',
            },
          },
        ],
      };
      final restored = await manager.loadSnapshotForUser('alice');
      expect(restored, isNotNull);
      expect(restored!.routes.single.arguments, isA<GrammarBlock>());
      expect((restored.routes.single.arguments! as GrammarBlock).id, 'b1');
    });

    test('#161: grammar_block-Snapshot speichert l1 und nutzt es beim Restore',
        () async {
      Map<String, dynamic> grammarDoc(String l1) => {
            'schema_version': '2.0.0',
            'framework': 'CEFR',
            'levels': ['A1'],
            'direction': {'l1': l1, 'l2': 'de'},
            'blocks': [
              {
                'id': 'b1',
                'level': 'A1',
                'category': 'cat',
                'order': 1,
                'title': {'fr': 'Titel', 'de': 'Titel'},
                'summary': {'fr': 'Zusammenfassung', 'de': 'Zusammenfassung'},
                'explanation': {'fr': 'Erklaerung', 'de': 'Erklaerung'},
              },
            ],
          };
      final store = <String, Map<String, dynamic>>{
        GrammarManagerImpl.pathFor('A1', 'de', nativeLanguage: 'fr'):
            grammarDoc('fr'),
        GrammarManagerImpl.pathFor('A1', 'de'): grammarDoc('de'),
      };
      final fs = FakeFileService(store: store);
      final grammar = GrammarManagerImpl(fs);
      final loaded =
          await grammar.load(level: 'A1', language: 'de', nativeLanguage: 'fr');
      final manager = SessionManager(fs, grammar);
      final nav = NavigationState()
        ..setActiveCourse(const LanguageCourse(
          id: 'de_a1',
          languageCode: 'de',
          languageName: 'Deutsch',
          level: 'A1',
          category: 'Alltag',
          flagAsset: 'assets/images/flag_germany.png',
        ));

      await manager.save(
        user: 'alice',
        navigationState: nav,
        routes: [
          SessionRoute(name: '/grammardetail', arguments: loaded.blocks.single),
        ],
      );

      final raw = store[_sessionPath]!;
      final args = ((raw['routes'] as List).first as Map)['args'] as Map;
      expect(args['l1'], 'fr');
      expect(args['language'], 'de');

      final restored = await manager.loadSnapshotForUser('alice');
      expect(restored, isNotNull);
      expect((restored!.routes.single.arguments! as GrammarBlock).id, 'b1');
    });

    test('#161: Snapshot ohne l1 wird auf de zurückgesetzt', () async {
      final store = <String, Map<String, dynamic>>{
        GrammarManagerImpl.pathFor('A1', 'de'): {
          'schema_version': '2.0.0',
          'framework': 'CEFR',
          'levels': ['A1'],
          'direction': {'l1': 'de', 'l2': 'de'},
          'blocks': [
            {
              'id': 'b1',
              'level': 'A1',
              'category': 'cat',
              'order': 1,
              'title': {'de': 'Titel'},
              'summary': {'de': 'Zusammenfassung'},
              'explanation': {'de': 'Erklaerung'},
            },
          ],
        },
        _sessionPath: {
          'version': 1,
          'user': 'alice',
          'wordMode': 'new',
          'selectedCategoryId': null,
          'routes': [
            {
              'name': '/grammardetail',
              'args': {
                'type': 'grammar_block',
                'id': 'b1',
                'level': 'A1',
                'language': 'de',
              },
            },
          ],
        },
      };
      final fs = FakeFileService(store: store);
      final manager = SessionManager(fs, GrammarManagerImpl(fs));

      final restored = await manager.loadSnapshotForUser('alice');
      expect(restored, isNotNull);
      expect((restored!.routes.single.arguments! as GrammarBlock).id, 'b1');
    });

    test('Alter grammar_block-Snapshot ohne Level/Sprache wird verworfen',
        () async {
      final store = <String, Map<String, dynamic>>{
        GrammarManagerImpl.pathFor('A1', 'en'): {
          'schema_version': '2.0.0',
          'framework': 'CEFR',
          'levels': ['A1'],
          'blocks': [
            {
              'id': 'b1',
              'level': 'A1',
              'category': 'cat',
              'order': 1,
              'title': {'de': 'Titel'},
              'summary': {'de': 'Zusammenfassung'},
              'explanation': {'de': 'Erklaerung'},
            },
          ],
        },
        _sessionPath: {
          'version': 1,
          'user': 'alice',
          'wordMode': 'new',
          'selectedCategoryId': null,
          'routes': [
            {
              'name': '/grammardetail',
              'args': {'type': 'grammar_block', 'id': 'b1'},
            },
          ],
        },
      };
      final fs = FakeFileService(store: store);
      final manager = SessionManager(fs, GrammarManagerImpl(fs));

      expect(await manager.loadSnapshotForUser('alice'), isNull);
    });

    test('unbekannter Block in bekannter Grammatikdatei verwirft die Route',
        () async {
      final store = <String, Map<String, dynamic>>{
        GrammarManagerImpl.pathFor('A1', 'en'): {
          'schema_version': '2.0.0',
          'framework': 'CEFR',
          'levels': ['A1'],
          'blocks': [
            {
              'id': 'b1',
              'level': 'A1',
              'category': 'cat',
              'order': 1,
              'title': {'de': 'Titel'},
              'summary': {'de': 'Zusammenfassung'},
              'explanation': {'de': 'Erklaerung'},
            },
          ],
        },
        _sessionPath: {
          'version': 1,
          'user': 'alice',
          'wordMode': 'new',
          'selectedCategoryId': null,
          'routes': [
            {
              'name': '/grammardetail',
              'args': {
                'type': 'grammar_block',
                'id': 'b1',
                'level': 'A1',
                'language': 'fr',
              },
            },
          ],
        },
      };
      final fs = FakeFileService(store: store);
      final manager = SessionManager(fs, GrammarManagerImpl(fs));

      expect(await manager.loadSnapshotForUser('alice'), isNull);
    });

    test('Unbekannte Block-Id verwirft die Route', () async {
      final store = <String, Map<String, dynamic>>{
        _sessionPath: {
          'version': 1,
          'user': 'alice',
          'wordMode': 'new',
          'selectedCategoryId': null,
          'routes': [
            {
              'name': '/grammardetail',
              'args': {'type': 'grammar_block', 'id': 'gibt_es_nicht'},
            },
          ],
        },
      };
      final fs = FakeFileService(store: store);
      final manager = SessionManager(fs, GrammarManagerImpl(fs));

      final snapshot = await manager.loadSnapshotForUser('alice');
      // Keine gültige Route übrig -> kein Restore.
      expect(snapshot, isNull);
    });

    test('Session eines anderen Benutzers wird verworfen', () async {
      final store = <String, Map<String, dynamic>>{
        _sessionPath: {
          'version': 1,
          'user': 'alice',
          'wordMode': 'new',
          'selectedCategoryId': null,
          'routes': [
            {'name': '/learning'},
          ],
        },
      };
      final fs = FakeFileService(store: store);
      final manager = SessionManager(fs, GrammarManagerImpl(fs));

      final snapshot = await manager.loadSnapshotForUser('bob');
      expect(snapshot, isNull);
      // Fremde Session wurde gelöscht.
      expect(store[_sessionPath], isNull);
    });

    test('Korrupte/fehlende Session liefert null', () async {
      final store = <String, Map<String, dynamic>>{
        _sessionPath: {
          'version': 99,
          'user': 'alice',
          'routes': [
            {'name': '/learning'},
          ],
        },
      };
      final fs = FakeFileService(store: store);
      final manager = SessionManager(fs, GrammarManagerImpl(fs));

      expect(await manager.loadSnapshotForUser('alice'), isNull);

      // Fehlende Datei (leerer Store) -> null.
      final emptyFs = FakeFileService(store: {});
      final emptyManager = SessionManager(emptyFs, GrammarManagerImpl(emptyFs));
      expect(await emptyManager.loadSnapshotForUser('alice'), isNull);
    });

    test('Nicht wiederherstellbare Routen werden verworfen', () async {
      final store = <String, Map<String, dynamic>>{
        _sessionPath: {
          'version': 1,
          'user': 'alice',
          'wordMode': 'new',
          'selectedCategoryId': null,
          'routes': [
            {'name': '/unbekannt'},
            {'name': '/learning'},
          ],
        },
      };
      final fs = FakeFileService(store: store);
      final manager = SessionManager(fs, GrammarManagerImpl(fs));

      final snapshot = await manager.loadSnapshotForUser('alice');
      expect(snapshot, isNotNull);
      expect(snapshot!.routes.single.name, '/learning');
    });

    test('clear entfernt die Session-Datei', () async {
      final store = <String, Map<String, dynamic>>{
        _sessionPath: {'version': 1, 'user': 'alice', 'routes': []},
      };
      final fs = FakeFileService(store: store);
      final manager = SessionManager(fs, GrammarManagerImpl(fs));

      await manager.clear();
      expect(store[_sessionPath], isNull);
    });
  });
}
