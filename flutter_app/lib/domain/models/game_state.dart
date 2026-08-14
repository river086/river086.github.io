import 'car_holding.dart';
import 'game_over_info.dart';
import 'loan.dart';
import 'log_entry.dart';
import 'portfolio.dart';
import 'property_holding.dart';
import 'psp_system.dart';
import 'year_snapshot.dart';

class GameState {
  const GameState({
    required this.ageYears,
    required this.currentYear,
    required this.currentMonth,
    this.professionId,
    required this.grossAnnual,
    required this.fixedCosts,
    required this.happiness,
    required this.negativeCashStreak,
    required this.hadStudentLoanAtStart,
    required this.loans,
    required this.cars,
    required this.properties,
    required this.portfolio,
    this.pspSystem,
    required this.eventCooldowns,
    required this.recentLog,
    required this.yearHistory,
    required this.achievements,
    this.gameOver,
  });

  static const initial = GameState(
    ageYears: 24,
    currentYear: 2000,
    currentMonth: 1,
    professionId: null,
    grossAnnual: 0,
    fixedCosts: 0,
    happiness: 100,
    negativeCashStreak: 0,
    hadStudentLoanAtStart: false,
    loans: [],
    cars: [],
    properties: [],
    portfolio: Portfolio.initial,
    pspSystem: null,
    eventCooldowns: {},
    recentLog: [],
    yearHistory: [],
    achievements: [],
    gameOver: null,
  );

  final int ageYears;
  final int currentYear;
  final int currentMonth;
  final String? professionId;
  final double grossAnnual;
  final double fixedCosts;
  final int happiness;
  final int negativeCashStreak;
  // Set from GameStarted's payload; never derived from the current loan
  // list, so achievements keyed on "ever had a loan" survive it being paid
  // off (fixes the TS port's paid_student_loan bug).
  final bool hadStudentLoanAtStart;
  final List<Loan> loans;
  final List<CarHolding> cars;
  final List<PropertyHolding> properties;
  final Portfolio portfolio;
  final PspSystem? pspSystem;
  final Map<String, int> eventCooldowns;
  final List<LogEntry> recentLog;
  final List<YearSnapshot> yearHistory;
  final List<String> achievements;
  final GameOverInfo? gameOver;

  // Nullable fields (professionId, pspSystem, gameOver) fall back to the
  // current value when omitted, same as every other field -- there is no
  // reducer case that needs to reset an already-non-null value of these
  // back to null, so this never needs an explicit "clear" sentinel.
  GameState copyWith({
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
  }) =>
      GameState(
        ageYears: ageYears ?? this.ageYears,
        currentYear: currentYear ?? this.currentYear,
        currentMonth: currentMonth ?? this.currentMonth,
        professionId: professionId ?? this.professionId,
        grossAnnual: grossAnnual ?? this.grossAnnual,
        fixedCosts: fixedCosts ?? this.fixedCosts,
        happiness: happiness ?? this.happiness,
        negativeCashStreak: negativeCashStreak ?? this.negativeCashStreak,
        hadStudentLoanAtStart: hadStudentLoanAtStart ?? this.hadStudentLoanAtStart,
        loans: loans ?? this.loans,
        cars: cars ?? this.cars,
        properties: properties ?? this.properties,
        portfolio: portfolio ?? this.portfolio,
        pspSystem: pspSystem ?? this.pspSystem,
        eventCooldowns: eventCooldowns ?? this.eventCooldowns,
        recentLog: recentLog ?? this.recentLog,
        yearHistory: yearHistory ?? this.yearHistory,
        achievements: achievements ?? this.achievements,
        gameOver: gameOver ?? this.gameOver,
      );
}
