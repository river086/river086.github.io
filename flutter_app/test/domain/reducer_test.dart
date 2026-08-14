import 'package:flutter_test/flutter_test.dart';
import 'package:simlifegame/domain/data_repository.dart';
import 'package:simlifegame/domain/models/game_event.dart';
import 'package:simlifegame/domain/models/game_state.dart';
import 'package:simlifegame/domain/models/loan.dart';
import 'package:simlifegame/domain/reducer.dart';

import '../factories/game_state_factory.dart';

void main() {
  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    await DataRepository.load();
  });

  group('reducer', () {
    test('GameStarted sets profession, salary, fixed costs, and initial loans', () {
      final next = reduce(
        GameState.initial,
        const GameStarted(
          profession: 'software_dev',
          startingSalary: 100000,
          fixedCosts: 3710,
          initialLoans: [
            Loan(
              id: 'student_loan',
              kind: LoanKind.student,
              balance: 35000,
              annualRate: 0.05,
              termMonths: 120,
              monthlyPayment: 371.23,
            ),
          ],
          timestamp: 0,
        ),
      );
      expect(next.professionId, 'software_dev');
      expect(next.grossAnnual, 100000);
      expect(next.fixedCosts, 3710);
      expect(next.loans, hasLength(1));
      expect(next.loans.first.balance, 35000);
      expect(next.hadStudentLoanAtStart, isTrue);
    });

    test('GameStarted with no student loan leaves hadStudentLoanAtStart false', () {
      final next = reduce(
        GameState.initial,
        const GameStarted(
          profession: 'fast_food_worker',
          startingSalary: 30000,
          fixedCosts: 2810,
          initialLoans: [],
          timestamp: 0,
        ),
      );
      expect(next.hadStudentLoanAtStart, isFalse);
    });

    test('MonthAdvanced rolls month, year, age, and decrements cooldowns', () {
      final start = getMockGameState(
        currentMonth: 12,
        eventCooldowns: {'travel_trip': 3, 'car_repair': 1},
      );
      final next = reduce(start, const MonthAdvanced(timestamp: 0));
      expect(next.currentMonth, 1);
      expect(next.currentYear, 2001);
      expect(next.ageYears, 25);
      expect(next.eventCooldowns, {'travel_trip': 2}); // car_repair fell to 0, dropped
    });

    test('MonthAdvanced increments negativeCashStreak when cash<0; resets otherwise', () {
      final negative = getMockGameState(
        portfolio: GameState.initial.portfolio.copyWith(cash: -100),
        negativeCashStreak: 2,
      );
      expect(reduce(negative, const MonthAdvanced(timestamp: 0)).negativeCashStreak, 3);

      final positive = getMockGameState(
        portfolio: GameState.initial.portfolio.copyWith(cash: 100),
        negativeCashStreak: 5,
      );
      expect(reduce(positive, const MonthAdvanced(timestamp: 0)).negativeCashStreak, 0);
    });

    test('EventCardDrawn applies cash + happiness deltas and records cooldown', () {
      final next = reduce(
        GameState.initial,
        const EventCardDrawn(
          cardId: 'travel_trip',
          description: 'Weekend getaway',
          cashImpact: 500,
          happinessImpact: 8,
          cooldown: 12,
          timestamp: 0,
        ),
      );
      expect(next.portfolio.cash, 0); // 500 - 500
      expect(next.happiness, 108);
      expect(next.eventCooldowns['travel_trip'], 12);
    });

    test('RaiseApplied bumps grossAnnual', () {
      final next = reduce(
        getMockGameState(grossAnnual: 60000),
        const RaiseApplied(newAnnualSalary: 64800, timestamp: 0),
      );
      expect(next.grossAnnual, 64800);
    });

    test('StockPurchased deducts cash and credits shares', () {
      final next = reduce(
        GameState.initial,
        const StockPurchased(symbol: 'AAPL', shares: 10, pricePerShare: 50, timestamp: 0),
      );
      expect(next.portfolio.cash, GameState.initial.portfolio.cash - 500);
      expect(next.portfolio.stocks['AAPL'], 10);
    });

    test('StockSold removes the symbol entry when shares hit zero', () {
      final bought = reduce(
        GameState.initial,
        const StockPurchased(symbol: 'AAPL', shares: 5, pricePerShare: 100, timestamp: 0),
      );
      final sold = reduce(
        bought,
        const StockSold(symbol: 'AAPL', shares: 5, pricePerShare: 120, timestamp: 1),
      );
      expect(sold.portfolio.stocks.containsKey('AAPL'), isFalse);
    });

    test('GameOver freezes state with reason', () {
      final next = reduce(GameState.initial, const GameOver(reason: 'test', timestamp: 0));
      expect(next.gameOver?.reason, 'test');
    });
  });
}
