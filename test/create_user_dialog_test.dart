import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:learn_a_language/dialogs/create_user_dialog.dart';

/// Ticket #138: Der Anlege-Dialog presste alle Muttersprachen in eine einzige
/// `Row` mit `Expanded` – bei acht Kandidaten blieb pro Chip fast keine Breite,
/// die Labels waren dadurch unsichtbar („acht leere Felder").
void main() {
  const codes = ['de', 'en', 'es', 'fr', 'it', 'pt', 'ru', 'el'];
  const labels = [
    'Deutsch',
    'Englisch',
    'Spanisch',
    'Französisch',
    'Italienisch',
    'Portugiesisch',
    'Russisch',
    'Griechisch',
  ];

  Future<void> pumpDialog(WidgetTester tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) => Scaffold(
            body: Center(
              child: ElevatedButton(
                onPressed: () => showCreateUserDialog(
                  context,
                  'Registrierung',
                  'Bitte Namen eingeben',
                  'Muttersprache',
                  codes,
                  labels,
                  'Bestätigen',
                  'Abbrechen',
                ),
                child: const Text('open'),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
  }

  ChoiceChip chipFor(WidgetTester tester, String label) =>
      tester.widget<ChoiceChip>(
        find.ancestor(
          of: find.text(label),
          matching: find.byType(ChoiceChip),
        ),
      );

  testWidgets('alle acht Muttersprachen sind lesbar sichtbar', (tester) async {
    await pumpDialog(tester);

    for (final label in labels) {
      expect(find.text(label), findsOneWidget, reason: 'Label "$label" fehlt');
    }

    // Der längste Name muss eine echte Textbreite haben; in der alten
    // Row+Expanded-Variante wurde er auf wenige Pixel gequetscht.
    final longLabelSize = tester.getSize(find.text('Portugiesisch'));
    expect(longLabelSize.width, greaterThan(30),
        reason: 'Label "Portugiesisch" ist zu schmal (wird abgeschnitten)');

    // Bei acht Chips muss umgebrochen werden – die alte Variante hatte alle
    // Chips in genau einer Zeile (identische Oberkante).
    final tops = <double>{
      for (final label in labels)
        tester
            .getRect(find.ancestor(
              of: find.text(label),
              matching: find.byType(ChoiceChip),
            ))
            .top,
    };
    expect(tops.length, greaterThanOrEqualTo(2),
        reason: 'Chips müssen umbrechen (Wrap) statt in einer Zeile zu kleben');

    expect(tester.takeException(), isNull);
  });

  testWidgets('erste Sprache ist vorausgewählt, Auswahl ist umschaltbar',
      (tester) async {
    await pumpDialog(tester);

    expect(chipFor(tester, 'Deutsch').selected, isTrue);
    expect(chipFor(tester, 'Englisch').selected, isFalse);

    await tester.tap(find.text('Englisch'));
    await tester.pumpAndSettle();

    expect(chipFor(tester, 'Englisch').selected, isTrue);
    expect(chipFor(tester, 'Deutsch').selected, isFalse);
  });
}
