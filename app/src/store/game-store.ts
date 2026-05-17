import { createSignal, createMemo, createRoot } from 'solid-js';
import type { GameState, GameCommand, GameEvent } from '../domain/types';
import { reduce, initialState } from '../domain/reducer';
import { handleCommand } from '../domain/commands';
import { appendEvent, clearEvents, loadAllEvents } from './persistence';
import {
  stockPrice, cryptoPrice, carCurrentValue, propertyCurrentValue, monthsBetween,
} from '../domain/pricing';
import {
  setPendingEventCard, setPendingYearReview, pendingEventCard, pendingYearReview,
  setScreen, screen, setMonthProgress, realtimeMode,
} from './ui-store';

const MONTH_DURATION_MS = 60_000;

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
    // Restore screen from the replayed state.
    if (s.professionId) setScreen('game');
  }

  async function resetGame(): Promise<void> {
    await clearEvents();
    setState(initialState);
    setEventCount(0);
    setPendingEventCard(null);
    setPendingYearReview(null);
    setScreen('welcome');
  }

  function dispatch(command: GameCommand): void {
    const current = state();
    const events = handleCommand(current, command);
    if (events.length === 0) return;
    let next = current;
    for (const ev of events) {
      next = reduce(next, ev);
      void appendEvent(ev);
    }
    setState(next);
    setEventCount(c => c + events.length);
    handleSideEffects(events);
  }

  function handleSideEffects(events: GameEvent[]): void {
    // GameStarted -> enter game screen
    if (events.some(e => e.type === 'GameStarted')) {
      setScreen('game');
    }
    // EventCardDrawn -> show modal (queue if year review already pending)
    const card = events.find((e): e is Extract<GameEvent, { type: 'EventCardDrawn' }> => e.type === 'EventCardDrawn');
    if (card) setPendingEventCard(card);
    // YearEnded -> show year review modal
    const yearEvent = events.find((e): e is Extract<GameEvent, { type: 'YearEnded' }> => e.type === 'YearEnded');
    if (yearEvent) setPendingYearReview(yearEvent);
    // GameOver handled via gameState().gameOver in UI; no screen change needed.
  }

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

  const totalLoans = createMemo(() => state().loans.reduce((sum, l) => sum + l.balance, 0));

  const netWorth = createMemo(() => {
    const s = state();
    return s.portfolio.cash + s.portfolio.bank + stockValue() + cryptoValue() + carValue() + propertyValue() - totalLoans();
  });

  const monthlyLoanPayments = createMemo(() => state().loans.reduce((sum, l) => sum + l.monthlyPayment, 0));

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

// Real-time timer: ticks every 250ms, advances month every 60s.
// Pauses automatically when a modal is open (event card or year review)
// or when game is over. Progress accumulates only on unpaused ticks.
let timerHandle: ReturnType<typeof setInterval> | null = null;
let lastTickAt = 0;
let progressMs = 0;

export function startTimer(): void {
  if (timerHandle) return;
  lastTickAt = Date.now();
  progressMs = 0;
  setMonthProgress(0);
  timerHandle = setInterval(tick, 250);
}

export function stopTimer(): void {
  if (timerHandle) {
    clearInterval(timerHandle);
    timerHandle = null;
  }
  progressMs = 0;
  setMonthProgress(0);
}

function tick(): void {
  if (!realtimeMode()) {
    stopTimer();
    return;
  }
  const now = Date.now();
  const dt = lastTickAt ? now - lastTickAt : 0;
  lastTickAt = now;

  const paused = !!pendingEventCard() || !!pendingYearReview() || store.gameState().gameOver || screen() !== 'game';
  if (paused) return;

  progressMs += dt;
  setMonthProgress(Math.min(1, progressMs / MONTH_DURATION_MS));
  if (progressMs >= MONTH_DURATION_MS) {
    store.dispatch({ type: 'AdvanceMonth' });
    progressMs = 0;
    setMonthProgress(0);
  }
}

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
