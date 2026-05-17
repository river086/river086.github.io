import { createSignal, createMemo } from 'solid-js';
import type { GameState, GameCommand } from '../domain/types';
import { reduce, initialState } from '../domain/reducer';
import { handleCommand } from '../domain/commands';
import { appendEvent, clearEvents, loadAllEvents } from './persistence';

const [state, setState] = createSignal<GameState>(initialState);
const [eventCount, setEventCount] = createSignal(0);

export const gameState = state;
export const totalEvents = eventCount;

let initialized = false;

// Rebuild state by replaying the event log. This is the core payoff of
// event sourcing: save = persist the log, load = replay through reducer.
// Idempotent — safe to call once at boot.
export async function initStore(): Promise<void> {
  if (initialized) return;
  initialized = true;
  const events = await loadAllEvents();
  if (events.length === 0) return;
  let s = initialState;
  for (const ev of events) {
    s = reduce(s, ev);
  }
  setState(s);
  setEventCount(events.length);
}

export async function resetGame(): Promise<void> {
  await clearEvents();
  setState(initialState);
  setEventCount(0);
}

export function dispatch(command: GameCommand): void {
  const current = state();
  const events = handleCommand(current, command);
  if (events.length === 0) return; // command rejected by handler
  let next = current;
  for (const ev of events) {
    next = reduce(next, ev);
    void appendEvent(ev); // fire-and-forget; persistence must not block UI
  }
  setState(next);
  setEventCount(c => c + events.length);
}

// Derived selectors. Each only re-runs when its inputs change.
// This is where fine-grained reactivity pays off: a status panel
// watching netWorth never re-renders when an unrelated field changes.

export const netWorth = createMemo(() => {
  const s = state();
  const stockValue = 0; // TODO: integrate price feed
  return s.portfolio.cash + s.portfolio.bank + stockValue -
    s.loans.reduce((sum, l) => sum + l.balance, 0);
});

export const monthlyLoanPayments = createMemo(() => {
  return state().loans.reduce((sum, l) => sum + l.monthlyPayment, 0);
});
