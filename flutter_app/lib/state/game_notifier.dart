import 'dart:developer' as developer;

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../domain/commands.dart';
import '../domain/models/game_command.dart';
import '../domain/models/game_state.dart';
import '../domain/random_source.dart';
import '../domain/reducer.dart';
import '../persistence/event_store.dart';
import 'error_notifier.dart';

// Overridden in main() with a real HiveEventStore, and in tests with an
// in-memory FakeEventStore.
final eventStoreProvider = Provider<EventStore>((ref) {
  throw UnimplementedError('eventStoreProvider must be overridden before use');
});

final randomSourceProvider = Provider<RandomSource>((ref) => DefaultRandomSource());

class GameNotifier extends Notifier<GameState> {
  @override
  GameState build() {
    final store = ref.watch(eventStoreProvider);
    return store.loadAll().fold(GameState.initial, reduce);
  }

  // Persists each produced event BEFORE folding it into in-memory state --
  // the reverse of the TS original's "update state, then fire-and-forget
  // persist" -- so a persist failure can never leave in-memory state
  // diverged from what's actually durable. If append() throws, the
  // remaining events in the batch are not applied either, the error is
  // logged, and it's surfaced via errorNotifierProvider.
  Future<void> dispatch(GameCommand command) async {
    final store = ref.read(eventStoreProvider);
    final random = ref.read(randomSourceProvider);
    final events = handleCommand(state, command, random);
    if (events.isEmpty) return;

    var next = state;
    for (final event in events) {
      try {
        await store.append(event);
      } catch (error, stackTrace) {
        developer.log(
          'Failed to persist event ${event.runtimeType}',
          error: error,
          stackTrace: stackTrace,
          name: 'GameNotifier',
        );
        ref.read(errorNotifierProvider.notifier).report(
              'Could not save your progress. Please try again.',
            );
        break;
      }
      next = reduce(next, event);
    }
    state = next;
  }

  Future<void> resetGame() async {
    final store = ref.read(eventStoreProvider);
    try {
      await store.clear();
    } catch (error, stackTrace) {
      developer.log('Failed to clear event store', error: error, stackTrace: stackTrace, name: 'GameNotifier');
      ref.read(errorNotifierProvider.notifier).report('Could not reset your save. Please try again.');
      return;
    }
    state = GameState.initial;
  }
}

final gameNotifierProvider = NotifierProvider<GameNotifier, GameState>(GameNotifier.new);
