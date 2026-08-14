import 'models/game_state.dart';
import 'models/loan.dart';

// Checked at year-end. Ordered roughly by when they typically unlock.
class MilestoneDef {
  const MilestoneDef({
    required this.id,
    required this.emoji,
    required this.label,
    required this.test,
  });

  final String id;
  final String emoji;
  final String label;
  final bool Function(GameState state, double netWorth) test;
}

final List<MilestoneDef> milestones = [
  MilestoneDef(id: 'first_car', emoji: '🚗', label: 'Bought your first car', test: (s, _) => s.cars.isNotEmpty),
  MilestoneDef(id: 'first_10k', emoji: '💰', label: 'First \$10K net worth', test: (_, nw) => nw >= 10000),
  MilestoneDef(id: 'first_25k', emoji: '💵', label: '\$25K net worth', test: (_, nw) => nw >= 25000),
  MilestoneDef(
    id: 'paid_student_loan',
    emoji: '🎓',
    label: 'Paid off student loan',
    // Keyed on hadStudentLoanAtStart (recorded once, at GameStarted) rather
    // than "current loan list has no student entry" -- otherwise a
    // profession that never had a student loan earns this immediately.
    test: (s, _) => s.hadStudentLoanAtStart && !s.loans.any((l) => l.kind == LoanKind.student),
  ),
  MilestoneDef(id: 'first_property', emoji: '🏠', label: 'Bought your first home', test: (s, _) => s.properties.isNotEmpty),
  MilestoneDef(id: 'first_100k', emoji: '🏆', label: 'First \$100K net worth', test: (_, nw) => nw >= 100000),
  MilestoneDef(id: 'first_stock', emoji: '📈', label: 'First stock purchase', test: (s, _) => s.portfolio.stocks.isNotEmpty),
  MilestoneDef(id: 'first_crypto', emoji: '🪙', label: 'First crypto purchase', test: (s, _) => s.portfolio.crypto.isNotEmpty),
  MilestoneDef(id: 'bank_5k', emoji: '🏦', label: '\$5K in the bank', test: (s, _) => s.portfolio.bank >= 5000),
  MilestoneDef(id: 'happiness_500', emoji: '😊', label: 'Happiness hit 500', test: (s, _) => s.happiness >= 500),
  MilestoneDef(id: 'half_million', emoji: '💎', label: 'Half-millionaire', test: (_, nw) => nw >= 500000),
  MilestoneDef(id: 'millionaire', emoji: '👑', label: 'Millionaire!', test: (_, nw) => nw >= 1000000),
];

List<String> checkNewAchievements(GameState state, double netWorth, List<String> alreadyAchieved) {
  final earned = <String>[];
  for (final m in milestones) {
    if (alreadyAchieved.contains(m.id)) continue;
    if (m.test(state, netWorth)) earned.add(m.id);
  }
  return earned;
}

MilestoneDef? milestoneById(String id) {
  for (final m in milestones) {
    if (m.id == id) return m;
  }
  return null;
}
