import 'package:flutter_test/flutter_test.dart';
import 'package:simlifegame/domain/data_repository.dart';
import 'package:simlifegame/domain/models/year_month.dart';
import 'package:simlifegame/domain/pricing.dart';

void main() {
  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    await DataRepository.load();
  });

  group('pricing', () {
    test('stock price is deterministic across calls', () {
      expect(stockPrice('AAPL', 2000, 1), stockPrice('AAPL', 2000, 1));
    });

    test('stock price grows over time for positive trend', () {
      final start = stockPrice('MSFT', 2000, 1);
      final later = stockPrice('MSFT', 2010, 1);
      expect(later, greaterThan(start));
    });

    test('crypto returns 0 before its startYear', () {
      expect(cryptoPrice('BTC', 2005, 1), 0);
      expect(cryptoPrice('BTC', 2009, 1), greaterThan(0));
    });

    test('car value depreciates over time', () {
      expect(carCurrentValue(20000, 0), 20000);
      expect(carCurrentValue(20000, 12), lessThan(20000));
      expect(carCurrentValue(20000, 60), lessThan(carCurrentValue(20000, 12)));
    });

    test('property appreciation scales with appreciationMultiplier', () {
      // Regression guard for the property-appreciation bug: condo (0.6x),
      // single-family (1.0x), and luxury (1.8x) must NOT all appreciate at
      // the same rate.
      const purchasePrice = 100000.0;
      const months = 60;
      final condoValue = propertyCurrentValue(purchasePrice, months, 0.6);
      final sfValue = propertyCurrentValue(purchasePrice, months, 1.0);
      final luxuryValue = propertyCurrentValue(purchasePrice, months, 1.8);
      expect(condoValue, lessThan(sfValue));
      expect(sfValue, lessThan(luxuryValue));
    });

    test('monthsBetween computes whole-month differences', () {
      final from = YearMonth(year: 2000, month: 1);
      final to = YearMonth(year: 2001, month: 3);
      expect(monthsBetween(from, to), 14);
    });
  });
}
