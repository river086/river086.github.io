import type { EventCard } from './types';
import { events } from './data';

// Draw one event card respecting per-card cooldowns. Returns null if
// the weighted roll lands on `no_event` (or nothing is eligible).
// Cooldowns are passed in, not mutated — the resulting cooldown set
// is encoded in the EventCardDrawn event itself.
export function drawEventCard(
  cooldowns: Record<string, number>,
  random: () => number = Math.random,
): EventCard | null {
  const eligible = events.filter(e => (cooldowns[e.id] ?? 0) <= 0);
  if (eligible.length === 0) return null;

  const totalWeight = eligible.reduce((sum, e) => sum + e.weight, 0);
  let r = random() * totalWeight;
  for (const card of eligible) {
    r -= card.weight;
    if (r <= 0) return card.id === 'no_event' ? null : card;
  }
  return null;
}
