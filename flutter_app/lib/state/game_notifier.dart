import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../domain/models/game_state.dart';
import '../domain/reducer.dart';
import '../persistence/event_store.dart';

// Overridden in main() with a real HiveEventStore, and in tests with an
// in-memory FakeEventStore.
final eventStoreProvider = Provider<EventStore>((ref) {
  throw UnimplementedError('eventStoreProvider must be overridden before use');
});

class GameNotifier extends Notifier<GameState> {
  @override
  GameState build() {
    final store = ref.watch(eventStoreProvider);
    return store.loadAll().fold(GameState.initial, reduce);
  }
}

final gameNotifierProvider = NotifierProvider<GameNotifier, GameState>(GameNotifier.new);
