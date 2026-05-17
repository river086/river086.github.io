import { describe, it, expect } from 'vitest';
import { reduce, initialState } from './reducer';
import { computeNetMonthlySalary, loanPaymentBreakdown } from './finance';
import { getProfession, listProfessions, professions } from './data';
import { handleCommand } from './commands';
import type { GameState } from './types';

describe('reducer', () => {
  it('GameStarted sets profession, salary, fixed costs, and initial loans', () => {
    const next = reduce(initialState, {
      type: 'GameStarted',
      profession: 'software_dev',
      startingSalary: 100000,
      fixedCosts: 3710,
      initialLoans: [{
        id: 'student_loan',
        kind: 'student',
        balance: 35000,
        annualRate: 0.05,
        termMonths: 120,
        monthlyPayment: 371.23,
      }],
      timestamp: 0,
    });
    expect(next.professionId).toBe('software_dev');
    expect(next.grossAnnual).toBe(100000);
    expect(next.fixedCosts).toBe(3710);
    expect(next.loans).toHaveLength(1);
    expect(next.loans[0]?.balance).toBe(35000);
  });

  it('MonthAdvanced rolls month, year, age, and decrements cooldowns', () => {
    const start: GameState = {
      ...initialState,
      currentMonth: 12,
      eventCooldowns: { travel_trip: 3, car_repair: 1 },
    };
    const next = reduce(start, { type: 'MonthAdvanced', timestamp: 0 });
    expect(next.currentMonth).toBe(1);
    expect(next.currentYear).toBe(2001);
    expect(next.ageYears).toBe(25);
    expect(next.eventCooldowns).toEqual({ travel_trip: 2 }); // car_repair fell to 0, dropped
  });

  it('MonthAdvanced increments negativeCashStreak when cash<0; resets otherwise', () => {
    const negative: GameState = { ...initialState, portfolio: { ...initialState.portfolio, cash: -100 }, negativeCashStreak: 2 };
    expect(reduce(negative, { type: 'MonthAdvanced', timestamp: 0 }).negativeCashStreak).toBe(3);
    const positive: GameState = { ...initialState, portfolio: { ...initialState.portfolio, cash: 100 }, negativeCashStreak: 5 };
    expect(reduce(positive, { type: 'MonthAdvanced', timestamp: 0 }).negativeCashStreak).toBe(0);
  });

  it('EventCardDrawn applies cash + happiness deltas and records cooldown', () => {
    const next = reduce(initialState, {
      type: 'EventCardDrawn',
      cardId: 'travel_trip',
      description: 'Weekend getaway',
      cashImpact: 500,
      happinessImpact: 8,
      cooldown: 12,
      timestamp: 0,
    });
    expect(next.portfolio.cash).toBe(0); // 500 - 500
    expect(next.happiness).toBe(108);
    expect(next.eventCooldowns['travel_trip']).toBe(12);
  });

  it('RaiseApplied bumps grossAnnual', () => {
    const next = reduce({ ...initialState, grossAnnual: 60000 }, {
      type: 'RaiseApplied',
      newAnnualSalary: 64800,
      timestamp: 0,
    });
    expect(next.grossAnnual).toBe(64800);
  });

  it('StockPurchased deducts cash and credits shares', () => {
    const next = reduce(initialState, {
      type: 'StockPurchased',
      symbol: 'AAPL',
      shares: 10,
      pricePerShare: 50,
      timestamp: 0,
    });
    expect(next.portfolio.cash).toBe(initialState.portfolio.cash - 500);
    expect(next.portfolio.stocks['AAPL']).toBe(10);
  });

  it('StockSold removes the symbol entry when shares hit zero', () => {
    const bought = reduce(initialState, {
      type: 'StockPurchased', symbol: 'AAPL', shares: 5, pricePerShare: 100, timestamp: 0,
    });
    const sold = reduce(bought, {
      type: 'StockSold', symbol: 'AAPL', shares: 5, pricePerShare: 120, timestamp: 1,
    });
    expect(sold.portfolio.stocks['AAPL']).toBeUndefined();
  });

  it('GameOver freezes state with reason', () => {
    const next = reduce(initialState, { type: 'GameOver', reason: 'test', timestamp: 0 });
    expect(next.gameOver).toEqual({ reason: 'test' });
  });
});

