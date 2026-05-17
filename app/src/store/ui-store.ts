import { createSignal, createRoot } from 'solid-js';
import type { GameEvent } from '../domain/types';

export type Screen = 'welcome' | 'profession' | 'game';
export type Tab = 'home' | 'money' | 'invest' | 'assets' | 'stats';

type EventCardEv = Extract<GameEvent, { type: 'EventCardDrawn' }>;
type YearEndedEv = Extract<GameEvent, { type: 'YearEnded' }>;

const ui = createRoot(() => {
  const [screen, setScreen] = createSignal<Screen>('welcome');
  const [tab, setTab] = createSignal<Tab>('home');
  const [pendingEventCard, setPendingEventCard] = createSignal<EventCardEv | null>(null);
  const [pendingYearReview, setPendingYearReview] = createSignal<YearEndedEv | null>(null);
  const [realtimeMode, setRealtimeMode] = createSignal(false);
  const [monthProgress, setMonthProgress] = createSignal(0); // 0..1

  return {
    screen, setScreen,
    tab, setTab,
    pendingEventCard, setPendingEventCard,
    pendingYearReview, setPendingYearReview,
    realtimeMode, setRealtimeMode,
    monthProgress, setMonthProgress,
  };
});

export const {
  screen, setScreen,
  tab, setTab,
  pendingEventCard, setPendingEventCard,
  pendingYearReview, setPendingYearReview,
  realtimeMode, setRealtimeMode,
  monthProgress, setMonthProgress,
} = ui;

export function dismissEventCard(): void {
  setPendingEventCard(null);
}

export function dismissYearReview(): void {
  setPendingYearReview(null);
}
