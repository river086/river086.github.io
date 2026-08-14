import 'package:simlifegame/domain/models/car_holding.dart';
import 'package:simlifegame/domain/models/game_over_info.dart';
import 'package:simlifegame/domain/models/game_state.dart';
import 'package:simlifegame/domain/models/loan.dart';
import 'package:simlifegame/domain/models/log_entry.dart';
import 'package:simlifegame/domain/models/portfolio.dart';
import 'package:simlifegame/domain/models/property_holding.dart';
import 'package:simlifegame/domain/models/psp_system.dart';
import 'package:simlifegame/domain/models/year_snapshot.dart';

GameState getMockGameState({
  int? ageYears,
  int? currentYear,
  int? currentMonth,
  String? professionId,
  double? grossAnnual,
  double? fixedCosts,
  int? happiness,
  int? negativeCashStreak,
  bool? hadStudentLoanAtStart,
  List<Loan>? loans,
  List<CarHolding>? cars,
  List<PropertyHolding>? properties,
  Portfolio? portfolio,
  PspSystem? pspSystem,
  Map<String, int>? eventCooldowns,
  List<LogEntry>? recentLog,
  List<YearSnapshot>? yearHistory,
  List<String>? achievements,
  GameOverInfo? gameOver,
}) {
  return GameState.initial.copyWith(
    ageYears: ageYears ?? GameState.initial.ageYears,
    currentYear: currentYear ?? GameState.initial.currentYear,
    currentMonth: currentMonth ?? GameState.initial.currentMonth,
    professionId: professionId ?? GameState.initial.professionId,
    grossAnnual: grossAnnual ?? GameState.initial.grossAnnual,
    fixedCosts: fixedCosts ?? GameState.initial.fixedCosts,
    happiness: happiness ?? GameState.initial.happiness,
    negativeCashStreak: negativeCashStreak ?? GameState.initial.negativeCashStreak,
    hadStudentLoanAtStart: hadStudentLoanAtStart ?? GameState.initial.hadStudentLoanAtStart,
    loans: loans ?? GameState.initial.loans,
    cars: cars ?? GameState.initial.cars,
    properties: properties ?? GameState.initial.properties,
    portfolio: portfolio ?? GameState.initial.portfolio,
    pspSystem: pspSystem ?? GameState.initial.pspSystem,
    eventCooldowns: eventCooldowns ?? GameState.initial.eventCooldowns,
    recentLog: recentLog ?? GameState.initial.recentLog,
    yearHistory: yearHistory ?? GameState.initial.yearHistory,
    achievements: achievements ?? GameState.initial.achievements,
    gameOver: gameOver ?? GameState.initial.gameOver,
  );
}
