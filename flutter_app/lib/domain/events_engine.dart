import 'data_repository.dart';
import 'models/data_tables.dart';
import 'random_source.dart';

// Draws one event card respecting per-card cooldowns. Returns null if the
// weighted roll lands on `no_event` (or nothing is eligible). Cooldowns are
// read-only here -- the resulting cooldown set is encoded in the
// EventCardDrawn event itself.
EventCard? drawEventCard(Map<String, int> cooldowns, RandomSource random) {
  final eligible = DataRepository.events.where((e) => (cooldowns[e.id] ?? 0) <= 0).toList();
  if (eligible.isEmpty) return null;

  final totalWeight = eligible.fold<double>(0, (sum, e) => sum + e.weight);
  var r = random.nextDouble() * totalWeight;
  for (final card in eligible) {
    r -= card.weight;
    if (r <= 0) return card.id == 'no_event' ? null : card;
  }
  return null;
}
