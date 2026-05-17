import type { GameState, GameEvent, LogEntry } from './types';

const RECENT_LOG_SIZE = 12;

export const initialState: GameState = {
  ageYears: 24,
  currentYear: 2000,
  currentMonth: 1,
  professionId: null,
  grossAnnual: 0,
  fixedCosts: 0,
  happiness: 100,
  negativeCashStreak: 0,
  loans: [],
  portfolio: { cash: 500, bank: 0, stocks: {}, bonds: {}, crypto: {} },
  eventCooldowns: {},
  recentLog: [],
  gameOver: false,
};

function pushLog(state: GameState, entry: LogEntry): LogEntry[] {
  const next = [entry, ...state.recentLog];
  return next.length > RECENT_LOG_SIZE ? next.slice(0, RECENT_LOG_SIZE) : next;
}

function fmt$(n: number): string {
  return `$${Math.round(n).toLocaleString()}`;
}

export function reduce(state: GameState, event: GameEvent): GameState {
  switch (event.type) {
    case 'GameStarted':
      return {
        ...state,
        professionId: event.profession,
        grossAnnual: event.startingSalary,
        fixedCosts: event.fixedCosts,
        loans: event.initialLoans,
        recentLog: pushLog(state, {
          timestamp: event.timestamp,
          text: `Career begins at ${fmt$(event.startingSalary)}/yr.`,
          kind: 'info',
        }),
      };

    case 'MonthAdvanced': {
      const rollover = state.currentMonth === 12;
      const nextCooldowns: Record<string, number> = {};
      for (const [id, c] of Object.entries(state.eventCooldowns)) {
        if (c > 1) nextCooldowns[id] = c - 1;
      }
      const cashWentNegative = state.portfolio.cash < 0;
      return {
        ...state,
        currentMonth: rollover ? 1 : state.currentMonth + 1,
        currentYear: rollover ? state.currentYear + 1 : state.currentYear,
        ageYears: rollover ? state.ageYears + 1 : state.ageYears,
        negativeCashStreak: cashWentNegative ? state.negativeCashStreak + 1 : 0,
        eventCooldowns: nextCooldowns,
      };
    }

    case 'SalaryPaid':
      return {
        ...state,
        portfolio: { ...state.portfolio, cash: state.portfolio.cash + event.net },
        recentLog: pushLog(state, {
          timestamp: event.timestamp,
          text: `Salary +${fmt$(event.net)} (gross ${fmt$(event.gross)})`,
          kind: 'income',
        }),
      };

    case 'FixedCostsPaid':
      return {
        ...state,
        portfolio: { ...state.portfolio, cash: state.portfolio.cash - event.amount },
        recentLog: pushLog(state, {
          timestamp: event.timestamp,
          text: `Fixed costs −${fmt$(event.amount)}`,
          kind: 'expense',
        }),
      };

    case 'LoanPaymentApplied':
      return {
        ...state,
        portfolio: {
          ...state.portfolio,
          cash: state.portfolio.cash - (event.interest + event.principal),
        },
        loans: state.loans.map(loan =>
          loan.id === event.loanId
            ? { ...loan, balance: loan.balance - event.principal }
            : loan,
        ),
      };

    case 'LoanCleared':
      return {
        ...state,
        loans: state.loans.filter(loan => loan.id !== event.loanId),
        recentLog: pushLog(state, {
          timestamp: event.timestamp,
          text: `Loan ${event.loanId} paid off!`,
          kind: 'info',
        }),
      };

    case 'EventCardDrawn': {
      const happinessNext = Math.max(0, Math.min(1000, state.happiness + event.happinessImpact));
      return {
        ...state,
        portfolio: { ...state.portfolio, cash: state.portfolio.cash - event.cashImpact },
        happiness: happinessNext,
        eventCooldowns: { ...state.eventCooldowns, [event.cardId]: event.cooldown },
        recentLog: pushLog(state, {
          timestamp: event.timestamp,
          text: `${event.description} (${event.cashImpact >= 0 ? '−' : '+'}${fmt$(Math.abs(event.cashImpact))})`,
          kind: 'event',
        }),
      };
    }

    case 'RaiseApplied':
      return {
        ...state,
        grossAnnual: event.newAnnualSalary,
        recentLog: pushLog(state, {
          timestamp: event.timestamp,
          text: `Annual raise → ${fmt$(event.newAnnualSalary)}/yr`,
          kind: 'income',
        }),
      };

    case 'StockPurchased': {
      const cost = event.shares * event.pricePerShare;
      const owned = state.portfolio.stocks[event.symbol] ?? 0;
      return {
        ...state,
        portfolio: {
          ...state.portfolio,
          cash: state.portfolio.cash - cost,
          stocks: { ...state.portfolio.stocks, [event.symbol]: owned + event.shares },
        },
        recentLog: pushLog(state, {
          timestamp: event.timestamp,
          text: `Bought ${event.shares} ${event.symbol} @ ${fmt$(event.pricePerShare)}`,
          kind: 'expense',
        }),
      };
    }

    case 'StockSold': {
      const proceeds = event.shares * event.pricePerShare;
      const owned = state.portfolio.stocks[event.symbol] ?? 0;
      const remaining = owned - event.shares;
      const nextStocks = { ...state.portfolio.stocks };
      if (remaining > 0) {
        nextStocks[event.symbol] = remaining;
      } else {
        delete nextStocks[event.symbol];
      }
      return {
        ...state,
        portfolio: {
          ...state.portfolio,
          cash: state.portfolio.cash + proceeds,
          stocks: nextStocks,
        },
        recentLog: pushLog(state, {
          timestamp: event.timestamp,
          text: `Sold ${event.shares} ${event.symbol} @ ${fmt$(event.pricePerShare)}`,
          kind: 'income',
        }),
      };
    }

    case 'GameOver':
      return {
        ...state,
        gameOver: { reason: event.reason },
        recentLog: pushLog(state, {
          timestamp: event.timestamp,
          text: `GAME OVER — ${event.reason}`,
          kind: 'gameover',
        }),
      };

    default: {
      const _exhaustive: never = event;
      return state;
    }
  }
}