describe('data catalog', () => {
  it('loads all 31 professions from professions.json', () => {
    expect(listProfessions()).toHaveLength(31);
  });

  it('software_developer_psp profession is flagged with usesPsp', () => {
    expect(getProfession('software_developer_psp')?.usesPsp).toBe(true);
  });

  it('all professions have valid salary range and fixed costs', () => {
    for (const [id, p] of Object.entries(professions)) {
      expect(p.salaryRange[0], `${id} min salary`).toBeGreaterThan(0);
      expect(p.salaryRange[1], `${id} max salary`).toBeGreaterThanOrEqual(p.salaryRange[0]);
      expect(p.fixedCosts.food, `${id} food`).toBeGreaterThan(0);
      expect(p.fixedCosts.housing, `${id} housing`).toBeGreaterThan(0);
    }
  });
});

describe('finance math', () => {
  it('loanPaymentBreakdown caps principal at remaining balance', () => {
    // Tiny final installment: balance < monthly payment. This is the
    // bug the psp-feature branch fixed — principal must not exceed
    // remaining balance or the player gets overcharged.
    const loan = {
      id: 'L1', kind: 'student' as const,
      balance: 50, annualRate: 0.05, termMonths: 1, monthlyPayment: 200,
    };
    const { interest, principal } = loanPaymentBreakdown(loan);
    expect(interest).toBeCloseTo(50 * 0.05 / 12);
    expect(principal).toBe(50);
  });

  it('computeNetMonthlySalary applies federal + FICA + health', () => {
    // gross 60000: 5000 * (1 - 0.245 - 0.0765) - 200 = 5000*0.6785 - 200 = 3192.5
    expect(computeNetMonthlySalary(60000)).toBeCloseTo(3192.5, 2);
    // Zero salary still pays health premium
    expect(computeNetMonthlySalary(0)).toBeCloseTo(-200, 2);
  });
});

describe('pricing', () => {
  it('stock price is deterministic across calls', async () => {
    const { stockPrice } = await import('./pricing');
    expect(stockPrice('AAPL', 2000, 1)).toBe(stockPrice('AAPL', 2000, 1));
  });

  it('stock price grows over time for positive trend', async () => {
    const { stockPrice } = await import('./pricing');
    const start = stockPrice('MSFT', 2000, 1);
    const later = stockPrice('MSFT', 2010, 1);
    expect(later).toBeGreaterThan(start);
  });

  it('crypto returns 0 before its startYear', async () => {
    const { cryptoPrice } = await import('./pricing');
    expect(cryptoPrice('BTC', 2005, 1)).toBe(0);
    expect(cryptoPrice('BTC', 2009, 1)).toBeGreaterThan(0);
  });

  it('car value depreciates over time', async () => {
    const { carCurrentValue } = await import('./pricing');
    expect(carCurrentValue(20000, 0)).toBe(20000);
    expect(carCurrentValue(20000, 12)).toBeLessThan(20000);
    expect(carCurrentValue(20000, 60)).toBeLessThan(carCurrentValue(20000, 12));
  });
});

describe('PSP system', () => {
  function pspStarted(): GameState {
    return reduce(initialState, {
      type: 'GameStarted',
      profession: 'software_developer_psp',
      startingSalary: 120000,
      fixedCosts: 3000,
      initialLoans: [],
      timestamp: 0,
    });
  }

  it('GameStarted initializes pspSystem when profession.usesPsp', () => {
    const state = pspStarted();
    expect(state.pspSystem).not.toBeNull();
    expect(state.pspSystem?.productivityScore).toBe(50);
  });

  it('GameStarted leaves pspSystem null for regular professions', () => {
    const state = reduce(initialState, {
      type: 'GameStarted', profession: 'software_dev', startingSalary: 100000,
      fixedCosts: 3000, initialLoans: [], timestamp: 0,
    });
    expect(state.pspSystem).toBeNull();
  });

  it('PspTimeRecorded bumps productivity', () => {
    const state = pspStarted();
    const next = reduce(state, { type: 'PspTimeRecorded', hours: 10, timestamp: 1 });
    expect(next.pspSystem?.totalHoursTracked).toBe(10);
    expect(next.pspSystem?.productivityScore).toBeGreaterThan(state.pspSystem!.productivityScore);
  });

  it('PspConsult rejected when productivity below 70', () => {
    const state = pspStarted();
    expect(handleCommand(state, { type: 'PspConsult' })).toEqual([]);
  });

  it('PspConsult rejected when cooldown not yet elapsed', () => {
    const state = pspStarted();
    const ready: GameState = {
      ...state,
      pspSystem: { ...state.pspSystem!, productivityScore: 80, qualityScore: 70, monthsSinceLastConsult: 3 },
    };
    expect(handleCommand(ready, { type: 'PspConsult' })).toEqual([]);
  });

  it('PspConsult succeeds when requirements met + cooldown elapsed', () => {
    const state = pspStarted();
    const ready: GameState = {
      ...state,
      pspSystem: { ...state.pspSystem!, productivityScore: 80, qualityScore: 70, monthsSinceLastConsult: 99 },
    };
    const events = handleCommand(ready, { type: 'PspConsult' });
    expect(events).toHaveLength(1);
    expect(events[0]?.type).toBe('PspConsultingPaid');
  });
});

