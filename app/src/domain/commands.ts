import type { GameState, GameCommand, GameEvent, Loan } from './types';
import { calculateMonthlyPayment, loanPaymentBreakdown } from './finance';
import { getProfession } from './data';
import { randomInt } from './random';

// Utilities + phone + internet + trash + gas + streaming, fixed.
// Profession data only carries food + housing; everything else is constant.
// Source: spec §5.4.
const NON_PROFESSION_FIXED_COSTS = 390 + 20;

// Command handlers translate intents into event(s). They may return [] to
// reject a command (e.g. insufficient cash). Pure aside from rolling
// randomness — but any random outcome is baked into the emitted event so
// replay through the reducer is deterministic.
export function handleCommand(state: GameState, command: GameCommand): GameEvent[] {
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

    case 'AdvanceMonth': {
      const events: GameEvent[] = [{ type: 'MonthAdvanced', timestamp: now }];
      for (const loan of state.loans) {
        const { interest, principal } = loanPaymentBreakdown(loan);
        events.push({
          type: 'LoanPaymentApplied',
          loanId: loan.id,
          interest,
          principal,
          timestamp: now,
        });
        if (loan.balance - principal <= 0.005) {
          events.push({ type: 'LoanCleared', loanId: loan.id, timestamp: now });
        }
      }
      return events;
    }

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
