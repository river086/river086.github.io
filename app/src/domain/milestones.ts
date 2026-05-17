import type { GameState } from './types';

export interface MilestoneDef {
  id: string;
  emoji: string;
  label: string;
  test: (state: GameState, netWorth: number) => boolean;
}

// Ordered roughly by when they typically unlock. Checked at year-end.
export const MILESTONES: MilestoneDef[] = [
  { id: 'first_car', emoji: '🚗', label: 'Bought your first car', test: s => s.cars.length >= 1 },
  { id: 'first_10k', emoji: '💰', label: 'First $10K net worth', test: (_, nw) => nw >= 10_000 },
  { id: 'first_25k', emoji: '💵', label: '$25K net worth', test: (_, nw) => nw >= 25_000 },
  { id: 'paid_student_loan', emoji: '🎓', label: 'Paid off student loan', test: s => !s.loans.some(l => l.kind === 'student') && s.currentYear >= 2001 },
  { id: 'first_property', emoji: '🏠', label: 'Bought your first home', test: s => s.properties.length >= 1 },
  { id: 'first_100k', emoji: '🏆', label: 'First $100K net worth', test: (_, nw) => nw >= 100_000 },
  { id: 'first_stock', emoji: '📈', label: 'First stock purchase', test: s => Object.keys(s.portfolio.stocks).length >= 1 },
  { id: 'first_crypto', emoji: '🪙', label: 'First crypto purchase', test: s => Object.keys(s.portfolio.crypto).length >= 1 },
  { id: 'bank_5k', emoji: '🏦', label: '$5K in the bank', test: s => s.portfolio.bank >= 5_000 },
  { id: 'happiness_500', emoji: '😊', label: 'Happiness hit 500', test: s => s.happiness >= 500 },
  { id: 'half_million', emoji: '💎', label: 'Half-millionaire', test: (_, nw) => nw >= 500_000 },
  { id: 'millionaire', emoji: '👑', label: 'Millionaire!', test: (_, nw) => nw >= 1_000_000 },
];

export function checkNewAchievements(
  state: GameState,
  netWorth: number,
  alreadyAchieved: string[],
): string[] {
  const earned: string[] = [];
  for (const m of MILESTONES) {
    if (alreadyAchieved.includes(m.id)) continue;
    if (m.test(state, netWorth)) earned.push(m.id);
  }
  return earned;
}

export function milestoneById(id: string): MilestoneDef | undefined {
  return MILESTONES.find(m => m.id === id);
}
