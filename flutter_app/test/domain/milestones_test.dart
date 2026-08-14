import 'package:flutter_test/flutter_test.dart';
import 'package:simlifegame/domain/milestones.dart';
import 'package:simlifegame/domain/models/loan.dart';

import '../factories/game_state_factory.dart';

void main() {
  group('milestones', () {
    test('checkNewAchievements skips already-earned ids', () {
      final state = getMockGameState(cars: []);
      final earned = checkNewAchievements(state, 10000, ['first_10k']);
      expect(earned, isNot(contains('first_10k')));
    });

    test('checkNewAchievements earns first_10k at the net worth threshold', () {
      final state = getMockGameState();
      final earned = checkNewAchievements(state, 10000, []);
      expect(earned, contains('first_10k'));
    });

    test(
      'paid_student_loan only fires for a profession that actually had one (bug regression)',
      () {
        // A profession with hadStudentLoanAtStart=false must never earn
        // this, even though "no student-kind loan in the current list" is
        // trivially true for it -- this is the exact bug the TS port had.
        final neverHadLoan = getMockGameState(hadStudentLoanAtStart: false, loans: const []);
        expect(checkNewAchievements(neverHadLoan, 0, []), isNot(contains('paid_student_loan')));

        final stillPaying = getMockGameState(
          hadStudentLoanAtStart: true,
          loans: const [
            Loan(
              id: 'student_loan',
              kind: LoanKind.student,
              balance: 1000,
              annualRate: 0.05,
              termMonths: 12,
              monthlyPayment: 85,
            ),
          ],
        );
        expect(checkNewAchievements(stillPaying, 0, []), isNot(contains('paid_student_loan')));

        final paidOff = getMockGameState(hadStudentLoanAtStart: true, loans: const []);
        expect(checkNewAchievements(paidOff, 0, []), contains('paid_student_loan'));
      },
    );

    test('milestoneById finds a defined milestone and returns null otherwise', () {
      expect(milestoneById('millionaire'), isNotNull);
      expect(milestoneById('not_a_real_id'), isNull);
    });
  });
}
