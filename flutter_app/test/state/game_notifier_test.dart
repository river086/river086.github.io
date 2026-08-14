import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:simlifegame/domain/data_repository.dart';
import 'package:simlifegame/state/game_notifier.dart';

import '../factories/fake_event_store.dart';
import '../factories/game_event_factory.dart';

void main() {
  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    await DataRepository.load();
  });

  test('build() with an empty event log yields the initial state', () {
    final container = ProviderContainer(
      overrides: [eventStoreProvider.overrideWithValue(FakeEventStore())],
    );
    addTearDown(container.dispose);

    final state = container.read(gameNotifierProvider);
    expect(state.professionId, isNull);
    expect(state.portfolio.cash, 500);
  });

  test('build() replays a persisted event log through reduce()', () async {
    final store = FakeEventStore();
    await store.append(getMockGameStartedEvent(profession: 'software_dev'));
    await store.append(getMockSalaryPaidEvent(net: 1000));

    final container = ProviderContainer(
      overrides: [eventStoreProvider.overrideWithValue(store)],
    );
    addTearDown(container.dispose);

    final state = container.read(gameNotifierProvider);
    expect(state.professionId, 'software_dev');
    expect(state.portfolio.cash, 500 + 1000);
  });
}