describe('command rejections', () => {
  it('rejects BuyStock when cash insufficient', () => {
    const state: GameState = {
      ...initialState,
      professionId: 'software_dev',
      portfolio: { ...initialState.portfolio, cash: 50 },
    };
    expect(handleCommand(state, { type: 'BuyStock', symbol: 'AAPL', shares: 1000 })).toEqual([]);
  });

  it('rejects Deposit when amount exceeds cash', () => {
    const state: GameState = { ...initialState, professionId: 'x', portfolio: { ...initialState.portfolio, cash: 100 } };
    expect(handleCommand(state, { type: 'Deposit', amount: 500 })).toEqual([]);
  });

  it('rejects buying a car not yet available', () => {
    const state: GameState = {
      ...initialState,
      professionId: 'x',
      portfolio: { ...initialState.portfolio, cash: 200000 },
      currentYear: 2005,
    };
    // Tesla startYear is 2012
    expect(handleCommand(state, { type: 'BuyCar', catalogId: 'tesla_model_s_2012', financed: false })).toEqual([]);
  });
});

describe('AdvanceMonth command sequencing', () => {
  function startedState(overrides: Partial<GameState> = {}): GameState {
    const start = reduce(initialState, {
      type: 'GameStarted',
      profession: 'software_dev',
      startingSalary: 120000,
      fixedCosts: 3000,
      initialLoans: [],
      timestamp: 0,
    });
    return { ...start, ...overrides };
  }

  it('emits Salary, FixedCosts, MonthAdvanced when no loans/events', () => {
    const state = startedState({ eventCooldowns: { no_event: 999, travel_trip: 999, car_repair: 999, bonus: 999, medical_expense: 999, friend_wedding: 999 } });
    const events = handleCommand(state, { type: 'AdvanceMonth' });
    const types = events.map(e => e.type);
    expect(types).toContain('SalaryPaid');
    expect(types).toContain('FixedCostsPaid');
    expect(types).toContain('MonthAdvanced');
  });

  it('emits RaiseApplied at year boundary (month 12)', () => {
    const state = startedState({ currentMonth: 12, eventCooldowns: { no_event: 999, travel_trip: 999, car_repair: 999, bonus: 999, medical_expense: 999, friend_wedding: 999 } });
    const events = handleCommand(state, { type: 'AdvanceMonth' });
    const raise = events.find(e => e.type === 'RaiseApplied');
    expect(raise).toBeDefined();
  });

  it('triggers GameOver after 6 consecutive months of negative cash', () => {
    const state = startedState({
      grossAnnual: 0,
      fixedCosts: 1000,
      portfolio: { ...initialState.portfolio, cash: -5000 },
      negativeCashStreak: 5,
      eventCooldowns: { no_event: 999, travel_trip: 999, car_repair: 999, bonus: 999, medical_expense: 999, friend_wedding: 999 },
    });
    const events = handleCommand(state, { type: 'AdvanceMonth' });
    expect(events.some(e => e.type === 'GameOver')).toBe(true);
  });

  it('rejects commands after game over', () => {
    const state: GameState = { ...initialState, gameOver: { reason: 'test' } };
    expect(handleCommand(state, { type: 'AdvanceMonth' })).toEqual([]);
    expect(handleCommand(state, { type: 'BuyStock', symbol: 'AAPL', shares: 1 })).toEqual([]);
  });
});
