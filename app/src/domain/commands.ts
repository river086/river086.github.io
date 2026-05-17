import type { GameState, GameCommand, GameEvent, Loan } from './types';
import { calculateMonthlyPayment, computeNetMonthlySalary, loanPaymentBreakdown } from './finance';
import { getProfession } from './data';
import { randomInt } from './random';
import { drawEventCard } from './events-engine';
import { reduce } from './reducer';

// Utilities + phone + internet + trash + gas + streaming, fixed.
// Profession data only carries food + housing; everything else is constant.
// Source: spec §5.4.
const NON_PROFESSION_FIXED_COSTS = 390 + 20;
const NEGATIVE_CASH_STREAK_LIMIT = 6;

// Command handlers translate intents into event(s). They may return [] to
// reject a command (e.g. insufficient cash). Pure aside from rolling
// randomness — any random outcome is baked into the emitted event so
// replay through the reducer is deterministic.
export function handleCommand(state: GameState, command: GameCommand): GameEvent[] {
  if (state.gameOver) return [];
  const now = Date.now();

  switch (command.type) {
    case 'StartGame': {
      if (state.professionId !== null) return [];
      const profession = getProfession(command.profession);
      if (!profession) return [];

      const [minSalary, maxSalary] = profession.salaryRange;
      const startingSalary = randomInt(minSalary, maxSalary);

      const initialLoans: Loan[] = [];
      if (profession.studentLoan.principal > 0) {
        const { principal, annualRate, termMonths } = profession.studentLoan;
        initialLoans.push({
          id: 'student_loan',
          kind: 'student',
          balance: principal,
          annualRate,
          termMonths,
          monthlyPayment: calculateMonthlyPayment(principal, annualRate, termMonths),
        });
      }

      const fixedCosts = profession.fixedCosts.food + profession.fixedCosts.housing + NON_PROFESSION_FIXED_COSTS;

      return [{
        type: 'GameStarted',
        profession: command.profession,
        startingSalary,
        fixedCosts,
        initialLoans,
        timestamp: now,
      }];
    }

    case 'AdvanceMonth':
      return buildMonthlyCycle(state, now);

    case 'BuyStock': {
      const pricePerShare = 100; // TODO: integrate price feed from stocks.json + month
      const cost = command.shares * pricePerShare;
      if (state.portfolio.cash < cost) return [];
      return [{
        type: 'StockPurchased',
        symbol: command.symbol,
        shares: command.shares,
        pricePerShare,
        timestamp: now,
      }];
    }

    case 'SellStock': {
      const owned = state.portfolio.stocks[command.symbol] ?? 0;
      if (owned < command.shares) return [];
      const pricePerShare = 100; // TODO: integrate price feed
      return [{
        type: 'StockSold',
        symbol: command.symbol,
        shares: command.shares,
        pricePerShare,
        timestamp: now,
      }];
    }

    default: {
      const _exhaustive: never = command;
      return [];
    }
  }
}

// Build the full monthly cycle by emitting events in spec order:
// Salary → FixedCosts → Loans → EventCard → Raise (year-roll) → Tick → GameOver?
// We project state through reduce() as we go so each decision sees the
// up-to-date state without duplicating arithmetic.
function buildMonthlyCycle(state: GameState, now: number): GameEvent[] {
  const events: GameEvent[] = [];
  let projected = state;
  const push = (ev: GameEvent): void => {
    events.push(ev);
    projected = reduce(projected, ev);
  };

  push({
    type: 'SalaryPaid',
    gross: state.grossAnnual / 12,
    net: computeNetMonthlySalary(state.grossAnnual),
    timestamp: now,
  });

  push({ type: 'FixedCostsPaid', amount: state.fixedCosts, timestamp: now });

  for (const loan of state.loans) {
    const { interest, principal } = loanPaymentBreakdown(loan);
    push({
      type: 'LoanPaymentApplied',
      loanId: loan.id,
      interest,
      principal,
      timestamp: now,
    });
    if (loan.balance - principal <= 0.005) {
      push({ type: 'LoanCleared', loanId: loan.id, timestamp: now });
    }
  }

  const card = drawEventCard(projected.eventCooldowns);
  if (card) {
    const lo = card.costRange[0];
    const hi = card.costRange[1];
    const cashImpact = lo === hi ? lo : randomInt(lo, hi);
    const happinessImpact = card.effects.happiness ?? 0;
    push({
      type: 'EventCardDrawn',
      cardId: card.id,
      description: card.description,
      cashImpact,
      happinessImpact,
      cooldown: card.cooldown,
      timestamp: now,
    });
  }

  // Year-end raise: spec §2 — +1 age year and +raise% salary at month 12→1
  if (state.currentMonth === 12 && state.professionId) {
    const profession = getProfession(state.professionId);
    if (profession) {
      const newAnnualSalary = Math.round(state.grossAnnual * (1 + profession.raise));
      push({ type: 'RaiseApplied', newAnnualSalary, timestamp: now });
    }
  }

  push({ type: 'MonthAdvanced', timestamp: now });

  // Failure check uses the streak that MonthAdvanced just updated.
  if (projected.negativeCashStreak >= NEGATIVE_CASH_STREAK_LIMIT) {
    push({
      type: 'GameOver',
      reason: `Bankruptcy: cash below $0 for ${NEGATIVE_CASH_STREAK_LIMIT} consecutive months`,
      timestamp: now,
    });
  }

  return events;
}
