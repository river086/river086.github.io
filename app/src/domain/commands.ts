import type { GameState, GameCommand, GameEvent } from './types';
import { loanPaymentBreakdown } from './finance';

// Command handlers translate intents into event(s). They may return [] to
// reject a command (e.g. insufficient cash). Pure: no DOM, no side effects.
export function handleCommand(state: GameState, command: GameCommand): GameEvent[] {
  const now = Date.now();

  switch (command.type) {
    case 'StartGame':
      if (state.professionId !== null) return [];
      return [{
        type: 'GameStarted',
        profession: command.profession,
        startingSalary: 60000, // TODO: lookup from profession catalog
        timestamp: now,
      }];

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
      const pricePerShare = 100; // TODO: integrate price feed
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
