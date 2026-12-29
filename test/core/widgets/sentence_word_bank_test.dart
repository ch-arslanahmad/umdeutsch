import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:umdeutsch/core/widgets/exercise_controls.dart';

void main() {
  testWidgets('drag inserts, reorders and returns duplicate words by ID', (
    tester,
  ) async {
    var selected = <String>[];
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: StatefulBuilder(
            builder: (context, setState) => SentenceWordBank(
              items: const [
                WordBankItem(id: 'first', word: 'du'),
                WordBankItem(id: 'verb', word: 'lernst'),
                WordBankItem(id: 'second', word: 'du'),
              ],
              selectedIds: selected,
              onSelectedIdsChanged: (ids) => setState(() => selected = ids),
              label: 'Sentence',
              bankLabel: 'Bank',
              emptyMessage: 'Drop here',
              undoLabel: 'Clear',
            ),
          ),
        ),
      ),
    );

    Future<void> drag(Finder source, Offset target) async {
      final start = tester.getCenter(source);
      await tester.dragFrom(start, target - start);
      await tester.pumpAndSettle();
    }

    await drag(find.text('du').last, tester.getCenter(find.text('Drop here')));
    expect(selected, ['second']);
    await tester.tap(find.text('du').at(1));
    await tester.pumpAndSettle();
    expect(selected, ['second', 'first']);

    final first = find.byKey(const ValueKey('first')).first;
    await drag(
      find.text('lernst'),
      tester.getTopLeft(first) + const Offset(6, 20),
    );
    expect(selected, ['second', 'verb', 'first']);

    final second = find.byKey(const ValueKey('second')).first;
    await drag(first, tester.getTopLeft(second) + const Offset(6, 20));
    expect(selected, ['first', 'second', 'verb']);
    await drag(second, tester.getCenter(find.text('lernst').last));
    expect(selected, ['first', 'verb']);
  });
}
