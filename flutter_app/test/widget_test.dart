import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:simlifegame/state/game_notifier.dart';
import 'package:simlifegame/ui/app.dart';

import 'factories/fake_event_store.dart';
import 'factories/fake_random_source.dart';

void main() {
  testWidgets('SimLifeApp boots to the Welcome screen', (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          eventStoreProvider.overrideWithValue(FakeEventStore()),
          randomSourceProvider.overrideWithValue(FakeRandomSource.constant(0.5)),
        ],
        child: const SimLifeApp(),
      ),
    );

    expect(find.text('Vegas-Life'), findsWidgets);
    expect(find.text('Start New Game'), findsOneWidget);
  });
}
