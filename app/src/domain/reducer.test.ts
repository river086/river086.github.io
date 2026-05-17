import { describe, it, expect } from 'vitest';
import { reduce, initialState } from './reducer';
import { loanPaymentBreakdown } from './finance';
import { getProfession, listProfessions, professions } from './data';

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

  it('MonthAdvanced rolls month, year, and age at year boundary', () => {
    const start = { ...initialState, currentMonth: 12 };
    const next = reduce(start, { type: 'MonthAdvanced', timestamp: 0 });
    expect(next.currentMonth).toBe(1);
    expect(next.currentYear).toBe(2001);
    expect(next.ageYears).toBe(25);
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
      type: 'StockPurchased',
      symbol: 'AAPL',
      shares: 5,
      pricePerShare: 100,
      timestamp: 0,
    });
    const sold = reduce(bought, {
      type: 'StockSold',
      symbol: 'AAPL',
      shares: 5,
      pricePerShare: 120,
      timestamp: 1,
    });
    expect(sold.portfolio.stocks['AAPL']).toBeUndefined();
  });
});

describe('data catalog', () => {
  it('loads all 31 professions from professions.json', () => {
    expect(listProfessions()).toHaveLength(31);
  });

  it('software_developer_psp profession is flagged with usesPsp', () => {
    const psp = getProfession('software_developer_psp');
    expect(psp?.usesPsp).toBe(true);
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

describe('finance', () => {
  it('loanPaymentBreakdown caps principal at remaining balance', () => {
    // Tiny final installment: balance < monthly payment.
    // This is the bug the psp-feature branch fixed — principal must
    // not exceed the remaining balance, or the player gets overcharged.
    const loan = {
      id: 'L1',
      kind: 'student' as const,
      balance: 50,
      annualRate: 0.05,
      termMonths: 1,
      monthlyPayment: 200,
    };
    const { interest, principal } = loanPaymentBreakdown(loan);
    expect(interest).toBeCloseTo(50 * 0.05 / 12);
    expect(principal).toBe(50);
  });
});
