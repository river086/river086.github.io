import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:simlifegame/domain/data_repository.dart';
import 'package:simlifegame/state/game_notifier.dart';
import 'package:simlifegame/ui/tabs/stats_tab.dart';

import '../factories/fake_event_store.dart';
import '../factories/fake_random_source.dart';
import '../factories/game_event_factory.dart';

void main() {
  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    await DataRepository.load();
  });

  testWidgets('PSP panel is hidden for a non-PSP profession', (tester) async {
    final store = FakeEventStore();
    await store.append(getMockGameStartedEvent(profession: 'software_dev'));
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          eventStoreProvider.overrideWithValue(store),
          randomSourceProvider.overrideWithValue(FakeRandomSource.constant(0.5)),
        ],
        child: const MaterialApp(home: Scaffold(body: StatsTab())),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.textContaining('Personal Software Process'), findsNothing);
  });

  testWidgets('PSP panel appears for a PSP profession and Cancel does nothing (bug regression)', (tester) async {
    final store = FakeEventStore();
    await store.append(getMockGameStartedEvent(profession: 'software_developer_psp'));
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          eventStoreProvider.overrideWithValue(store),
          randomSourceProvider.overrideWithValue(FakeRandomSource.constant(0.5)),
        ],
        child: const MaterialApp(home: Scaffold(body: StatsTab())),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.textContaining('Personal Software Process'), findsOneWidget);
    expect(find.text('Hours logged'), findsOneWidget);
    expect(find.text('0'), findsOneWidget); // no hours logged yet

    await tester.ensureVisible(find.text('Record time'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Record time'));
    await tester.pumpAndSettle();
    expect(find.text('Record PSP time'), findsOneWidget);

    // Cancelling must not dispatch PspRecordTime with any fallback value.
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect(find.text('0'), findsOneWidget); // still no hours logged
  });
}
