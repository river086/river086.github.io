import 'package:clock/clock.dart';

import 'data_repository.dart';
import 'events_engine.dart';
import 'finance.dart';
import 'milestones.dart';
import 'models/game_command.dart';
import 'models/game_event.dart';
import 'models/game_state.dart';
import 'models/loan.dart';
import 'models/year_month.dart';
import 'models/year_snapshot.dart';
import 'pricing.dart';
import 'random_source.dart';
import 'reducer.dart';

// Net worth computed from any state (for snapshots, milestone tests).
double computeNetWorth(GameState state) {
  final now = YearMonth(year: state.currentYear, month: state.currentMonth);
  var v = state.portfolio.cash + state.portfolio.bank;
  for (final entry in state.portfolio.stocks.entries) {
    v += entry.value * stockPrice(entry.key, state.currentYear, state.currentMonth);
  }
  for (final entry in state.portfolio.crypto.entries) {
    v += entry.value * cryptoPrice(entry.key, state.currentYear, state.currentMonth);
  }
  for (final car in state.cars) {
    final m = monthsBetween(car.purchasedAt, now);
    v += carCurrentValue(car.purchasePrice, m);
  }
  for (final property in state.properties) {
    final m = monthsBetween(property.purchasedAt, now);
    final data = DataRepository.properties[property.type]!;
    v += propertyCurrentValue(property.purchasePrice, m, data.appreciationMultiplier);
  }
  for (final loan in state.loans) {
    v -= loan.balance;
  }
  return v;
}

const _nonProfessionFixedCosts = 390.0 + 20.0;
const _negativeCashStreakLimit = 6;

List<GameEvent> handleCommand(GameState state, GameCommand command, RandomSource random) {
  if (state.gameOver != null) return const [];
  final now = clock.now().millisecondsSinceEpoch;

  return switch (command) {
    StartGame() => _startGame(state, command, now, random),
    AdvanceMonth() => _buildMonthlyCycle(state, now, random),
    // Land in Phase 4.
    BuyStock() => const [],
    SellStock() => const [],
    BuyCrypto() => const [],
    SellCrypto() => const [],
    Deposit() => const [],
    Withdraw() => const [],
    PayLoanExtra() => const [],
    BuyCar() => const [],
    SellCar() => const [],
    BuyProperty() => const [],
    SellProperty() => const [],
    // Land in Phase 6.
    PspProjectCreate() => const [],
    PspTaskAdd() => const [],
    PspRecordTime() => const [],
    PspRecordDefects() => const [],
    PspConsult() => const [],
  };
}

List<GameEvent> _startGame(GameState state, StartGame command, int now, RandomSource random) {
  if (state.professionId != null) return const [];
  final profession = DataRepository.getProfession(command.profession);
  if (profession == null) return const [];

  final startingSalary = randomInt(random, profession.minSalary, profession.maxSalary).toDouble();

  final initialLoans = <Loan>[];
  if (profession.studentLoan.principal > 0) {
    final terms = profession.studentLoan;
    initialLoans.add(Loan(
      id: 'student_loan',
      kind: LoanKind.student,
      balance: terms.principal,
      annualRate: terms.annualRate,
      termMonths: terms.termMonths,
      monthlyPayment: calculateMonthlyPayment(terms.principal, terms.annualRate, terms.termMonths),
    ));
  }

  final fixedCosts = profession.fixedCosts.food + profession.fixedCosts.housing + _nonProfessionFixedCosts;

  return [
    GameStarted(
      profession: command.profession,
      startingSalary: startingSalary,
      fixedCosts: fixedCosts,
      initialLoans: initialLoans,
      timestamp: now,
    ),
  ];
}

List<GameEvent> _buildMonthlyCycle(GameState state, int now, RandomSource random) {
  final events = <GameEvent>[];
  var projected = state;
  void push(GameEvent ev) {
    events.add(ev);
    projected = reduce(projected, ev);
  }

  push(SalaryPaid(
    gross: state.grossAnnual / 12,
    net: computeNetMonthlySalary(state.grossAnnual),
    timestamp: now,
  ));

  push(FixedCostsPaid(amount: state.fixedCosts, timestamp: now));

  for (final car in state.cars) {
    final data = DataRepository.cars[car.catalogId];
    if (data != null) {
      push(CarMaintenancePaid(carId: car.id, amount: data.maintenance, timestamp: now));
    }
  }

  for (final property in state.properties) {
    final data = DataRepository.properties[property.type]!;
    push(PropertyMaintenancePaid(propertyId: property.id, amount: data.monthlyMaintenance, timestamp: now));
    push(PropertyRentReceived(propertyId: property.id, amount: data.monthlyRent, timestamp: now));
  }

  for (final loan in state.loans) {
    final breakdown = loanPaymentBreakdown(loan);
    push(LoanPaymentApplied(
      loanId: loan.id,
      interest: breakdown.interest,
      principal: breakdown.principal,
      timestamp: now,
    ));
    if (loan.balance - breakdown.principal <= 0.005) {
      push(LoanCleared(loanId: loan.id, timestamp: now));
    }
  }

  final card = drawEventCard(projected.eventCooldowns, random);
  if (card != null) {
    final lo = card.minCost;
    final hi = card.maxCost;
    final cashImpact = lo == hi ? lo : randomInt(random, lo, hi).toDouble();
    final happinessImpact = card.effects.happiness ?? 0;
    push(EventCardDrawn(
      cardId: card.id,
      description: card.description,
      cashImpact: cashImpact,
      happinessImpact: happinessImpact,
      cooldown: card.cooldown,
      timestamp: now,
    ));
  }

  // Bug fix: checkpoint state here, before RaiseApplied/MonthAdvanced, so
  // the year-end snapshot reflects the ending year's own salary and prices
  // rather than next year's post-raise salary and post-rollover prices.
  final yearEndCheckpoint = projected;

  if (state.currentMonth == 12 && state.professionId != null) {
    final profession = DataRepository.getProfession(state.professionId!);
    if (profession != null) {
      final newAnnualSalary = (state.grossAnnual * (1 + profession.raise)).roundToDouble();
      push(RaiseApplied(newAnnualSalary: newAnnualSalary, timestamp: now));
    }
  }

  push(MonthAdvanced(timestamp: now));

  if (state.currentMonth == 12 && projected.gameOver == null) {
    final netWorth = computeNetWorth(yearEndCheckpoint);
    final newAchievements = checkNewAchievements(yearEndCheckpoint, netWorth, yearEndCheckpoint.achievements);
    push(YearEnded(
      snapshot: YearSnapshot(
        year: yearEndCheckpoint.currentYear,
        netWorth: netWorth,
        cash: yearEndCheckpoint.portfolio.cash,
        happiness: yearEndCheckpoint.happiness,
        grossAnnual: yearEndCheckpoint.grossAnnual,
      ),
      newAchievements: newAchievements,
      timestamp: now,
    ));
  }

  if (projected.negativeCashStreak >= _negativeCashStreakLimit) {
    push(GameOver(
      reason: 'Bankruptcy: cash below \$0 for $_negativeCashStreakLimit consecutive months',
      timestamp: now,
    ));
  }

  return events;
}
