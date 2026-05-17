import { describe, it, expect } from 'vitest';
import { reduce, initialState } from './reducer';
import { loanPaymentBreakdown } from './finance';

describe('reducer', () => {
  it('GameStarted sets profession and starting salary', () => {
    const next = reduce(initialState, {
      type: 'GameStarted',
      profession: 'software_developer',
      startingSalary: 80000,
      timestamp: 0,
    });
    expect(next.professionId).toBe('software_developer');
    expect(next.grossAnnual).toBe(80000);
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
