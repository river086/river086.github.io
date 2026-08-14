import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:simlifegame/domain/data_repository.dart';
import 'package:simlifegame/state/game_notifier.dart';
import 'package:simlifegame/ui/tabs/invest_tab.dart';

import '../factories/fake_event_store.dart';
import '../factories/fake_random_source.dart';

Future<void> _pump(WidgetTester tester) async {
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        eventStoreProvider.overrideWithValue(FakeEventStore()),
        randomSourceProvider.overrideWithValue(FakeRandomSource.constant(0.5)),
      ],
      child: const MaterialApp(home: Scaffold(body: InvestTab())),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    await DataRepository.load();
  });

  testWidgets('crypto section shows the pre-2009 placeholder from year 2000', (tester) async {
    await _pump(tester);
    expect(find.textContaining('Not yet available'), findsOneWidget);
  });

  testWidgets('opens the stock browser modal', (tester) async {
    await _pump(tester);
    await tester.tap(find.text('Browse 50 stocks'));
    await tester.pumpAndSettle();
    expect(find.text('Buy stocks'), findsOneWidget);
  });
}
