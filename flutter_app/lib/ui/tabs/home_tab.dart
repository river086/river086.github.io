import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/finance.dart';
import '../../domain/models/game_command.dart';
import '../../state/derived_providers.dart';
import '../../state/game_notifier.dart';
import '../../state/realtime_timer_notifier.dart';
import '../../state/ui_state.dart';
import '../format.dart';

class HomeTab extends ConsumerWidget {
  const HomeTab({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(gameNotifierProvider);
    final netWorth = ref.watch(netWorthProvider);
    final monthlyLoanPayments = ref.watch(monthlyLoanPaymentsProvider);
    final realtimeMode = ref.watch(realtimeModeProvider);
    final monthProgress = ref.watch(monthProgressProvider);
    final disabled = state.gameOver != null;

    final previewSalary = computeNetMonthlySalary(state.grossAnnual);
    final previewTotalOut = state.fixedCosts + monthlyLoanPayments;
    final previewNet = previewSalary - previewTotalOut;

    double? nwTrend;
    if (state.yearHistory.isNotEmpty) {
      nwTrend = netWorth - state.yearHistory.last.netWorth;
    }

    void toggleRealtime() {
      final next = !realtimeMode;
      ref.read(realtimeModeProvider.notifier).set(next);
      final timer = ref.read(realtimeTimerNotifierProvider.notifier);
      if (next) {
        timer.start();
      } else {
        timer.stop();
      }
    }

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('CASH', style: Theme.of(context).textTheme.labelMedium),
                Text(
                  money(state.portfolio.cash),
                  style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                        color: state.portfolio.cash < 0 ? Theme.of(context).colorScheme.error : null,
                      ),
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    Text('Net worth ', style: Theme.of(context).textTheme.bodyMedium),
                    Text(money(netWorth), style: Theme.of(context).textTheme.titleMedium),
                    if (nwTrend != null) ...[
                      const SizedBox(width: 8),
                      Text(
                        '${nwTrend >= 0 ? '↗' : '↘'} ${moneyShort(nwTrend.abs())} this year',
                        style: TextStyle(
                          color: nwTrend >= 0 ? Colors.green : Theme.of(context).colorScheme.error,
                        ),
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    const Text('😊'),
                    const SizedBox(width: 8),
                    Expanded(
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(4),
                        child: LinearProgressIndicator(value: (state.happiness / 1000).clamp(0, 1)),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text('${state.happiness}'),
                  ],
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),
        FilledButton(
          onPressed: disabled ? null : () => ref.read(gameNotifierProvider.notifier).dispatch(const AdvanceMonth()),
          style: FilledButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 16)),
          child: Text('End ${monthLabel(state.currentYear, state.currentMonth)} →'),
        ),
        const SizedBox(height: 8),
        Text(
          'Expect ${money(previewSalary, sign: true)} salary, '
          '${money(-previewTotalOut, sign: true)} costs · '
          'net ${money(previewNet, sign: true)}',
          style: Theme.of(context).textTheme.bodySmall,
        ),
        const SizedBox(height: 12),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text('Real-time mode (60s = 1 month)'),
            Switch(value: realtimeMode, onChanged: disabled ? null : (_) => toggleRealtime()),
          ],
        ),
        if (realtimeMode) LinearProgressIndicator(value: monthProgress),
        const SizedBox(height: 16),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Recent activity', style: Theme.of(context).textTheme.titleMedium),
                const SizedBox(height: 8),
                if (state.recentLog.isEmpty)
                  const Text('Nothing yet — End Turn to start the first month.')
                else
                  for (final entry in state.recentLog.take(6))
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 2),
                      child: Text(entry.text, style: Theme.of(context).textTheme.bodyMedium),
                    ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
