import 'dart:math' as math;

import 'models/loan.dart';

// Tax constants from spec: net = gross/12 - 24.5% federal - 7.65% FICA - $200 health.
const _federalRate = 0.245;
const _ficaRate = 0.0765;
const _healthDeduction = 200.0;

double computeNetMonthlySalary(double grossAnnual) {
  final grossMonth = grossAnnual / 12;
  return grossMonth * (1 - _federalRate - _ficaRate) - _healthDeduction;
}

// Standard amortization formula.
double calculateMonthlyPayment(double principal, double annualRate, int months) {
  if (principal <= 0 || months <= 0) return 0;
  final monthlyRate = annualRate / 12;
  if (monthlyRate == 0) return principal / months;
  return (principal * monthlyRate) / (1 - math.pow(1 + monthlyRate, -months));
}

// Returns interest + capped-principal for a monthly payment. Cap is what
// fixes the legacy final-installment overcharge bug: principal can never
// exceed the remaining balance.
({double interest, double principal}) loanPaymentBreakdown(Loan loan) {
  final interest = loan.balance * loan.annualRate / 12;
  final principal = math.min(loan.monthlyPayment - interest, loan.balance);
  return (interest: interest, principal: principal);
}
