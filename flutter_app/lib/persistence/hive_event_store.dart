import 'package:hive_ce/hive.dart';

import '../domain/models/game_event.dart';
import 'event_store.dart';

// Errors from Box.add()/clear() are never swallowed here -- they propagate
// to the caller (GameNotifier.dispatch), which logs them and surfaces them
// via errorNotifierProvider rather than letting in-memory state silently
// diverge from what's actually on disk.
class HiveEventStore implements EventStore {
  HiveEventStore(this._box);

  final Box<GameEvent> _box;

  @override
  Future<void> append(GameEvent event) => _box.add(event);

  @override
  List<GameEvent> loadAll() => _box.values.toList();

  @override
  Future<void> clear() => _box.clear();
}
