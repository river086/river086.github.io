enum LoanKind { student, car, mortgage }

class Loan {
  const Loan({
    required this.id,
    required this.kind,
    required this.balance,
    required this.annualRate,
    required this.termMonths,
    required this.monthlyPayment,
  });

  final String id;
  final LoanKind kind;
  final double balance;
  final double annualRate;
  final int termMonths;
  final double monthlyPayment;

  Loan copyWith({double? balance}) => Loan(
        id: id,
        kind: kind,
        balance: balance ?? this.balance,
        annualRate: annualRate,
        termMonths: termMonths,
        monthlyPayment: monthlyPayment,
      );
}
