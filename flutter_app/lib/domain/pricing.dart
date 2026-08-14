import 'dart:math' as math;

import 'data_repository.dart';
import 'models/year_month.dart';

// Deterministic monthly price derived from (base, trend, year, month) plus
// hard-coded crash multipliers -- no RNG, so prices are reproducible across
// replays and sessions. Spec calls for real Alpha Vantage/CoinGecko data;
// this approximation keeps the shape (growth + crash dips) without an
// external dependency.

const _firstYear = 2000;

int _monthOffset(int year, int month, [int fromYear = _firstYear]) {
  return (year - fromYear) * 12 + (month - 1);
}

double _crashMultiplier(int year, int month) {
  if (year == 2000 && month >= 3 && month <= 10) return 0.85; // dot-com
  if (year == 2008 && month >= 9 && month <= 12) return 0.75; // financial crisis
  if (year == 2020 && month >= 2 && month <= 4) return 0.80; // covid
  return 1.0;
}

double stockPrice(String symbol, int year, int month) {
  final data = DataRepository.stocks[symbol];
  if (data == null) return 0;
  final offset = _monthOffset(year, month);
  final grown = data.base * math.pow(1 + data.trend / 12, offset);
  return math.max(0.01, grown * _crashMultiplier(year, month));
}

double cryptoPrice(String symbol, int year, int month) {
  final data = DataRepository.cryptos[symbol];
  if (data == null) return 0;
  if (year < data.startYear) return 0;
  final offset = _monthOffset(year, month, data.startYear);
  final grown = data.base * math.pow(1 + data.trend / 12, offset);
  return math.max(0.001, grown * _crashMultiplier(year, month));
}

const cryptoFeeRate = 0.005;

const _carDepreciationPerMonth = 0.01;
const _propertyAppreciationPerMonth = 0.003;

double carCurrentValue(double purchasePrice, int monthsOwned) {
  return purchasePrice * math.pow(1 - _carDepreciationPerMonth, monthsOwned);
}

// Property appreciation scaled by the property type's appreciationMultiplier
// (condo 0.6x / sf 1.0x / luxury 1.8x) -- the TS port ignored this data-table
// field and applied a single flat rate to every property type.
double propertyCurrentValue(double purchasePrice, int monthsOwned, double appreciationMultiplier) {
  final monthlyRate = _propertyAppreciationPerMonth * appreciationMultiplier;
  return purchasePrice * math.pow(1 + monthlyRate, monthsOwned);
}

int monthsBetween(YearMonth from, YearMonth to) {
  return (to.year - from.year) * 12 + (to.month - from.month);
}
