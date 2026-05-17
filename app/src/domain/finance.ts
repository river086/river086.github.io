import type { Loan } from './types';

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
