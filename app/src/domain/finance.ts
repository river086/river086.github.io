import type { Loan } from './types';

// Tax constants from spec §5.1.
// net = gross/12 − 24.5% federal − 7.65% FICA − $200 health
const FEDERAL_RATE = 0.245;
const FICA_RATE = 0.0765;
const HEALTH_DEDUCTION = 200;

export function computeNetMonthlySalary(grossAnnual: number): number {
  const grossMonth = grossAnnual / 12;
  return grossMonth * (1 - FEDERAL_RATE - FICA_RATE) - HEALTH_DEDUCTION;
}

// Standard amortization formula.
export function calculateMonthlyPayment(
  principal: number,
  annualRate: number,
  months: number,
): number {
  if (principal <= 0 || months <= 0) return 0;
  const monthlyRate = annualRate / 12;
  if (monthlyRate === 0) return principal / months;
  return (principal * monthlyRate) / (1 - Math.pow(1 + monthlyRate, -months));
}

// Returns interest + capped-principal for a monthly payment.
// Cap is what fixes the legacy final-installment overcharge bug:
// principal can never exceed the remaining balance.
export function loanPaymentBreakdown(loan: Loan): { interest: number; principal: number } {
  const interest = loan.balance * loan.annualRate / 12;
  const principal = Math.min(loan.monthlyPayment - interest, loan.balance);
  return { interest, principal };
}
