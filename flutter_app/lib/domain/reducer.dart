import 'package:intl/intl.dart';

import 'data_repository.dart';
import 'models/car_holding.dart';
import 'models/game_event.dart';
import 'models/game_over_info.dart';
import 'models/game_state.dart';
import 'models/loan.dart';
import 'models/log_entry.dart';
import 'models/property_holding.dart';
import 'models/psp_system.dart';
import 'models/year_month.dart';

const _recentLogSize = 12;
final _moneyFormat = NumberFormat('#,##0');

String _fmtMoney(double n) => '\$${_moneyFormat.format(n.round())}';

List<LogEntry> _pushLog(GameState state, LogEntry entry) {
  final next = [entry, ...state.recentLog];
  return next.length > _recentLogSize ? next.sublist(0, _recentLogSize) : next;
}

// Pure fold: GameState x GameEvent -> GameState. Never calls DateTime.now()
// or Random() — every event already carries whatever was rolled when it was
// created, so replaying the same log twice always yields the same state.
// The only external read is the static, immutable profession data table
// (GameStarted's usesPsp lookup), matching the TS original exactly.
GameState reduce(GameState state, GameEvent event) {
  return switch (event) {
    GameStarted() => () {
        final usesPsp = DataRepository.getProfession(event.profession)?.usesPsp == true;
        return state.copyWith(
          professionId: event.profession,
          grossAnnual: event.startingSalary,
          fixedCosts: event.fixedCosts,
          loans: event.initialLoans,
          hadStudentLoanAtStart: event.initialLoans.any((l) => l.kind == LoanKind.student),
          pspSystem: usesPsp ? PspSystem.initial : null,
          recentLog: _pushLog(
            state,
            LogEntry(
              timestamp: event.timestamp,
              text: 'Career begins at ${_fmtMoney(event.startingSalary)}/yr.'
                  '${usesPsp ? ' PSP enabled.' : ''}',
              kind: LogKind.info,
            ),
          ),
        );
      }(),
    MonthAdvanced() => () {
        final rollover = state.currentMonth == 12;
        final nextCooldowns = <String, int>{
          for (final e in state.eventCooldowns.entries)
            if (e.value > 1) e.key: e.value - 1,
        };
        final cashWentNegative = state.portfolio.cash < 0;
        return state.copyWith(
          currentMonth: rollover ? 1 : state.currentMonth + 1,
          currentYear: rollover ? state.currentYear + 1 : state.currentYear,
          ageYears: rollover ? state.ageYears + 1 : state.ageYears,
          negativeCashStreak: cashWentNegative ? state.negativeCashStreak + 1 : 0,
          eventCooldowns: nextCooldowns,
          pspSystem: state.pspSystem?.copyWith(
            monthsSinceLastConsult: state.pspSystem!.monthsSinceLastConsult + 1,
          ),
        );
      }(),
    SalaryPaid() => state.copyWith(
        portfolio: state.portfolio.copyWith(cash: state.portfolio.cash + event.net),
        recentLog: _pushLog(
          state,
          LogEntry(
            timestamp: event.timestamp,
            text: 'Salary +${_fmtMoney(event.net)} (gross ${_fmtMoney(event.gross)})',
            kind: LogKind.income,
          ),
        ),
      ),
    FixedCostsPaid() => state.copyWith(
        portfolio: state.portfolio.copyWith(cash: state.portfolio.cash - event.amount),
        recentLog: _pushLog(
          state,
          LogEntry(
            timestamp: event.timestamp,
            text: 'Fixed costs -${_fmtMoney(event.amount)}',
            kind: LogKind.expense,
          ),
        ),
      ),
    LoanPaymentApplied() => state.copyWith(
        portfolio: state.portfolio.copyWith(
          cash: state.portfolio.cash - (event.interest + event.principal),
        ),
        loans: [
          for (final loan in state.loans)
            if (loan.id == event.loanId)
              loan.copyWith(balance: loan.balance - event.principal)
            else
              loan,
        ],
      ),
    LoanCleared() => state.copyWith(
        loans: state.loans.where((l) => l.id != event.loanId).toList(),
        recentLog: _pushLog(
          state,
          LogEntry(
            timestamp: event.timestamp,
            text: 'Loan ${event.loanId} paid off!',
            kind: LogKind.info,
          ),
        ),
      ),
    LoanExtraPaymentApplied() => state.copyWith(
        portfolio: state.portfolio.copyWith(cash: state.portfolio.cash - event.principal),
        loans: [
          for (final loan in state.loans)
            if (loan.id == event.loanId)
              loan.copyWith(balance: loan.balance - event.principal)
            else
              loan,
        ],
        recentLog: _pushLog(
          state,
          LogEntry(
            timestamp: event.timestamp,
            text: 'Extra payment to ${event.loanId}: -${_fmtMoney(event.principal)}',
            kind: LogKind.expense,
          ),
        ),
      ),
    EventCardDrawn() => () {
        final happinessNext =
            (state.happiness + event.happinessImpact).clamp(0, 1000).toInt();
        return state.copyWith(
          portfolio: state.portfolio.copyWith(cash: state.portfolio.cash - event.cashImpact),
          happiness: happinessNext,
          eventCooldowns: {...state.eventCooldowns, event.cardId: event.cooldown},
          recentLog: _pushLog(
            state,
            LogEntry(
              timestamp: event.timestamp,
              text: '${event.description} '
                  '(${event.cashImpact >= 0 ? '-' : '+'}${_fmtMoney(event.cashImpact.abs())})',
              kind: LogKind.event,
            ),
          ),
        );
      }(),
    RaiseApplied() => state.copyWith(
        grossAnnual: event.newAnnualSalary,
        recentLog: _pushLog(
          state,
          LogEntry(
            timestamp: event.timestamp,
            text: 'Annual raise -> ${_fmtMoney(event.newAnnualSalary)}/yr',
            kind: LogKind.income,
          ),
        ),
      ),
    StockPurchased() => () {
        final cost = event.shares * event.pricePerShare;
        final owned = state.portfolio.stocks[event.symbol] ?? 0;
        return state.copyWith(
          portfolio: state.portfolio.copyWith(
            cash: state.portfolio.cash - cost,
            stocks: {...state.portfolio.stocks, event.symbol: owned + event.shares},
          ),
          recentLog: _pushLog(
            state,
            LogEntry(
              timestamp: event.timestamp,
              text: 'Bought ${event.shares} ${event.symbol} @ ${_fmtMoney(event.pricePerShare)}',
              kind: LogKind.expense,
            ),
          ),
        );
      }(),
    StockSold() => () {
        final proceeds = event.shares * event.pricePerShare;
        final owned = state.portfolio.stocks[event.symbol] ?? 0;
        final remaining = owned - event.shares;
        final nextStocks = {...state.portfolio.stocks};
        if (remaining > 0) {
          nextStocks[event.symbol] = remaining;
        } else {
          nextStocks.remove(event.symbol);
        }
        return state.copyWith(
          portfolio: state.portfolio.copyWith(cash: state.portfolio.cash + proceeds, stocks: nextStocks),
          recentLog: _pushLog(
            state,
            LogEntry(
              timestamp: event.timestamp,
              text: 'Sold ${event.shares} ${event.symbol} @ ${_fmtMoney(event.pricePerShare)}',
              kind: LogKind.income,
            ),
          ),
        );
      }(),
    CryptoPurchased() => () {
        final cost = event.units * event.pricePerUnit + event.fee;
        final owned = state.portfolio.crypto[event.symbol] ?? 0;
        return state.copyWith(
          portfolio: state.portfolio.copyWith(
            cash: state.portfolio.cash - cost,
            crypto: {...state.portfolio.crypto, event.symbol: owned + event.units},
          ),
          recentLog: _pushLog(
            state,
            LogEntry(
              timestamp: event.timestamp,
              text: 'Bought ${event.units} ${event.symbol} @ ${_fmtMoney(event.pricePerUnit)} '
                  '(fee ${_fmtMoney(event.fee)})',
              kind: LogKind.expense,
            ),
          ),
        );
      }(),
    CryptoSold() => () {
        final proceeds = event.units * event.pricePerUnit - event.fee;
        final owned = state.portfolio.crypto[event.symbol] ?? 0;
        final remaining = owned - event.units;
        final nextCrypto = {...state.portfolio.crypto};
        if (remaining > 0) {
          nextCrypto[event.symbol] = remaining;
        } else {
          nextCrypto.remove(event.symbol);
        }
        return state.copyWith(
          portfolio: state.portfolio.copyWith(cash: state.portfolio.cash + proceeds, crypto: nextCrypto),
          recentLog: _pushLog(
            state,
            LogEntry(
              timestamp: event.timestamp,
              text: 'Sold ${event.units} ${event.symbol} @ ${_fmtMoney(event.pricePerUnit)}',
              kind: LogKind.income,
            ),
          ),
        );
      }(),
    BankDeposited() => state.copyWith(
        portfolio: state.portfolio.copyWith(
          cash: state.portfolio.cash - event.amount,
          bank: state.portfolio.bank + event.amount,
        ),
        recentLog: _pushLog(
          state,
          LogEntry(
            timestamp: event.timestamp,
            text: 'Deposited ${_fmtMoney(event.amount)} to bank',
            kind: LogKind.info,
          ),
        ),
      ),
    BankWithdrawn() => state.copyWith(
        portfolio: state.portfolio.copyWith(
          cash: state.portfolio.cash + event.amount,
          bank: state.portfolio.bank - event.amount,
        ),
        recentLog: _pushLog(
          state,
          LogEntry(
            timestamp: event.timestamp,
            text: 'Withdrew ${_fmtMoney(event.amount)} from bank',
            kind: LogKind.info,
          ),
        ),
      ),
    CarPurchased() => () {
        final loans = event.loan != null ? [...state.loans, event.loan!] : state.loans;
        final cash = event.loan != null
            ? state.portfolio.cash - (event.price - event.loan!.balance)
            : state.portfolio.cash - event.price;
        final holding = CarHolding(
          id: event.carId,
          catalogId: event.catalogId,
          purchasePrice: event.price,
          purchasedAt: YearMonth(year: state.currentYear, month: state.currentMonth),
          loanId: event.loan?.id,
        );
        return state.copyWith(
          loans: loans,
          cars: [...state.cars, holding],
          portfolio: state.portfolio.copyWith(cash: cash),
          recentLog: _pushLog(
            state,
            LogEntry(
              timestamp: event.timestamp,
              text: 'Bought ${event.catalogId}${event.loan != null ? ' (financed)' : ''}',
              kind: LogKind.expense,
            ),
          ),
        );
      }(),
    CarSold() => () {
        CarHolding? car;
        for (final c in state.cars) {
          if (c.id == event.carId) car = c;
        }
        var cash = state.portfolio.cash + event.salePrice;
        var loans = state.loans;
        if (car?.loanId != null) {
          Loan? loan;
          for (final l in state.loans) {
            if (l.id == car!.loanId) loan = l;
          }
          if (loan != null) {
            cash -= loan.balance;
            loans = state.loans.where((l) => l.id != car!.loanId).toList();
          }
        }
        return state.copyWith(
          cars: state.cars.where((c) => c.id != event.carId).toList(),
          loans: loans,
          portfolio: state.portfolio.copyWith(cash: cash),
          recentLog: _pushLog(
            state,
            LogEntry(
              timestamp: event.timestamp,
              text: 'Sold car for ${_fmtMoney(event.salePrice)}',
              kind: LogKind.income,
            ),
          ),
        );
      }(),
    CarMaintenancePaid() => state.copyWith(
        portfolio: state.portfolio.copyWith(cash: state.portfolio.cash - event.amount),
      ),
    PropertyPurchased() => () {
        final loans = event.loan != null ? [...state.loans, event.loan!] : state.loans;
        final cash = event.loan != null
            ? state.portfolio.cash - (event.price - event.loan!.balance)
            : state.portfolio.cash - event.price;
        final holding = PropertyHolding(
          id: event.propertyId,
          type: event.propertyType,
          purchasePrice: event.price,
          purchasedAt: YearMonth(year: state.currentYear, month: state.currentMonth),
          loanId: event.loan?.id,
        );
        return state.copyWith(
          loans: loans,
          properties: [...state.properties, holding],
          portfolio: state.portfolio.copyWith(cash: cash),
          recentLog: _pushLog(
            state,
            LogEntry(
              timestamp: event.timestamp,
              text: 'Bought ${event.propertyType.name}${event.loan != null ? ' (mortgage)' : ''}',
              kind: LogKind.expense,
            ),
          ),
        );
      }(),
    PropertySold() => () {
        PropertyHolding? property;
        for (final p in state.properties) {
          if (p.id == event.propertyId) property = p;
        }
        var cash = state.portfolio.cash + event.salePrice;
        var loans = state.loans;
        if (property?.loanId != null) {
          Loan? loan;
          for (final l in state.loans) {
            if (l.id == property!.loanId) loan = l;
          }
          if (loan != null) {
            cash -= loan.balance;
            loans = state.loans.where((l) => l.id != property!.loanId).toList();
          }
        }
        return state.copyWith(
          properties: state.properties.where((p) => p.id != event.propertyId).toList(),
          loans: loans,
          portfolio: state.portfolio.copyWith(cash: cash),
          recentLog: _pushLog(
            state,
            LogEntry(
              timestamp: event.timestamp,
              text: 'Sold property for ${_fmtMoney(event.salePrice)}',
              kind: LogKind.income,
            ),
          ),
        );
      }(),
    PropertyMaintenancePaid() => state.copyWith(
        portfolio: state.portfolio.copyWith(cash: state.portfolio.cash - event.amount),
      ),
    PropertyRentReceived() => state.copyWith(
        portfolio: state.portfolio.copyWith(cash: state.portfolio.cash + event.amount),
      ),
    PspProjectCreated() => state.pspSystem == null
        ? state
        : state.copyWith(
            pspSystem: state.pspSystem!.copyWith(totalProjects: state.pspSystem!.totalProjects + 1),
            recentLog: _pushLog(
              state,
              LogEntry(
                timestamp: event.timestamp,
                text: 'PSP project "${event.projectName}" created',
                kind: LogKind.info,
              ),
            ),
          ),
    PspTaskAdded() => state.pspSystem == null
        ? state
        : state.copyWith(
            pspSystem: state.pspSystem!.copyWith(totalTasks: state.pspSystem!.totalTasks + 1),
            recentLog: _pushLog(
              state,
              LogEntry(
                timestamp: event.timestamp,
                text: 'PSP task "${event.title}" added (${event.estimateHours}h)',
                kind: LogKind.info,
              ),
            ),
          ),
    PspTimeRecorded() => state.pspSystem == null
        ? state
        : state.copyWith(
            pspSystem: state.pspSystem!.copyWith(
              totalHoursTracked: state.pspSystem!.totalHoursTracked + event.hours,
              productivityScore:
                  (state.pspSystem!.productivityScore + event.hours * 0.5).clamp(0, 100).toDouble(),
            ),
            recentLog: _pushLog(
              state,
              LogEntry(
                timestamp: event.timestamp,
                text: 'Logged ${event.hours}h PSP time',
                kind: LogKind.info,
              ),
            ),
          ),
    PspDefectsRecorded() => state.pspSystem == null
        ? state
        : state.copyWith(
            pspSystem: state.pspSystem!.copyWith(
              qualityScore: event.newQualityScore,
              defectRate: event.newDefectRate,
            ),
            recentLog: _pushLog(
              state,
              LogEntry(
                timestamp: event.timestamp,
                text: '${event.defects} defects/${event.loc} LOC -> '
                    'quality ${event.newQualityScore.toStringAsFixed(0)}, '
                    'rate ${event.newDefectRate.toStringAsFixed(1)}',
                kind: LogKind.warning,
              ),
            ),
          ),
    PspConsultingPaid() => state.pspSystem == null
        ? state
        : state.copyWith(
            portfolio: state.portfolio.copyWith(cash: state.portfolio.cash + event.amount),
            pspSystem: state.pspSystem!.copyWith(
              consultingIncome: state.pspSystem!.consultingIncome + event.amount,
              monthsSinceLastConsult: 0,
            ),
            recentLog: _pushLog(
              state,
              LogEntry(
                timestamp: event.timestamp,
                text: 'PSP consulting +${_fmtMoney(event.amount)}',
                kind: LogKind.income,
              ),
            ),
          ),
    YearEnded() => state.copyWith(
        yearHistory: [...state.yearHistory, event.snapshot],
        achievements: [...state.achievements, ...event.newAchievements],
        recentLog: event.newAchievements.isNotEmpty
            ? _pushLog(
                state,
                LogEntry(
                  timestamp: event.timestamp,
                  text: '${event.newAchievements.length} new achievement'
                      '${event.newAchievements.length > 1 ? 's' : ''}',
                  kind: LogKind.info,
                ),
              )
            : state.recentLog,
      ),
    GameOver() => state.copyWith(
        gameOver: GameOverInfo(reason: event.reason),
        recentLog: _pushLog(
          state,
          LogEntry(
            timestamp: event.timestamp,
            text: 'GAME OVER -- ${event.reason}',
            kind: LogKind.gameover,
          ),
        ),
      ),
  };
}
