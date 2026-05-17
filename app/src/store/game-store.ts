import { createSignal, createMemo } from 'solid-js';
import type { GameState, GameCommand } from '../domain/types';
import { reduce, initialState } from '../domain/reducer';
import { handleCommand } from '../domain/commands';
import { appendEvent, clearEvents, loadAllEvents } from './persistence';
import {
  stockPrice, cryptoPrice, carCurrentValue, propertyCurrentValue, monthsBetween,
} from '../domain/pricing';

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
    void appendEvent(ev);
  }
  setState(next);
  setEventCount(c => c + events.length);
}

// Derived selectors — each only re-runs when its inputs change.

export const stockValue = createMemo(() => {
  const s = state();
  let v = 0;
  for (const [symbol, shares] of Object.entries(s.portfolio.stocks)) {
    v += shares * stockPrice(symbol, s.currentYear, s.currentMonth);
  }
  return v;
});

export const cryptoValue = createMemo(() => {
  const s = state();
  let v = 0;
  for (const [symbol, units] of Object.entries(s.portfolio.crypto)) {
    v += units * cryptoPrice(symbol, s.currentYear, s.currentMonth);
  }
  return v;
});

export const carValue = createMemo(() => {
  const s = state();
  return s.cars.reduce((sum, c) => {
    const months = monthsBetween(c.purchasedAt.year, c.purchasedAt.month, s.currentYear, s.currentMonth);
    return sum + carCurrentValue(c.purchasePrice, months);
  }, 0);
});

export const propertyValue = createMemo(() => {
  const s = state();
  return s.properties.reduce((sum, p) => {
    const months = monthsBetween(p.purchasedAt.year, p.purchasedAt.month, s.currentYear, s.currentMonth);
    return sum + propertyCurrentValue(p.purchasePrice, months);
  }, 0);
});

export const totalLoans = createMemo(() => {
  return state().loans.reduce((sum, l) => sum + l.balance, 0);
});

export const netWorth = createMemo(() => {
  const s = state();
  return s.portfolio.cash + s.portfolio.bank + stockValue() + cryptoValue() + carValue() + propertyValue() - totalLoans();
});

export const monthlyLoanPayments = createMemo(() => {
  return state().loans.reduce((sum, l) => sum + l.monthlyPayment, 0);
});
