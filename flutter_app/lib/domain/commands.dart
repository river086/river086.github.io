import 'dart:math' as math;

import 'package:clock/clock.dart';

import 'command_validation.dart';
import 'data_repository.dart';
import 'events_engine.dart';
import 'finance.dart';
import 'milestones.dart';
import 'models/car_holding.dart';
import 'models/game_command.dart';
import 'models/game_event.dart';
import 'models/game_state.dart';
import 'models/loan.dart';
import 'models/property_holding.dart';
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
const _carLoanRate = 0.06;
const _carLoanTermMonths = 60;
const _mortgageRate = 0.06;
const _mortgageTermMonths = 360;
const _defaultDownPaymentRate = 0.20;

List<GameEvent> handleCommand(GameState state, GameCommand command, RandomSource random) {
  if (state.gameOver != null) return const [];
  final now = clock.now().millisecondsSinceEpoch;

  return switch (command) {
    StartGame() => _startGame(state, command, now, random),
    AdvanceMonth() => _buildMonthlyCycle(state, now, random),
    BuyStock() => _buyStock(state, command, now),
    SellStock() => _sellStock(state, command, now),
    BuyCrypto() => _buyCrypto(state, command, now),
    SellCrypto() => _sellCrypto(state, command, now),
    Deposit() => _deposit(state, command, now),
    Withdraw() => _withdraw(state, command, now),
    PayLoanExtra() => _payLoanExtra(state, command, now),
    BuyCar() => _buyCar(state, command, now, random),
    SellCar() => _sellCar(state, command, now),
    BuyProperty() => _buyProperty(state, command, now, random),
    SellProperty() => _sellProperty(state, command, now),
    PspProjectCreate() => _pspProjectCreate(state, command, now),
    PspTaskAdd() => _pspTaskAdd(state, command, now),
    PspRecordTime() => _pspRecordTime(state, command, now),
    PspRecordDefects() => _pspRecordDefects(state, command, now),
    PspConsult() => _pspConsult(state, now, random),
  };
}

const _pspConsultCooldownMonths = 6;
const _pspConsultMinProductivity = 70.0;
const _pspConsultMinQuality = 65.0;
const _pspConsultMinIncome = 500.0;
const _pspConsultMaxIncome = 2000.0;
// Bug fix: a single PspRecordTime call with an absurd `hours` value used to
// max out productivity instantly. Cap cumulative logged hours at a
// generous-but-bounded rate per month actually elapsed in the game, rather
// than leaving `hours` per call unbounded.
const _maxPspHoursPerMonth = 200.0;

int _monthsPlayed(GameState state) => (state.currentYear - 2000) * 12 + (state.currentMonth - 1) + 1;

List<GameEvent> _pspProjectCreate(GameState state, PspProjectCreate command, int now) {
  if (state.pspSystem == null) return const [];
  final name = command.name.trim().isEmpty ? 'Untitled Project' : command.name;
  return [PspProjectCreated(projectName: name, timestamp: now)];
}

List<GameEvent> _pspTaskAdd(GameState state, PspTaskAdd command, int now) {
  if (state.pspSystem == null) return const [];
  if (!isValidPositiveQuantity(command.estimateHours)) return const [];
  final title = command.title.trim().isEmpty ? 'Untitled Task' : command.title;
  return [PspTaskAdded(title: title, estimateHours: command.estimateHours, timestamp: now)];
}

List<GameEvent> _pspRecordTime(GameState state, PspRecordTime command, int now) {
  final psp = state.pspSystem;
  if (psp == null) return const [];
  if (!isValidPositiveQuantity(command.hours)) return const [];
  final cap = _monthsPlayed(state) * _maxPspHoursPerMonth;
  if (psp.totalHoursTracked + command.hours > cap) return const [];
  return [PspTimeRecorded(hours: command.hours, timestamp: now)];
}

