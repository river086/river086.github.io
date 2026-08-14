import 'year_month.dart';

enum PropertyType { condo, sf, luxury }

class PropertyHolding {
  const PropertyHolding({
    required this.id,
    required this.type,
    required this.purchasePrice,
    required this.purchasedAt,
    this.loanId,
  });

  final String id;
  final PropertyType type;
  final double purchasePrice;
  final YearMonth purchasedAt;
  final String? loanId;
}
