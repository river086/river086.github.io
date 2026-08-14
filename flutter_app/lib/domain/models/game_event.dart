import 'loan.dart';
import 'property_holding.dart';
import 'year_snapshot.dart';

// Events: things that have happened. Stored in the append-only event log.
// Adding a new variant here breaks reduce()'s exhaustive switch at compile
// time — that's the design, not an inconvenience (mirrors the TS original).
sealed class GameEvent {
  const GameEvent();
  int get timestamp;
}

final class GameStarted extends GameEvent {
  const GameStarted({
    required this.profession,
    required this.startingSalary,
    required this.fixedCosts,
    required this.initialLoans,
    required this.timestamp,
  });
  final String profession;
  final double startingSalary;
  final double fixedCosts;
  final List<Loan> initialLoans;
  @override
  final int timestamp;
}

final class MonthAdvanced extends GameEvent {
  const MonthAdvanced({required this.timestamp});
  @override
  final int timestamp;
}

final class SalaryPaid extends GameEvent {
  const SalaryPaid({required this.gross, required this.net, required this.timestamp});
  final double gross;
  final double net;
  @override
  final int timestamp;
}

final class FixedCostsPaid extends GameEvent {
  const FixedCostsPaid({required this.amount, required this.timestamp});
  final double amount;
  @override
  final int timestamp;
}

final class LoanPaymentApplied extends GameEvent {
  const LoanPaymentApplied({
    required this.loanId,
    required this.interest,
    required this.principal,
    required this.timestamp,
  });
  final String loanId;
  final double interest;
  final double principal;
  @override
  final int timestamp;
}

final class LoanCleared extends GameEvent {
  const LoanCleared({required this.loanId, required this.timestamp});
  final String loanId;
  @override
  final int timestamp;
}

final class LoanExtraPaymentApplied extends GameEvent {
  const LoanExtraPaymentApplied({
    required this.loanId,
    required this.principal,
    required this.timestamp,
  });
  final String loanId;
  final double principal;
  @override
  final int timestamp;
}

final class EventCardDrawn extends GameEvent {
  const EventCardDrawn({
    required this.cardId,
    required this.description,
    required this.cashImpact,
    required this.happinessImpact,
    required this.cooldown,
    required this.timestamp,
  });
  final String cardId;
  final String description;
  final double cashImpact;
  final int happinessImpact;
  final int cooldown;
  @override
  final int timestamp;
}

final class RaiseApplied extends GameEvent {
  const RaiseApplied({required this.newAnnualSalary, required this.timestamp});
  final double newAnnualSalary;
  @override
  final int timestamp;
}

final class StockPurchased extends GameEvent {
  const StockPurchased({
    required this.symbol,
    required this.shares,
    required this.pricePerShare,
    required this.timestamp,
  });
  final String symbol;
  final double shares;
  final double pricePerShare;
  @override
  final int timestamp;
}

final class StockSold extends GameEvent {
  const StockSold({
    required this.symbol,
    required this.shares,
    required this.pricePerShare,
    required this.timestamp,
  });
  final String symbol;
  final double shares;
  final double pricePerShare;
  @override
  final int timestamp;
}

final class CryptoPurchased extends GameEvent {
  const CryptoPurchased({
    required this.symbol,
    required this.units,
    required this.pricePerUnit,
    required this.fee,
    required this.timestamp,
  });
  final String symbol;
  final double units;
  final double pricePerUnit;
  final double fee;
  @override
  final int timestamp;
}

final class CryptoSold extends GameEvent {
  const CryptoSold({
    required this.symbol,
    required this.units,
    required this.pricePerUnit,
    required this.fee,
    required this.timestamp,
  });
  final String symbol;
  final double units;
  final double pricePerUnit;
  final double fee;
  @override
  final int timestamp;
}

final class BankDeposited extends GameEvent {
  const BankDeposited({required this.amount, required this.timestamp});
  final double amount;
  @override
  final int timestamp;
}

final class BankWithdrawn extends GameEvent {
  const BankWithdrawn({required this.amount, required this.timestamp});
  final double amount;
  @override
  final int timestamp;
}

final class CarPurchased extends GameEvent {
  const CarPurchased({
    required this.carId,
    required this.catalogId,
    required this.price,
    required this.loan,
    required this.timestamp,
  });
  final String carId;
  final String catalogId;
  final double price;
  final Loan? loan;
  @override
  final int timestamp;
}

final class CarSold extends GameEvent {
  const CarSold({required this.carId, required this.salePrice, required this.timestamp});
  final String carId;
  final double salePrice;
  @override
  final int timestamp;
}

final class CarMaintenancePaid extends GameEvent {
  const CarMaintenancePaid({required this.carId, required this.amount, required this.timestamp});
  final String carId;
  final double amount;
  @override
  final int timestamp;
}

final class PropertyPurchased extends GameEvent {
  const PropertyPurchased({
    required this.propertyId,
    required this.propertyType,
    required this.price,
    required this.loan,
    required this.timestamp,
  });
  final String propertyId;
  final PropertyType propertyType;
  final double price;
  final Loan? loan;
  @override
  final int timestamp;
}

final class PropertySold extends GameEvent {
  const PropertySold({
    required this.propertyId,
    required this.salePrice,
    required this.timestamp,
  });
  final String propertyId;
  final double salePrice;
  @override
  final int timestamp;
}

final class PropertyMaintenancePaid extends GameEvent {
  const PropertyMaintenancePaid({
    required this.propertyId,
    required this.amount,
    required this.timestamp,
  });
  final String propertyId;
  final double amount;
  @override
  final int timestamp;
}

final class PropertyRentReceived extends GameEvent {
  const PropertyRentReceived({
    required this.propertyId,
    required this.amount,
    required this.timestamp,
  });
  final String propertyId;
  final double amount;
  @override
  final int timestamp;
}

final class PspProjectCreated extends GameEvent {
  const PspProjectCreated({required this.projectName, required this.timestamp});
  final String projectName;
  @override
  final int timestamp;
}

final class PspTaskAdded extends GameEvent {
  const PspTaskAdded({
    required this.title,
    required this.estimateHours,
    required this.timestamp,
  });
  final String title;
  final double estimateHours;
  @override
  final int timestamp;
}

final class PspTimeRecorded extends GameEvent {
  const PspTimeRecorded({required this.hours, required this.timestamp});
  final double hours;
  @override
  final int timestamp;
}

final class PspDefectsRecorded extends GameEvent {
  const PspDefectsRecorded({
    required this.defects,
    required this.loc,
    required this.newDefectRate,
    required this.newQualityScore,
    required this.timestamp,
  });
  final int defects;
  final int loc;
  final double newDefectRate;
  final double newQualityScore;
  @override
  final int timestamp;
}

final class PspConsultingPaid extends GameEvent {
  const PspConsultingPaid({required this.amount, required this.timestamp});
  final double amount;
  @override
  final int timestamp;
}

final class YearEnded extends GameEvent {
  const YearEnded({
    required this.snapshot,
    required this.newAchievements,
    required this.timestamp,
  });
  final YearSnapshot snapshot;
  final List<String> newAchievements;
  @override
  final int timestamp;
}

final class GameOver extends GameEvent {
  const GameOver({required this.reason, required this.timestamp});
  final String reason;
  @override
  final int timestamp;
}
