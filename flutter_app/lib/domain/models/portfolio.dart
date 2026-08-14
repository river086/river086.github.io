class Portfolio {
  const Portfolio({
    required this.cash,
    required this.bank,
    required this.stocks,
    required this.bonds,
    required this.crypto,
  });

  static const initial = Portfolio(cash: 500, bank: 0, stocks: {}, bonds: {}, crypto: {});

  final double cash;
  final double bank;
  final Map<String, double> stocks;
  final Map<String, double> bonds;
  final Map<String, double> crypto;

  Portfolio copyWith({
    double? cash,
    double? bank,
    Map<String, double>? stocks,
    Map<String, double>? bonds,
    Map<String, double>? crypto,
  }) =>
      Portfolio(
        cash: cash ?? this.cash,
        bank: bank ?? this.bank,
        stocks: stocks ?? this.stocks,
        bonds: bonds ?? this.bonds,
        crypto: crypto ?? this.crypto,
      );
}
