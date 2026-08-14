import 'package:flutter_test/flutter_test.dart';
import 'package:simlifegame/domain/finance.dart';
import 'package:simlifegame/domain/models/loan.dart';

void main() {
  group('finance math', () {
    test('loanPaymentBreakdown caps principal at remaining balance', () {
      // Tiny final installment: balance < monthly payment. This is the bug
      // the original game.js's psp-feature branch fixed -- principal must
      // not exceed remaining balance or the player gets overcharged.
      const loan = Loan(
        id: 'L1',
        kind: LoanKind.student,
        balance: 50,
        annualRate: 0.05,
        termMonths: 1,
        monthlyPayment: 200,
      );
      final breakdown = loanPaymentBreakdown(loan);
      expect(breakdown.interest, closeTo(50 * 0.05 / 12, 0.0001));
      expect(breakdown.principal, 50);
    });

    test('computeNetMonthlySalary applies federal + FICA + health', () {
      // gross 60000: 5000 * (1 - 0.245 - 0.0765) - 200 = 5000*0.6785 - 200 = 3192.5
      expect(computeNetMonthlySalary(60000), closeTo(3192.5, 0.01));
      // Zero salary still pays the health premium.
      expect(computeNetMonthlySalary(0), closeTo(-200, 0.01));
    });

    test('calculateMonthlyPayment amortizes a standard loan', () {
      // $35,000 @ 5% over 120 months
      final payment = calculateMonthlyPayment(35000, 0.05, 120);
      expect(payment, closeTo(371.23, 0.5));
    });

    test('calculateMonthlyPayment returns 0 for a non-positive principal or term', () {
      expect(calculateMonthlyPayment(0, 0.05, 120), 0);
      expect(calculateMonthlyPayment(1000, 0.05, 0), 0);
    });
  });
}
