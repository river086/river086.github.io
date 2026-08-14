import 'year_month.dart';

class CarHolding {
  const CarHolding({
    required this.id,
    required this.catalogId,
    required this.purchasePrice,
    required this.purchasedAt,
    this.loanId,
  });

  final String id;
  final String catalogId;
  final double purchasePrice;
  final YearMonth purchasedAt;
  final String? loanId;
}
