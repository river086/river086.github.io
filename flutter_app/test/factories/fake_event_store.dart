import 'package:simlifegame/domain/models/game_event.dart';
import 'package:simlifegame/persistence/event_store.dart';

class FakeEventStore implements EventStore {
  final List<GameEvent> _events = [];

  @override
  Future<void> append(GameEvent event) async {
    _events.add(event);
  }

  @override
  List<GameEvent> loadAll() => List.unmodifiable(_events);

  @override
  Future<void> clear() async {
    _events.clear();
  }
}
