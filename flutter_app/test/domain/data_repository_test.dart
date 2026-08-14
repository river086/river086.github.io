import 'package:flutter_test/flutter_test.dart';
import 'package:simlifegame/domain/data_repository.dart';

void main() {
  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    await DataRepository.load();
  });

  group('data catalog', () {
    test('loads all 31 professions from professions.json', () {
      expect(DataRepository.listProfessions(), hasLength(31));
    });

    test('software_developer_psp profession is flagged with usesPsp', () {
      expect(DataRepository.getProfession('software_developer_psp')?.usesPsp, isTrue);
    });

    test('all professions have valid salary range and fixed costs', () {
      for (final entry in DataRepository.professions.entries) {
        final p = entry.value;
        expect(p.minSalary, greaterThan(0), reason: '${entry.key} min salary');
        expect(p.maxSalary, greaterThanOrEqualTo(p.minSalary), reason: '${entry.key} max salary');
        expect(p.fixedCosts.food, greaterThan(0), reason: '${entry.key} food');
        expect(p.fixedCosts.housing, greaterThan(0), reason: '${entry.key} housing');
      }
    });

    test('every profession clears fixed costs + loan payment at minimum salary roll', () {
      // Regression guard for the housing-cost rebalance (bug #2): at the
      // worst-case (minimum) salary roll, net income must still exceed
      // fixed costs + first-year loan payment, or passive play is
      // unwinnable from month one regardless of player skill.
      const federalRate = 0.245;
      const ficaRate = 0.0765;
      const healthDeduction = 200.0;
      double netMonthly(double grossAnnual) =>
          (grossAnnual / 12) * (1 - federalRate - ficaRate) - healthDeduction;

      for (final entry in DataRepository.professions.entries) {
        final p = entry.value;
        final fixed = p.fixedCosts.food + p.fixedCosts.housing + 410;
        final loan = p.studentLoan;
        // Standard amortization formula (mirrors finance.dart, written in
        // Phase 3 -- duplicated here deliberately so this test doesn't
        // depend on Phase 3 landing first).
        double payment;
        if (loan.principal <= 0 || loan.termMonths <= 0) {
          payment = 0;
        } else {
          final r = loan.annualRate / 12;
          payment = r == 0
              ? loan.principal / loan.termMonths
              : (loan.principal * r) / (1 - _powNeg(1 + r, loan.termMonths));
        }
        final net = netMonthly(p.minSalary) - fixed - payment;
        expect(net, greaterThanOrEqualTo(0), reason: '${entry.key} at min salary: net=$net');
      }
    });
  });
}

double _powNeg(double base, int exponent) {
  var result = 1.0;
  for (var i = 0; i < exponent; i++) {
    result /= base;
  }
  return result;
}