List<GameEvent> _pspRecordDefects(GameState state, PspRecordDefects command, int now) {
  final psp = state.pspSystem;
  if (psp == null) return const [];
  if (command.defects < 0 || command.loc <= 0) return const [];
  // Rolling-average defect rate: (existing + new measurement) / 2. Quality
  // drops by defect count, bounded 0-100.
  final newRate = (psp.defectRate + (command.defects * 1000) / command.loc) / 2;
  final newQuality = (psp.qualityScore - command.defects).clamp(0, 100).toDouble();
  return [
    PspDefectsRecorded(
      defects: command.defects,
      loc: command.loc,
      newDefectRate: newRate,
      newQualityScore: newQuality,
      timestamp: now,
    ),
  ];
}

List<GameEvent> _pspConsult(GameState state, int now, RandomSource random) {
  final psp = state.pspSystem;
  if (psp == null) return const [];
  if (psp.monthsSinceLastConsult < _pspConsultCooldownMonths) return const [];
  if (psp.productivityScore < _pspConsultMinProductivity) return const [];
  if (psp.qualityScore < _pspConsultMinQuality) return const [];
  final amount = randomInt(random, _pspConsultMinIncome, _pspConsultMaxIncome).toDouble();
  return [PspConsultingPaid(amount: amount, timestamp: now)];
}

String _uid(String prefix, RandomSource random) {
  final n = (random.nextDouble() * math.pow(36, 8)).floor();
  return '${prefix}_${n.toRadixString(36).padLeft(8, '0')}';
}

List<GameEvent> _buyStock(GameState state, BuyStock command, int now) {
  if (!isValidPositiveQuantity(command.shares)) return const [];
  final price = stockPrice(command.symbol, state.currentYear, state.currentMonth);
  if (price <= 0) return const [];
  final cost = command.shares * price;
  if (state.portfolio.cash < cost) return const [];
  return [
    StockPurchased(symbol: command.symbol, shares: command.shares, pricePerShare: price, timestamp: now),
  ];
}

List<GameEvent> _sellStock(GameState state, SellStock command, int now) {
  if (!isValidPositiveQuantity(command.shares)) return const [];
  final owned = state.portfolio.stocks[command.symbol] ?? 0;
  if (owned < command.shares) return const [];
  final price = stockPrice(command.symbol, state.currentYear, state.currentMonth);
  if (price <= 0) return const [];
  return [
    StockSold(symbol: command.symbol, shares: command.shares, pricePerShare: price, timestamp: now),
  ];
}

List<GameEvent> _buyCrypto(GameState state, BuyCrypto command, int now) {
  if (!isValidPositiveQuantity(command.units)) return const [];
  final price = cryptoPrice(command.symbol, state.currentYear, state.currentMonth);
  if (price <= 0) return const [];
  final fee = command.units * price * cryptoFeeRate;
  final cost = command.units * price + fee;
  if (state.portfolio.cash < cost) return const [];
  return [
    CryptoPurchased(symbol: command.symbol, units: command.units, pricePerUnit: price, fee: fee, timestamp: now),
  ];
}

List<GameEvent> _sellCrypto(GameState state, SellCrypto command, int now) {
  if (!isValidPositiveQuantity(command.units)) return const [];
  final owned = state.portfolio.crypto[command.symbol] ?? 0;
  if (owned < command.units) return const [];
  final price = cryptoPrice(command.symbol, state.currentYear, state.currentMonth);
  if (price <= 0) return const [];
  final fee = command.units * price * cryptoFeeRate;
  return [
    CryptoSold(symbol: command.symbol, units: command.units, pricePerUnit: price, fee: fee, timestamp: now),
  ];
}

List<GameEvent> _deposit(GameState state, Deposit command, int now) {
  if (!isValidPositiveQuantity(command.amount)) return const [];
  if (state.portfolio.cash < command.amount) return const [];
  return [BankDeposited(amount: command.amount, timestamp: now)];
}

List<GameEvent> _withdraw(GameState state, Withdraw command, int now) {
  if (!isValidPositiveQuantity(command.amount)) return const [];
  if (state.portfolio.bank < command.amount) return const [];
  return [BankWithdrawn(amount: command.amount, timestamp: now)];
}

