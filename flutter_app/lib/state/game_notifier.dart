import 'dart:developer' as developer;

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../domain/commands.dart';
import '../domain/models/game_command.dart';
import '../domain/models/game_event.dart';
import '../domain/models/game_state.dart';
import '../domain/random_source.dart';
import '../domain/reducer.dart';
import '../persistence/event_store.dart';
import 'error_notifier.dart';
import 'realtime_timer_notifier.dart';
import 'ui_state.dart';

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
    _applySideEffects(events);
  }

  // Mirrors game-store.ts's handleSideEffects: screen/modal transitions
  // driven by which events a command produced.
  void _applySideEffects(List<GameEvent> events) {
    if (events.any((e) => e is GameStarted)) {
      ref.read(screenProvider.notifier).set(Screen.game);
    }
    for (final event in events) {
      if (event is EventCardDrawn) {
        ref.read(modalQueueProvider.notifier).enqueue(PendingEventCardModal(event));
      }
      if (event is YearEnded) {
        ref.read(modalQueueProvider.notifier).enqueue(PendingYearReviewModal(event));
      }
    }
    if (events.any((e) => e is GameOver)) {
      ref.read(realtimeTimerNotifierProvider.notifier).stop();
    }
  }

  Future<void> resetGame() async {
    final store = ref.read(eventStoreProvider);
    // Explicit stop() before anything else -- structural fix for the timer
    // otherwise continuing to fire after "Play Again" resets game state out
    // from under it.
    ref.read(realtimeTimerNotifierProvider.notifier).stop();
    try {
      await store.clear();
    } catch (error, stackTrace) {
      developer.log('Failed to clear event store', error: error, stackTrace: stackTrace, name: 'GameNotifier');
      ref.read(errorNotifierProvider.notifier).report('Could not reset your save. Please try again.');
      return;
    }
    state = GameState.initial;
    ref.read(modalQueueProvider.notifier).clear();
    ref.read(screenProvider.notifier).set(Screen.welcome);
  }
}

final gameNotifierProvider = NotifierProvider<GameNotifier, GameState>(GameNotifier.new);

// A save with a profession already chosen is always effectively on the
// game screen, regardless of screenProvider's raw value -- this mirrors
// the TS original's initStore() calling setScreen('game') on replay,
// without mutating another provider's state from inside build().
final effectiveScreenProvider = Provider<Screen>((ref) {
  final gameState = ref.watch(gameNotifierProvider);
  if (gameState.professionId != null) return Screen.game;
  return ref.watch(screenProvider);
});
