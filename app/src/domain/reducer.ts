import type { GameState, GameEvent, LogEntry, PspSystem } from './types';
import { getProfession } from './data';

const INITIAL_PSP: PspSystem = {
  totalProjects: 0,
  completedProjects: 0,
  totalTasks: 0,
  completedTasks: 0,
  totalHoursTracked: 0,
  productivityScore: 50,
  qualityScore: 50,
  defectRate: 15.0,
  consultingIncome: 0,
  monthsSinceLastConsult: 99,
};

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
  cars: [],
  properties: [],
  portfolio: { cash: 500, bank: 0, stocks: {}, bonds: {}, crypto: {} },
  pspSystem: null,
  eventCooldowns: {},
  recentLog: [],
  yearHistory: [],
  achievements: [],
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
    case 'GameStarted': {
      const profession = getProfession(event.profession);
      const usesPsp = profession?.usesPsp === true;
      return {
        ...state,
        professionId: event.profession,
        grossAnnual: event.startingSalary,
        fixedCosts: event.fixedCosts,
        loans: event.initialLoans,
        pspSystem: usesPsp ? { ...INITIAL_PSP } : null,
        recentLog: pushLog(state, {
          timestamp: event.timestamp,
          text: `Career begins at ${fmt$(event.startingSalary)}/yr.${usesPsp ? ' PSP enabled.' : ''}`,
          kind: 'info',
        }),
      };
    }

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
        pspSystem: state.pspSystem
          ? { ...state.pspSystem, monthsSinceLastConsult: state.pspSystem.monthsSinceLastConsult + 1 }
          : null,
      };
    }

    case 'SalaryPaid':
      return {
        ...state,
        portfolio: { ...state.portfolio, cash: state.portfolio.cash + event.net },
        recentLog: pushLog(state, { timestamp: event.timestamp, text: `Salary +${fmt$(event.net)} (gross ${fmt$(event.gross)})`, kind: 'income' }),
      };

    case 'FixedCostsPaid':
      return {
        ...state,
        portfolio: { ...state.portfolio, cash: state.portfolio.cash - event.amount },
        recentLog: pushLog(state, { timestamp: event.timestamp, text: `Fixed costs −${fmt$(event.amount)}`, kind: 'expense' }),
      };

    case 'LoanPaymentApplied':
      return {
        ...state,
        portfolio: { ...state.portfolio, cash: state.portfolio.cash - (event.interest + event.principal) },
        loans: state.loans.map(loan =>
          loan.id === event.loanId ? { ...loan, balance: loan.balance - event.principal } : loan,
        ),
      };

    case 'LoanCleared':
      return {
        ...state,
        loans: state.loans.filter(loan => loan.id !== event.loanId),
        recentLog: pushLog(state, { timestamp: event.timestamp, text: `Loan ${event.loanId} paid off!`, kind: 'info' }),
      };

    case 'LoanExtraPaymentApplied':
      return {
        ...state,
        portfolio: { ...state.portfolio, cash: state.portfolio.cash - event.principal },
        loans: state.loans.map(loan =>
          loan.id === event.loanId ? { ...loan, balance: loan.balance - event.principal } : loan,
        ),
        recentLog: pushLog(state, { timestamp: event.timestamp, text: `Extra payment to ${event.loanId}: −${fmt$(event.principal)}`, kind: 'expense' }),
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
        recentLog: pushLog(state, { timestamp: event.timestamp, text: `Annual raise → ${fmt$(event.newAnnualSalary)}/yr`, kind: 'income' }),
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
        recentLog: pushLog(state, { timestamp: event.timestamp, text: `Bought ${event.shares} ${event.symbol} @ ${fmt$(event.pricePerShare)}`, kind: 'expense' }),
      };
    }

    case 'StockSold': {
      const proceeds = event.shares * event.pricePerShare;
      const owned = state.portfolio.stocks[event.symbol] ?? 0;
      const remaining = owned - event.shares;
      const nextStocks = { ...state.portfolio.stocks };
      if (remaining > 0) nextStocks[event.symbol] = remaining; else delete nextStocks[event.symbol];
      return {
        ...state,
        portfolio: { ...state.portfolio, cash: state.portfolio.cash + proceeds, stocks: nextStocks },
        recentLog: pushLog(state, { timestamp: event.timestamp, text: `Sold ${event.shares} ${event.symbol} @ ${fmt$(event.pricePerShare)}`, kind: 'income' }),
      };
    }

    case 'CryptoPurchased': {
      const cost = event.units * event.pricePerUnit + event.fee;
      const owned = state.portfolio.crypto[event.symbol] ?? 0;
      return {
        ...state,
        portfolio: {
          ...state.portfolio,
          cash: state.portfolio.cash - cost,
          crypto: { ...state.portfolio.crypto, [event.symbol]: owned + event.units },
        },
        recentLog: pushLog(state, { timestamp: event.timestamp, text: `Bought ${event.units} ${event.symbol} @ ${fmt$(event.pricePerUnit)} (fee ${fmt$(event.fee)})`, kind: 'expense' }),
      };
    }

    case 'CryptoSold': {
      const proceeds = event.units * event.pricePerUnit - event.fee;
      const owned = state.portfolio.crypto[event.symbol] ?? 0;
      const remaining = owned - event.units;
      const nextCrypto = { ...state.portfolio.crypto };
      if (remaining > 0) nextCrypto[event.symbol] = remaining; else delete nextCrypto[event.symbol];
      return {
        ...state,
        portfolio: { ...state.portfolio, cash: state.portfolio.cash + proceeds, crypto: nextCrypto },
        recentLog: pushLog(state, { timestamp: event.timestamp, text: `Sold ${event.units} ${event.symbol} @ ${fmt$(event.pricePerUnit)}`, kind: 'income' }),
      };
    }

    case 'BankDeposited':
      return {
        ...state,
        portfolio: { ...state.portfolio, cash: state.portfolio.cash - event.amount, bank: state.portfolio.bank + event.amount },
        recentLog: pushLog(state, { timestamp: event.timestamp, text: `Deposited ${fmt$(event.amount)} to bank`, kind: 'info' }),
      };

    case 'BankWithdrawn':
      return {
        ...state,
        portfolio: { ...state.portfolio, cash: state.portfolio.cash + event.amount, bank: state.portfolio.bank - event.amount },
        recentLog: pushLog(state, { timestamp: event.timestamp, text: `Withdrew ${fmt$(event.amount)} from bank`, kind: 'info' }),
      };

    case 'CarPurchased': {
      const loans = event.loan ? [...state.loans, event.loan] : state.loans;
      const cash = event.loan ? state.portfolio.cash - (event.price - event.loan.balance) : state.portfolio.cash - event.price;
      const holding = {
        id: event.carId,
        catalogId: event.catalogId,
        purchasePrice: event.price,
        purchasedAt: { year: state.currentYear, month: state.currentMonth },
        ...(event.loan ? { loanId: event.loan.id } : {}),
      };
      return {
        ...state,
        loans,
        cars: [...state.cars, holding],
        portfolio: { ...state.portfolio, cash },
        recentLog: pushLog(state, { timestamp: event.timestamp, text: `Bought ${event.catalogId}${event.loan ? ' (financed)' : ''}`, kind: 'expense' }),
      };
    }

    case 'CarSold': {
      const car = state.cars.find(c => c.id === event.carId);
      let cash = state.portfolio.cash + event.salePrice;
      let loans = state.loans;
      if (car?.loanId) {
        const loan = state.loans.find(l => l.id === car.loanId);
        if (loan) {
          cash -= loan.balance; // pay off remaining loan from sale proceeds
          loans = state.loans.filter(l => l.id !== car.loanId);
        }
      }
      return {
        ...state,
        cars: state.cars.filter(c => c.id !== event.carId),
        loans,
        portfolio: { ...state.portfolio, cash },
        recentLog: pushLog(state, { timestamp: event.timestamp, text: `Sold car for ${fmt$(event.salePrice)}`, kind: 'income' }),
      };
    }

    case 'CarMaintenancePaid':
      return {
        ...state,
        portfolio: { ...state.portfolio, cash: state.portfolio.cash - event.amount },
      };

    case 'PropertyPurchased': {
      const loans = event.loan ? [...state.loans, event.loan] : state.loans;
      const cash = event.loan ? state.portfolio.cash - (event.price - event.loan.balance) : state.portfolio.cash - event.price;
      const holding = {
        id: event.propertyId,
        type: event.propertyType,
        purchasePrice: event.price,
        purchasedAt: { year: state.currentYear, month: state.currentMonth },
        ...(event.loan ? { loanId: event.loan.id } : {}),
      };
      return {
        ...state,
        loans,
        properties: [...state.properties, holding],
        portfolio: { ...state.portfolio, cash },
        recentLog: pushLog(state, { timestamp: event.timestamp, text: `Bought ${event.propertyType}${event.loan ? ' (mortgage)' : ''}`, kind: 'expense' }),
      };
    }

    case 'PropertySold': {
      const property = state.properties.find(p => p.id === event.propertyId);
      let cash = state.portfolio.cash + event.salePrice;
      let loans = state.loans;
      if (property?.loanId) {
        const loan = state.loans.find(l => l.id === property.loanId);
        if (loan) {
          cash -= loan.balance;
          loans = state.loans.filter(l => l.id !== property.loanId);
        }
      }
      return {
        ...state,
        properties: state.properties.filter(p => p.id !== event.propertyId),
        loans,
        portfolio: { ...state.portfolio, cash },
        recentLog: pushLog(state, { timestamp: event.timestamp, text: `Sold property for ${fmt$(event.salePrice)}`, kind: 'income' }),
      };
    }

    case 'PropertyMaintenancePaid':
      return {
        ...state,
        portfolio: { ...state.portfolio, cash: state.portfolio.cash - event.amount },
      };

    case 'PropertyRentReceived':
      return {
        ...state,
        portfolio: { ...state.portfolio, cash: state.portfolio.cash + event.amount },
      };

    case 'PspProjectCreated':
      return state.pspSystem ? {
        ...state,
        pspSystem: { ...state.pspSystem, totalProjects: state.pspSystem.totalProjects + 1 },
        recentLog: pushLog(state, { timestamp: event.timestamp, text: `🚀 PSP project "${event.projectName}" created`, kind: 'info' }),
      } : state;

    case 'PspTaskAdded':
      return state.pspSystem ? {
        ...state,
        pspSystem: { ...state.pspSystem, totalTasks: state.pspSystem.totalTasks + 1 },
        recentLog: pushLog(state, { timestamp: event.timestamp, text: `📋 PSP task "${event.title}" added (${event.estimateHours}h)`, kind: 'info' }),
      } : state;

    case 'PspTimeRecorded':
      return state.pspSystem ? {
        ...state,
        pspSystem: {
          ...state.pspSystem,
          totalHoursTracked: state.pspSystem.totalHoursTracked + event.hours,
          productivityScore: Math.min(100, state.pspSystem.productivityScore + event.hours * 0.5),
        },
        recentLog: pushLog(state, { timestamp: event.timestamp, text: `⏱ Logged ${event.hours}h PSP time`, kind: 'info' }),
      } : state;

    case 'PspDefectsRecorded':
      return state.pspSystem ? {
        ...state,
        pspSystem: {
          ...state.pspSystem,
          qualityScore: event.newQualityScore,
          defectRate: event.newDefectRate,
        },
        recentLog: pushLog(state, { timestamp: event.timestamp, text: `🐛 ${event.defects} defects/${event.loc} LOC → quality ${event.newQualityScore.toFixed(0)}, rate ${event.newDefectRate.toFixed(1)}`, kind: 'warning' }),
      } : state;

    case 'PspConsultingPaid':
      return state.pspSystem ? {
        ...state,
        portfolio: { ...state.portfolio, cash: state.portfolio.cash + event.amount },
        pspSystem: {
          ...state.pspSystem,
          consultingIncome: state.pspSystem.consultingIncome + event.amount,
          monthsSinceLastConsult: 0,
        },
        recentLog: pushLog(state, { timestamp: event.timestamp, text: `💰 PSP consulting +${fmt$(event.amount)}`, kind: 'income' }),
      } : state;

    case 'YearEnded':
      return {
        ...state,
        yearHistory: [...state.yearHistory, event.snapshot],
        achievements: [...state.achievements, ...event.newAchievements],
        recentLog: event.newAchievements.length > 0
          ? pushLog(state, { timestamp: event.timestamp, text: `🏆 ${event.newAchievements.length} new achievement${event.newAchievements.length > 1 ? 's' : ''}`, kind: 'info' })
          : state.recentLog,
      };

    case 'GameOver':
      return {
        ...state,
        gameOver: { reason: event.reason },
        recentLog: pushLog(state, { timestamp: event.timestamp, text: `GAME OVER — ${event.reason}`, kind: 'gameover' }),
      };

    default: {
      const _exhaustive: never = event;
      return state;
    }
  }
}
