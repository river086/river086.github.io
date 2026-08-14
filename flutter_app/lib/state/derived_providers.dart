import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../domain/data_repository.dart';
import '../domain/finance.dart';
import '../domain/pricing.dart';
import '../domain/models/year_month.dart';
import 'game_notifier.dart';

// One provider per TS createMemo() in game-store.ts. Riverpod's own
// dependency graph gives the same memoization -- each of these only
// recomputes when gameNotifierProvider's value actually changes identity.

final stockValueProvider = Provider<double>((ref) {
  final state = ref.watch(gameNotifierProvider);
  var total = 0.0;
  for (final entry in state.portfolio.stocks.entries) {
    total += entry.value * stockPrice(entry.key, state.currentYear, state.currentMonth);
  }
  return total;
});

final cryptoValueProvider = Provider<double>((ref) {
  final state = ref.watch(gameNotifierProvider);
  var total = 0.0;
  for (final entry in state.portfolio.crypto.entries) {
    total += entry.value * cryptoPrice(entry.key, state.currentYear, state.currentMonth);
  }
  return total;
});

final carValueProvider = Provider<double>((ref) {
  final state = ref.watch(gameNotifierProvider);
  final now = YearMonth(year: state.currentYear, month: state.currentMonth);
  var total = 0.0;
  for (final car in state.cars) {
    final months = monthsBetween(car.purchasedAt, now);
    total += carCurrentValue(car.purchasePrice, months);
  }
  return total;
});

final propertyValueProvider = Provider<double>((ref) {
  final state = ref.watch(gameNotifierProvider);
  final now = YearMonth(year: state.currentYear, month: state.currentMonth);
  var total = 0.0;
  for (final property in state.properties) {
    final months = monthsBetween(property.purchasedAt, now);
    final data = DataRepository.properties[property.type]!;
    total += propertyCurrentValue(property.purchasePrice, months, data.appreciationMultiplier);
  }
  return total;
});

final totalLoansProvider = Provider<double>((ref) {
  final state = ref.watch(gameNotifierProvider);
  return state.loans.fold<double>(0, (sum, l) => sum + l.balance);
});

final monthlyLoanPaymentsProvider = Provider<double>((ref) {
  final state = ref.watch(gameNotifierProvider);
  return state.loans.fold<double>(0, (sum, l) {
    final breakdown = loanPaymentBreakdown(l);
    return sum + breakdown.interest + breakdown.principal;
  });
});

final netWorthProvider = Provider<double>((ref) {
  final state = ref.watch(gameNotifierProvider);
  return state.portfolio.cash +
      state.portfolio.bank +
      ref.watch(stockValueProvider) +
      ref.watch(cryptoValueProvider) +
      ref.watch(carValueProvider) +
      ref.watch(propertyValueProvider) -
      ref.watch(totalLoansProvider);
});
