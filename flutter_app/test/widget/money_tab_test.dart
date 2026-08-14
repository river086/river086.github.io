import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:simlifegame/domain/data_repository.dart';
import 'package:simlifegame/state/game_notifier.dart';
import 'package:simlifegame/ui/tabs/money_tab.dart';

import '../factories/fake_event_store.dart';
import '../factories/fake_random_source.dart';

Future<void> _pump(WidgetTester tester) async {
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        eventStoreProvider.overrideWithValue(FakeEventStore()),
        randomSourceProvider.overrideWithValue(FakeRandomSource.constant(0.5)),
      ],
      child: const MaterialApp(home: Scaffold(body: MoneyTab())),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    await DataRepository.load();
  });

  testWidgets('shows starting cash and no active loans', (tester) async {
    await _pump(tester);
    expect(find.textContaining('\$500'), findsWidgets);
    expect(find.text('No active loans 🎉'), findsOneWidget);
  });

  testWidgets('depositing moves cash into the bank', (tester) async {
    await _pump(tester);
    await tester.tap(find.widgetWithText(FilledButton, 'Deposit'));
    await tester.pumpAndSettle();
    expect(find.textContaining('\$0'), findsWidgets); // cash now 0
  });
}
