import 'package:simlifegame/domain/models/game_event.dart';
import 'package:simlifegame/domain/models/loan.dart';

GameStarted getMockGameStartedEvent({
  String profession = 'software_dev',
  double startingSalary = 100000,
  double fixedCosts = 3710,
  List<Loan>? initialLoans,
  int timestamp = 0,
}) {
  return GameStarted(
    profession: profession,
    startingSalary: startingSalary,
    fixedCosts: fixedCosts,
    initialLoans: initialLoans ??
        [
          const Loan(
            id: 'student_loan',
            kind: LoanKind.student,
            balance: 35000,
            annualRate: 0.05,
            termMonths: 120,
            monthlyPayment: 371.23,
          ),
        ],
    timestamp: timestamp,
  );
}

SalaryPaid getMockSalaryPaidEvent({
  double gross = 8333.33,
  double net = 5432.10,
  int timestamp = 0,
}) {
  return SalaryPaid(gross: gross, net: net, timestamp: timestamp);
}

EventCardDrawn getMockEventCardDrawnEvent({
  String cardId = 'travel_trip',
  String description = 'Weekend getaway',
  double cashImpact = 500,
  int happinessImpact = 8,
  int cooldown = 12,
  int timestamp = 0,
}) {
  return EventCardDrawn(
    cardId: cardId,
    description: description,
    cashImpact: cashImpact,
    happinessImpact: happinessImpact,
    cooldown: cooldown,
    timestamp: timestamp,
  );
}
