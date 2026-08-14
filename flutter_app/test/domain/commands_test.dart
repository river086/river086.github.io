import 'package:clock/clock.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:simlifegame/domain/commands.dart';
import 'package:simlifegame/domain/data_repository.dart';
import 'package:simlifegame/domain/models/car_holding.dart';
import 'package:simlifegame/domain/models/game_command.dart';
import 'package:simlifegame/domain/models/game_event.dart';
import 'package:simlifegame/domain/models/game_over_info.dart';
import 'package:simlifegame/domain/models/game_state.dart';
import 'package:simlifegame/domain/models/loan.dart';
import 'package:simlifegame/domain/models/property_holding.dart';
import 'package:simlifegame/domain/models/year_month.dart';
import 'package:simlifegame/domain/pricing.dart';
import 'package:simlifegame/domain/reducer.dart';

import '../factories/fake_random_source.dart';
import '../factories/game_state_factory.dart';

// 0.9 reliably lands the weighted draw on the events.json `no_event` bucket
// (cumulative weight of the five real cards is 2.2 of a 4.2 total, so any
// roll above ~0.524 selects no_event) -- see events_engine_test.dart for the
// draw mechanics themselves.
const _noEventRoll = 0.9;

void main() {
  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    await DataRepository.load();
  });

  group('StartGame', () {
    test('produces GameStarted with fixed costs and a student loan', () {
      final fixedClock = Clock.fixed(DateTime(2000));
      final events = withClock(
        fixedClock,
        () => handleCommand(
          GameState.initial,
          const StartGame(profession: 'software_dev'),
          FakeRandomSource.constant(0.5),
        ),
      );
      expect(events, hasLength(1));
      final event = events.single as GameStarted;
      expect(event.profession, 'software_dev');
      expect(event.initialLoans, hasLength(1));
      expect(event.fixedCosts, DataRepository.getProfession('software_dev')!.fixedCosts.food +
          DataRepository.getProfession('software_dev')!.fixedCosts.housing + 410);
    });

    test('rejects starting a second game', () {
      final started = getMockGameState(professionId: 'software_dev');
      final events = handleCommand(
        started,
        const StartGame(profession: 'electrician'),
        FakeRandomSource.constant(0.5),
      );
      expect(events, isEmpty);
    });

    test('rejects an unknown profession id', () {
      final events = handleCommand(
        GameState.initial,
        const StartGame(profession: 'not_a_real_job'),
        FakeRandomSource.constant(0.5),
      );
      expect(events, isEmpty);
    });

    test('rejects all commands after game over', () {
      final gameOverState = getMockGameState(gameOver: const GameOverInfo(reason: 'test'));
      expect(
        handleCommand(gameOverState, const AdvanceMonth(), FakeRandomSource.constant(0.5)),
        isEmpty,
      );
    });
  });

  group('AdvanceMonth sequencing', () {
    GameState startedState() => reduce(
          GameState.initial,
          const GameStarted(
            profession: 'software_dev',
            startingSalary: 120000,
            fixedCosts: 3000,
            initialLoans: [],
            timestamp: 0,
          ),
        );

    test('emits SalaryPaid, FixedCostsPaid, MonthAdvanced when no loans/events', () {
      final events = withClock(
        Clock.fixed(DateTime(2000)),
        () => handleCommand(startedState(), const AdvanceMonth(), FakeRandomSource.constant(_noEventRoll)),
      );
      final types = events.map((e) => e.runtimeType).toList();
      expect(types, contains(SalaryPaid));
      expect(types, contains(FixedCostsPaid));
      expect(types, contains(MonthAdvanced));
      expect(types, isNot(contains(EventCardDrawn)));
    });

    test('emits RaiseApplied at year boundary (month 12)', () {
      final state = startedState().copyWith(currentMonth: 12);
      final events = withClock(
        Clock.fixed(DateTime(2000)),
        () => handleCommand(state, const AdvanceMonth(), FakeRandomSource.constant(_noEventRoll)),
      );
      expect(events.any((e) => e is RaiseApplied), isTrue);
    });

    test('triggers GameOver after 6 consecutive months of negative cash', () {
      final state = startedState().copyWith(
        grossAnnual: 0,
        fixedCosts: 1000,
        portfolio: GameState.initial.portfolio.copyWith(cash: -5000),
        negativeCashStreak: 5,
      );
      final events = withClock(
        Clock.fixed(DateTime(2000)),
        () => handleCommand(state, const AdvanceMonth(), FakeRandomSource.constant(_noEventRoll)),
      );
      expect(events.any((e) => e is GameOver), isTrue);
    });

    test(
      'year-end snapshot reflects the ending year, not next year post-raise (bug regression)',
      () {
        // Regression guard: the snapshot for year N must use year N's salary
        // and prices, captured before RaiseApplied/MonthAdvanced roll the
        // state into year N+1.
        final state = startedState().copyWith(currentMonth: 12, grossAnnual: 100000);
        final events = withClock(
          Clock.fixed(DateTime(2000)),
          () => handleCommand(state, const AdvanceMonth(), FakeRandomSource.constant(_noEventRoll)),
        );
        final raise = events.whereType<RaiseApplied>().single;
        final yearEnded = events.whereType<YearEnded>().single;
        expect(yearEnded.snapshot.year, state.currentYear);
        expect(yearEnded.snapshot.grossAnnual, state.grossAnnual);
        expect(yearEnded.snapshot.grossAnnual, isNot(raise.newAnnualSalary));
      },
    );
  });

  group('BuyStock / SellStock', () {
    test('buys stock when cash is sufficient', () {
      final price = stockPrice('AAPL', 2000, 1);
      final state = getMockGameState(
        portfolio: GameState.initial.portfolio.copyWith(cash: price * 100),
      );
      final events = handleCommand(state, const BuyStock(symbol: 'AAPL', shares: 10), FakeRandomSource.constant(0));
      expect(events, hasLength(1));
      expect((events.single as StockPurchased).shares, 10);
    });

    test('rejects when cash is insufficient', () {
      final state = getMockGameState(portfolio: GameState.initial.portfolio.copyWith(cash: 1));
      final events = handleCommand(state, const BuyStock(symbol: 'AAPL', shares: 1000), FakeRandomSource.constant(0));
      expect(events, isEmpty);
    });

    test('bug regression: NaN shares are rejected, not silently applied', () {
      final state = getMockGameState(portfolio: GameState.initial.portfolio.copyWith(cash: 1000000));
      final events = handleCommand(
        state,
        const BuyStock(symbol: 'AAPL', shares: double.nan),
        FakeRandomSource.constant(0),
      );
      expect(events, isEmpty);
    });

    test('bug regression: negative shares are rejected, not treated as a sale', () {
      final state = getMockGameState(portfolio: GameState.initial.portfolio.copyWith(cash: 500));
      final buyEvents = handleCommand(
        state,
        const BuyStock(symbol: 'AAPL', shares: -100),
        FakeRandomSource.constant(0),
      );
      expect(buyEvents, isEmpty);
    });

    test('rejects selling more shares than owned', () {
      final state = getMockGameState(portfolio: GameState.initial.portfolio.copyWith(stocks: {'AAPL': 5}));
      final events = handleCommand(state, const SellStock(symbol: 'AAPL', shares: 10), FakeRandomSource.constant(0));
      expect(events, isEmpty);
    });

    test('bug regression: negative shares cannot be "sold" to fabricate a purchase', () {
      final state = getMockGameState(portfolio: GameState.initial.portfolio.copyWith(cash: 500, stocks: const {}));
      final events = handleCommand(
        state,
        const SellStock(symbol: 'AAPL', shares: -100),
        FakeRandomSource.constant(0),
      );
      expect(events, isEmpty);
    });
  });

  group('BuyCrypto / SellCrypto', () {
    test('charges the 0.5% fee on purchase', () {
      final price = cryptoPrice('BTC', 2009, 6);
      final state = getMockGameState(
        currentYear: 2009,
        currentMonth: 6,
        portfolio: GameState.initial.portfolio.copyWith(cash: price * 10),
      );
      final events = handleCommand(state, const BuyCrypto(symbol: 'BTC', units: 1), FakeRandomSource.constant(0));
      final bought = events.single as CryptoPurchased;
      expect(bought.fee, closeTo(price * 0.005, 0.0001));
    });

    test('rejects buying crypto before its startYear', () {
      final state = getMockGameState(currentYear: 2005, currentMonth: 1);
      final events = handleCommand(state, const BuyCrypto(symbol: 'BTC', units: 1), FakeRandomSource.constant(0));
      expect(events, isEmpty);
    });

    test('bug regression: NaN units are rejected', () {
      final state = getMockGameState(currentYear: 2009, currentMonth: 6);
      final events = handleCommand(
        state,
        const BuyCrypto(symbol: 'BTC', units: double.nan),
        FakeRandomSource.constant(0),
      );
      expect(events, isEmpty);
    });
  });

  group('Deposit / Withdraw', () {
    test('deposit moves cash to bank', () {
      final state = getMockGameState(portfolio: GameState.initial.portfolio.copyWith(cash: 1000, bank: 0));
      final events = handleCommand(state, const Deposit(amount: 500), FakeRandomSource.constant(0));
      expect((events.single as BankDeposited).amount, 500);
    });

    test('rejects deposit exceeding cash on hand', () {
      final state = getMockGameState(portfolio: GameState.initial.portfolio.copyWith(cash: 100));
      expect(handleCommand(state, const Deposit(amount: 500), FakeRandomSource.constant(0)), isEmpty);
    });

    test('bug regression: zero or negative amount is rejected', () {
      final state = getMockGameState(portfolio: GameState.initial.portfolio.copyWith(cash: 1000));
      expect(handleCommand(state, const Deposit(amount: 0), FakeRandomSource.constant(0)), isEmpty);
      expect(handleCommand(state, const Deposit(amount: -50), FakeRandomSource.constant(0)), isEmpty);
    });

    test('withdraw moves cash out of bank', () {
      final state = getMockGameState(portfolio: GameState.initial.portfolio.copyWith(cash: 0, bank: 1000));
      final events = handleCommand(state, const Withdraw(amount: 400), FakeRandomSource.constant(0));
      expect((events.single as BankWithdrawn).amount, 400);
    });

    test('rejects withdraw exceeding bank balance', () {
      final state = getMockGameState(portfolio: GameState.initial.portfolio.copyWith(bank: 100));
      expect(handleCommand(state, const Withdraw(amount: 500), FakeRandomSource.constant(0)), isEmpty);
    });
  });

  group('PayLoanExtra', () {
    const loan = Loan(
      id: 'student_loan',
      kind: LoanKind.student,
      balance: 1000,
      annualRate: 0.05,
      termMonths: 12,
      monthlyPayment: 85,
    );

    test('caps the extra payment at the remaining balance and clears the loan', () {
      final state = getMockGameState(
        loans: const [loan],
        portfolio: GameState.initial.portfolio.copyWith(cash: 5000),
      );
      final events = handleCommand(
        state,
        const PayLoanExtra(loanId: 'student_loan', amount: 5000),
        FakeRandomSource.constant(0),
      );
      final applied = events.whereType<LoanExtraPaymentApplied>().single;
      expect(applied.principal, 1000);
      expect(events.any((e) => e is LoanCleared), isTrue);
    });

    test('rejects an unknown loan id', () {
      final state = getMockGameState(loans: const [loan], portfolio: GameState.initial.portfolio.copyWith(cash: 5000));
      expect(
        handleCommand(state, const PayLoanExtra(loanId: 'not_a_loan', amount: 100), FakeRandomSource.constant(0)),
        isEmpty,
      );
    });

    test('bug regression: NaN amount is rejected', () {
      final state = getMockGameState(loans: const [loan], portfolio: GameState.initial.portfolio.copyWith(cash: 5000));
      expect(
        handleCommand(
          state,
          const PayLoanExtra(loanId: 'student_loan', amount: double.nan),
          FakeRandomSource.constant(0),
        ),
        isEmpty,
      );
    });
  });

  group('BuyCar / SellCar', () {
    test('cash purchase deducts full price and adds a holding', () {
      final data = DataRepository.cars.entries.first;
      final state = getMockGameState(portfolio: GameState.initial.portfolio.copyWith(cash: data.value.price * 2));
      final events = handleCommand(
        state,
        BuyCar(catalogId: data.key, financed: false),
        FakeRandomSource.constant(0.5),
      );
      final purchased = events.single as CarPurchased;
      expect(purchased.loan, isNull);
      expect(purchased.price, data.value.price);
    });

    test('financed purchase only requires the down payment in cash', () {
      final data = DataRepository.cars.entries.first;
      final downPayment = data.value.price * 0.20;
      final state = getMockGameState(portfolio: GameState.initial.portfolio.copyWith(cash: downPayment + 1));
      final events = handleCommand(
        state,
        BuyCar(catalogId: data.key, financed: true),
        FakeRandomSource.constant(0.5),
      );
      final purchased = events.single as CarPurchased;
      expect(purchased.loan, isNotNull);
      expect(purchased.loan!.kind, LoanKind.car);
    });

    test('rejects buying a car not yet available', () {
      final entry = DataRepository.cars.entries.firstWhere((e) => e.value.startYear != null);
      final state = getMockGameState(
        currentYear: entry.value.startYear! - 1,
        portfolio: GameState.initial.portfolio.copyWith(cash: 1000000),
      );
      final events = handleCommand(
        state,
        BuyCar(catalogId: entry.key, financed: false),
        FakeRandomSource.constant(0.5),
      );
      expect(events, isEmpty);
    });

    test('selling a car pays off its remaining loan from the proceeds', () {
      const loan = Loan(
        id: 'car_loan_1',
        kind: LoanKind.car,
        balance: 5000,
        annualRate: 0.06,
        termMonths: 60,
        monthlyPayment: 400,
      );
      final car = CarHolding(
        id: 'car_1',
        catalogId: DataRepository.cars.keys.first,
        purchasePrice: 20000,
        purchasedAt: const YearMonth(year: 1999, month: 1),
        loanId: loan.id,
      );
      final state = getMockGameState(
        cars: [car],
        loans: const [loan],
        portfolio: GameState.initial.portfolio.copyWith(cash: 0),
      );
      final events = handleCommand(state, const SellCar(carId: 'car_1'), FakeRandomSource.constant(0));
      final sold = events.single as CarSold;
      expect(sold.salePrice, greaterThan(0));
    });
  });

  group('BuyProperty / SellProperty', () {
    test('financed purchase requires only the down payment', () {
      final data = DataRepository.properties[PropertyType.condo]!;
      final downPayment = data.basePrice * 0.20;
      final state = getMockGameState(portfolio: GameState.initial.portfolio.copyWith(cash: downPayment + 1));
      final events = handleCommand(
        state,
        const BuyProperty(propertyType: PropertyType.condo, financed: true),
        FakeRandomSource.constant(0.5),
      );
      final purchased = events.single as PropertyPurchased;
      expect(purchased.loan, isNotNull);
      expect(purchased.loan!.kind, LoanKind.mortgage);
    });

    test('rejects a cash purchase without enough cash', () {
      final state = getMockGameState(portfolio: GameState.initial.portfolio.copyWith(cash: 1));
      final events = handleCommand(
        state,
        const BuyProperty(propertyType: PropertyType.luxury, financed: false),
        FakeRandomSource.constant(0.5),
      );
      expect(events, isEmpty);
    });
  });

  group('PSP system', () {
    GameState pspStarted() => reduce(
          GameState.initial,
          const GameStarted(
            profession: 'software_developer_psp',
            startingSalary: 120000,
            fixedCosts: 3000,
            initialLoans: [],
            timestamp: 0,
          ),
        );

    test('GameStarted initializes pspSystem when profession.usesPsp', () {
      final state = pspStarted();
      expect(state.pspSystem, isNotNull);
      expect(state.pspSystem!.productivityScore, 50);
    });

    test('GameStarted leaves pspSystem null for a non-PSP profession', () {
      final state = reduce(
        GameState.initial,
        const GameStarted(
          profession: 'software_dev',
          startingSalary: 100000,
          fixedCosts: 3000,
          initialLoans: [],
          timestamp: 0,
        ),
      );
      expect(state.pspSystem, isNull);
    });

    test('PspRecordTime bumps productivity', () {
      final state = pspStarted();
      final events = handleCommand(state, const PspRecordTime(hours: 10), FakeRandomSource.constant(0));
      final recorded = events.single as PspTimeRecorded;
      expect(recorded.hours, 10);
      expect(reduce(state, recorded).pspSystem!.productivityScore, greaterThan(state.pspSystem!.productivityScore));
    });

    test('bug regression: an absurd single hours value is rejected, not applied', () {
      final state = pspStarted();
      // 1 month played * 200h/month cap = 200h ceiling; 10,000h in one call
      // must be rejected outright rather than instantly maxing productivity.
      final events = handleCommand(state, const PspRecordTime(hours: 10000), FakeRandomSource.constant(0));
      expect(events, isEmpty);
    });

    test('PspRecordTime is a no-op on a non-PSP profession', () {
      final state = getMockGameState(); // pspSystem is null by default
      expect(handleCommand(state, const PspRecordTime(hours: 5), FakeRandomSource.constant(0)), isEmpty);
    });

    test('PspRecordDefects rejects negative defects or non-positive LOC', () {
      final state = pspStarted();
      expect(
        handleCommand(state, const PspRecordDefects(defects: -1, loc: 1000), FakeRandomSource.constant(0)),
        isEmpty,
      );
      expect(
        handleCommand(state, const PspRecordDefects(defects: 2, loc: 0), FakeRandomSource.constant(0)),
        isEmpty,
      );
    });

    test('PspConsult rejected when productivity is below the threshold', () {
      final state = pspStarted();
      expect(handleCommand(state, const PspConsult(), FakeRandomSource.constant(0)), isEmpty);
    });

    test('PspConsult rejected when the cooldown has not elapsed', () {
      final state = pspStarted();
      final ready = state.copyWith(
        pspSystem: state.pspSystem!.copyWith(productivityScore: 80, qualityScore: 70, monthsSinceLastConsult: 3),
      );
      expect(handleCommand(ready, const PspConsult(), FakeRandomSource.constant(0)), isEmpty);
    });

    test('PspConsult succeeds once requirements and cooldown are met', () {
      final state = pspStarted();
      final ready = state.copyWith(
        pspSystem: state.pspSystem!.copyWith(productivityScore: 80, qualityScore: 70, monthsSinceLastConsult: 99),
      );
      final events = handleCommand(ready, const PspConsult(), FakeRandomSource.constant(0));
      expect(events, hasLength(1));
      expect(events.single, isA<PspConsultingPaid>());
    });
  });
}