List<GameEvent> _payLoanExtra(GameState state, PayLoanExtra command, int now) {
  if (!isValidPositiveQuantity(command.amount)) return const [];
  Loan? loan;
  for (final l in state.loans) {
    if (l.id == command.loanId) loan = l;
  }
  if (loan == null) return const [];
  if (state.portfolio.cash < command.amount) return const [];
  final principal = command.amount < loan.balance ? command.amount : loan.balance;
  final events = <GameEvent>[
    LoanExtraPaymentApplied(loanId: loan.id, principal: principal, timestamp: now),
  ];
  if (loan.balance - principal <= 0.005) {
    events.add(LoanCleared(loanId: loan.id, timestamp: now));
  }
  return events;
}

List<GameEvent> _buyCar(GameState state, BuyCar command, int now, RandomSource random) {
  final data = DataRepository.cars[command.catalogId];
  if (data == null) return const [];
  if (data.startYear != null && state.currentYear < data.startYear!) return const [];

  if (command.financed) {
    final downPayment = data.price * _defaultDownPaymentRate;
    if (state.portfolio.cash < downPayment) return const [];
    final financedAmount = data.price - downPayment;
    final loan = Loan(
      id: _uid('car_loan', random),
      kind: LoanKind.car,
      balance: financedAmount,
      annualRate: _carLoanRate,
      termMonths: _carLoanTermMonths,
      monthlyPayment: calculateMonthlyPayment(financedAmount, _carLoanRate, _carLoanTermMonths),
    );
    return [
      CarPurchased(
        carId: _uid('car', random),
        catalogId: command.catalogId,
        price: data.price,
        loan: loan,
        timestamp: now,
      ),
    ];
  }

  if (state.portfolio.cash < data.price) return const [];
  return [
    CarPurchased(
      carId: _uid('car', random),
      catalogId: command.catalogId,
      price: data.price,
      loan: null,
      timestamp: now,
    ),
  ];
}

List<GameEvent> _sellCar(GameState state, SellCar command, int now) {
  CarHolding? car;
  for (final c in state.cars) {
    if (c.id == command.carId) car = c;
  }
  if (car == null) return const [];
  final monthsOwned = monthsBetween(
    car.purchasedAt,
    YearMonth(year: state.currentYear, month: state.currentMonth),
  );
  final salePrice = carCurrentValue(car.purchasePrice, monthsOwned).roundToDouble();
  return [CarSold(carId: command.carId, salePrice: salePrice, timestamp: now)];
}

List<GameEvent> _buyProperty(GameState state, BuyProperty command, int now, RandomSource random) {
  final data = DataRepository.properties[command.propertyType]!;
  final price = data.basePrice;

  if (command.financed) {
    final downPayment = price * _defaultDownPaymentRate;
    if (state.portfolio.cash < downPayment) return const [];
    final financedAmount = price - downPayment;
    final loan = Loan(
      id: _uid('mortgage', random),
      kind: LoanKind.mortgage,
      balance: financedAmount,
      annualRate: _mortgageRate,
      termMonths: _mortgageTermMonths,
      monthlyPayment: calculateMonthlyPayment(financedAmount, _mortgageRate, _mortgageTermMonths),
    );
    return [
      PropertyPurchased(
        propertyId: _uid('prop', random),
        propertyType: command.propertyType,
        price: price,
        loan: loan,
        timestamp: now,
      ),
    ];
  }

  if (state.portfolio.cash < price) return const [];
  return [
    PropertyPurchased(
      propertyId: _uid('prop', random),
      propertyType: command.propertyType,
      price: price,
      loan: null,
      timestamp: now,
    ),
  ];
}

List<GameEvent> _sellProperty(GameState state, SellProperty command, int now) {
  PropertyHolding? property;
  for (final p in state.properties) {
    if (p.id == command.propertyId) property = p;
  }
  if (property == null) return const [];
  final monthsOwned = monthsBetween(
    property.purchasedAt,
    YearMonth(year: state.currentYear, month: state.currentMonth),
  );
  final data = DataRepository.properties[property.type]!;
  final salePrice =
      propertyCurrentValue(property.purchasePrice, monthsOwned, data.appreciationMultiplier).roundToDouble();
  return [PropertySold(propertyId: command.propertyId, salePrice: salePrice, timestamp: now)];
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
