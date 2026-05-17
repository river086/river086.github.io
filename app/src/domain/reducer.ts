import type { GameState, GameEvent } from './types';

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
  gameOver: false,
};

export function reduce(state: GameState, event: GameEvent): GameState {
  switch (event.type) {
    case 'GameStarted':
      return {
        ...state,
        professionId: event.profession,
        grossAnnual: event.startingSalary,
        fixedCosts: event.fixedCosts,
        loans: event.initialLoans,
      };

    case 'MonthAdvanced': {
      const rollover = state.currentMonth === 12;
      return {
        ...state,
        currentMonth: rollover ? 1 : state.currentMonth + 1,
        currentYear: rollover ? state.currentYear + 1 : state.currentYear,
        ageYears: rollover ? state.ageYears + 1 : state.ageYears,
      };
    }

    case 'SalaryPaid':
      return {
        ...state,
        portfolio: { ...state.portfolio, cash: state.portfolio.cash + event.net },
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
      return { ...state, loans: state.loans.filter(loan => loan.id !== event.loanId) };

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
      };
    }

    case 'GameOver':
      return { ...state, gameOver: { reason: event.reason } };

    default: {
      // Exhaustiveness check: a new event type without a case here
      // is a compile error, not a silent fall-through.
      const _exhaustive: never = event;
      return state;
    }
  }
}
