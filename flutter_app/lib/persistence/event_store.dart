import '../domain/models/game_event.dart';

// Seam between GameNotifier and whatever actually persists the event log.
// Doesn't exist in the TS original (which imports persistence.ts directly);
// added so tests can use an in-memory FakeEventStore instead of a real Hive
// box.
abstract class EventStore {
  Future<void> append(GameEvent event);
  List<GameEvent> loadAll();
  Future<void> clear();
}
