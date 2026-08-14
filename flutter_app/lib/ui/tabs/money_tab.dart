import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/finance.dart';
import '../../domain/models/game_command.dart';
import '../../domain/models/loan.dart';
import '../../state/game_notifier.dart';
import '../format.dart';

const _loanIcons = {
  LoanKind.student: '🎓',
  LoanKind.car: '🚗',
  LoanKind.mortgage: '🏠',
};

class MoneyTab extends ConsumerStatefulWidget {
  const MoneyTab({super.key});

  @override
  ConsumerState<MoneyTab> createState() => _MoneyTabState();
}

class _MoneyTabState extends ConsumerState<MoneyTab> {
  double _amount = 500;
  double _extraAmount = 1000;

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(gameNotifierProvider);
    final disabled = state.gameOver != null;
    final netSalary = computeNetMonthlySalary(state.grossAnnual);
    final freeBudget = netSalary - state.fixedCosts;

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Cash & bank', style: Theme.of(context).textTheme.titleMedium),
                const SizedBox(height: 8),
                _StatRow(label: 'Cash', value: money(state.portfolio.cash)),
                _StatRow(label: 'Bank', value: money(state.portfolio.bank)),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: TextFormField(
                        initialValue: _amount.toStringAsFixed(0),
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(labelText: 'Amount', isDense: true),
                        onChanged: (v) => setState(() => _amount = double.tryParse(v) ?? _amount),
                      ),
                    ),
                    const SizedBox(width: 8),
                    FilledButton(
                      onPressed: disabled
                          ? null
                          : () => ref.read(gameNotifierProvider.notifier).dispatch(Deposit(amount: _amount)),
                      child: const Text('Deposit'),
                    ),
                    const SizedBox(width: 8),
                    OutlinedButton(
                      onPressed: disabled
                          ? null
                          : () => ref.read(gameNotifierProvider.notifier).dispatch(Withdraw(amount: _amount)),
                      child: const Text('Withdraw'),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Income & costs', style: Theme.of(context).textTheme.titleMedium),
                const SizedBox(height: 8),
                _StatRow(label: 'Gross annual salary', value: money(state.grossAnnual)),
                _StatRow(label: 'Net per month (after tax + health)', value: money(netSalary, sign: true)),
                _StatRow(label: 'Fixed costs per month', value: money(-state.fixedCosts, sign: true)),
                const Divider(),
                _StatRow(label: 'Free to invest / save', value: money(freeBudget, sign: true)),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Loans', style: Theme.of(context).textTheme.titleMedium),
                const SizedBox(height: 8),
                if (state.loans.isEmpty)
                  const Text('No active loans 🎉')
                else ...[
                  for (final loan in state.loans)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 6),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text('${_loanIcons[loan.kind] ?? '💳'} ${loan.kind.name}'),
                                Text(
                                  '${money(loan.balance)} @ ${(loan.annualRate * 100).toStringAsFixed(1)}% '
                                  '· ${money(loan.monthlyPayment)}/mo',
                                  style: Theme.of(context).textTheme.bodySmall,
                                ),
                              ],
                            ),
                          ),
                          FilledButton(
                            onPressed: disabled
                                ? null
                                : () => ref
                                    .read(gameNotifierProvider.notifier)
                                    .dispatch(PayLoanExtra(loanId: loan.id, amount: _extraAmount)),
                            child: Text('Pay ${money(_extraAmount)}'),
                          ),
                        ],
                      ),
                    ),
                  Row(
                    children: [
                      const Text('Extra payment: '),
                      Expanded(
                        child: TextFormField(
                          initialValue: _extraAmount.toStringAsFixed(0),
                          keyboardType: TextInputType.number,
                          decoration: const InputDecoration(isDense: true),
                          onChanged: (v) => setState(() => _extraAmount = double.tryParse(v) ?? _extraAmount),
                        ),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
        ),
        if (state.negativeCashStreak > 0) ...[
          const SizedBox(height: 12),
          Card(
            color: Theme.of(context).colorScheme.errorContainer,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Text(
                '⚠️ Cash is negative for ${state.negativeCashStreak} '
                'month${state.negativeCashStreak > 1 ? 's' : ''} in a row. '
                'Game ends at 6. Withdraw from bank or sell an asset.',
                style: TextStyle(color: Theme.of(context).colorScheme.onErrorContainer),
              ),
            ),
          ),
        ],
      ],
    );
  }
}

class _StatRow extends StatelessWidget {
  const _StatRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: Theme.of(context).textTheme.bodyMedium),
          Text(value, style: Theme.of(context).textTheme.titleMedium),
        ],
      ),
    );
  }
}
