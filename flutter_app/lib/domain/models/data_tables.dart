// Plain data-table records loaded once from JSON assets at startup.
// Never persisted, never copied — no freezed needed here.

class StudentLoanTerms {
  const StudentLoanTerms({
    required this.principal,
    required this.annualRate,
    required this.termMonths,
  });

  factory StudentLoanTerms.fromJson(Map<String, dynamic> json) => StudentLoanTerms(
        principal: (json['principal'] as num).toDouble(),
        annualRate: (json['annualRate'] as num).toDouble(),
        termMonths: json['termMonths'] as int,
      );

  final double principal;
  final double annualRate;
  final int termMonths;
}

class ProfessionFixedCosts {
  const ProfessionFixedCosts({required this.food, required this.housing});

  factory ProfessionFixedCosts.fromJson(Map<String, dynamic> json) => ProfessionFixedCosts(
        food: (json['food'] as num).toDouble(),
        housing: (json['housing'] as num).toDouble(),
      );

  final double food;
  final double housing;
}

class ProfessionData {
  const ProfessionData({
    required this.title,
    required this.minSalary,
    required this.maxSalary,
    required this.raise,
    required this.studentLoan,
    required this.fixedCosts,
    required this.usesPsp,
  });

  factory ProfessionData.fromJson(Map<String, dynamic> json) {
    final salaryRange = (json['salaryRange'] as List<dynamic>).cast<num>();
    return ProfessionData(
      title: json['title'] as String,
      minSalary: salaryRange[0].toDouble(),
      maxSalary: salaryRange[1].toDouble(),
      raise: (json['raise'] as num).toDouble(),
      studentLoan: StudentLoanTerms.fromJson(json['studentLoan'] as Map<String, dynamic>),
      fixedCosts: ProfessionFixedCosts.fromJson(json['fixedCosts'] as Map<String, dynamic>),
      usesPsp: json['usesPsp'] as bool? ?? false,
    );
  }

  final String title;
  final double minSalary;
  final double maxSalary;
  final double raise;
  final StudentLoanTerms studentLoan;
  final ProfessionFixedCosts fixedCosts;
  final bool usesPsp;
}

class EventCardEffects {
  const EventCardEffects({this.happiness});

  factory EventCardEffects.fromJson(Map<String, dynamic> json) => EventCardEffects(
        happiness: json['happiness'] as int?,
      );

  final int? happiness;
}

class EventCard {
  const EventCard({
    required this.id,
    required this.category,
    required this.weight,
    required this.cooldown,
    required this.minCost,
    required this.maxCost,
    required this.effects,
    required this.description,
    required this.detailedDescription,
  });

  factory EventCard.fromJson(Map<String, dynamic> json) {
    final costRange = (json['costRange'] as List<dynamic>).cast<num>();
    return EventCard(
      id: json['id'] as String,
      category: json['category'] as String,
      weight: (json['weight'] as num).toDouble(),
      cooldown: json['cooldown'] as int,
      minCost: costRange[0].toDouble(),
      maxCost: costRange[1].toDouble(),
      effects: EventCardEffects.fromJson(json['effects'] as Map<String, dynamic>),
      description: json['description'] as String,
      detailedDescription: json['detailedDescription'] as String,
    );
  }

  final String id;
  final String category;
  final double weight;
  final int cooldown;
  final double minCost;
  final double maxCost;
  final EventCardEffects effects;
  final String description;
  final String detailedDescription;
}

class StockData {
  const StockData({
    required this.name,
    required this.sector,
    required this.base,
    required this.trend,
  });

  factory StockData.fromJson(Map<String, dynamic> json) => StockData(
        name: json['name'] as String,
        sector: json['sector'] as String,
        base: (json['base'] as num).toDouble(),
        trend: (json['trend'] as num).toDouble(),
      );

  final String name;
  final String sector;
  final double base;
  final double trend;
}

class CryptoData {
  const CryptoData({
    required this.name,
    required this.base,
    required this.trend,
    required this.startYear,
  });

  factory CryptoData.fromJson(Map<String, dynamic> json) => CryptoData(
        name: json['name'] as String,
        base: (json['base'] as num).toDouble(),
        trend: (json['trend'] as num).toDouble(),
        startYear: json['startYear'] as int,
      );

  final String name;
  final double base;
  final double trend;
  final int startYear;
}

class CarData {
  const CarData({
    required this.name,
    required this.price,
    required this.maintenance,
    this.startYear,
  });

  factory CarData.fromJson(Map<String, dynamic> json) => CarData(
        name: json['name'] as String,
        price: (json['price'] as num).toDouble(),
        maintenance: (json['maintenance'] as num).toDouble(),
        startYear: json['startYear'] as int?,
      );

  final String name;
  final double price;
  final double maintenance;
  final int? startYear;
}

class PropertyData {
  const PropertyData({
    required this.name,
    required this.basePrice,
    required this.monthlyRent,
    required this.monthlyMaintenance,
    required this.appreciationMultiplier,
  });

  factory PropertyData.fromJson(Map<String, dynamic> json) => PropertyData(
        name: json['name'] as String,
        basePrice: (json['basePrice'] as num).toDouble(),
        monthlyRent: (json['monthlyRent'] as num).toDouble(),
        monthlyMaintenance: (json['monthlyMaintenance'] as num).toDouble(),
        appreciationMultiplier: (json['appreciationMultiplier'] as num).toDouble(),
      );

  final String name;
  final double basePrice;
  final double monthlyRent;
  final double monthlyMaintenance;
  final double appreciationMultiplier;
}
