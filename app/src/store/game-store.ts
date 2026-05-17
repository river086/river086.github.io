import { createSignal, createMemo } from 'solid-js';
import type { GameState, GameCommand } from '../domain/types';
import { reduce, initialState } from '../domain/reducer';
import { handleCommand } from '../domain/commands';
import { appendEvent } from './persistence';

const [state, setState] = createSignal<GameState>(initialState);

export const gameState = state;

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
