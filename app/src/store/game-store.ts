import { createSignal, createMemo, createRoot } from 'solid-js';
import type { GameState, GameCommand } from '../domain/types';
import { reduce, initialState } from '../domain/reducer';
import { handleCommand } from '../domain/commands';
import { appendEvent, clearEvents, loadAllEvents } from './persistence';
import {
  stockPrice, cryptoPrice, carCurrentValue, propertyCurrentValue, monthsBetween,
} from '../domain/pricing';

// All module-level reactivity lives inside createRoot so HMR re-evaluation
// can dispose the previous computations cleanly. Without the root, Solid
// warns: "computations created outside a createRoot or render will never
// be disposed" — leaks accumulate across hot reloads in dev.
const store = createRoot(() => {
  const [state, setState] = createSignal<GameState>(initialState);
  const [eventCount, setEventCount] = createSignal(0);

  let initialized = false;

  async function initStore(): Promise<void> {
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

  async function resetGame(): Promise<void> {
    await clearEvents();
    setState(initialState);
    setEventCount(0);
  }

  function dispatch(command: GameCommand): void {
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

  const stockValue = createMemo(() => {
    const s = state();
    let v = 0;
    for (const [symbol, shares] of Object.entries(s.portfolio.stocks)) {
      v += shares * stockPrice(symbol, s.currentYear, s.currentMonth);
    }
    return v;
  });

  const cryptoValue = createMemo(() => {
    const s = state();
    let v = 0;
    for (const [symbol, units] of Object.entries(s.portfolio.crypto)) {
      v += units * cryptoPrice(symbol, s.currentYear, s.currentMonth);
    }
    return v;
  });

  const carValue = createMemo(() => {
    const s = state();
    return s.cars.reduce((sum, c) => {
      const months = monthsBetween(c.purchasedAt.year, c.purchasedAt.month, s.currentYear, s.currentMonth);
      return sum + carCurrentValue(c.purchasePrice, months);
    }, 0);
  });

  const propertyValue = createMemo(() => {
    const s = state();
    return s.properties.reduce((sum, p) => {
      const months = monthsBetween(p.purchasedAt.year, p.purchasedAt.month, s.currentYear, s.currentMonth);
      return sum + propertyCurrentValue(p.purchasePrice, months);
    }, 0);
  });

  const totalLoans = createMemo(() => {
    return state().loans.reduce((sum, l) => sum + l.balance, 0);
  });

  const netWorth = createMemo(() => {
    const s = state();
    return s.portfolio.cash + s.portfolio.bank + stockValue() + cryptoValue() + carValue() + propertyValue() - totalLoans();
  });

  const monthlyLoanPayments = createMemo(() => {
    return state().loans.reduce((sum, l) => sum + l.monthlyPayment, 0);
  });

  return {
    gameState: state,
    totalEvents: eventCount,
    initStore,
    resetGame,
    dispatch,
    stockValue,
    cryptoValue,
    carValue,
    propertyValue,
    totalLoans,
    netWorth,
    monthlyLoanPayments,
  };
});

export const {
  gameState,
  totalEvents,
  initStore,
  resetGame,
  dispatch,
  stockValue,
  cryptoValue,
  carValue,
  propertyValue,
  totalLoans,
  netWorth,
  monthlyLoanPayments,
} = store;
