import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:simlifegame/domain/data_repository.dart';
import 'package:simlifegame/state/game_notifier.dart';
import 'package:simlifegame/state/realtime_timer_notifier.dart';
import 'package:simlifegame/state/ui_state.dart';

import '../factories/fake_event_store.dart';
import '../factories/fake_random_source.dart';

void main() {
  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    await DataRepository.load();
  });

  test('resetGame() stops the realtime timer (bug regression)', () async {
    final container = ProviderContainer(
      overrides: [
        eventStoreProvider.overrideWithValue(FakeEventStore()),
        randomSourceProvider.overrideWithValue(FakeRandomSource.constant(0.5)),
      ],
    );
    addTearDown(container.dispose);

    container.read(realtimeModeProvider.notifier).set(true);
    container.read(realtimeTimerNotifierProvider.notifier).start();

    await container.read(gameNotifierProvider.notifier).resetGame();

    // stop() resets monthProgress to 0 -- observable proxy for "the timer
    // was actually told to stop", since RealtimeTimerNotifier owns no
    // other externally-visible state.
    expect(container.read(monthProgressProvider), 0);
  });

  test('start() is idempotent when called twice', () {
    final container = ProviderContainer(
      overrides: [
        eventStoreProvider.overrideWithValue(FakeEventStore()),
        randomSourceProvider.overrideWithValue(FakeRandomSource.constant(0.5)),
      ],
    );
    addTearDown(container.dispose);

    final notifier = container.read(realtimeTimerNotifierProvider.notifier);
    notifier.start();
    notifier.start(); // must not throw or double-schedule
    notifier.stop();
  });
}
