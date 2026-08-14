import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/milestones.dart';
import '../../state/derived_providers.dart';
import '../../state/game_notifier.dart';
import '../format.dart';
import '../widgets/sparkline.dart';

class StatsTab extends ConsumerWidget {
  const StatsTab({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(gameNotifierProvider);
    final netWorth = ref.watch(netWorthProvider);
    final netWorthSeries = [...state.yearHistory.map((s) => s.netWorth), netWorth];
    final happinessSeries = [...state.yearHistory.map((s) => s.happiness.toDouble()), state.happiness.toDouble()];

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Net worth over time', style: Theme.of(context).textTheme.titleMedium),
                Text(money(netWorth), style: Theme.of(context).textTheme.headlineSmall),
                const SizedBox(height: 8),
                Sparkline(data: netWorthSeries, height: 90),
                const SizedBox(height: 4),
                Text(
                  state.yearHistory.isEmpty
                      ? 'Complete your first year to see the curve.'
                      : 'Tracking ${state.yearHistory.length + 1} data points (annual + current).',
                  style: Theme.of(context).textTheme.bodySmall,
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
                Text('Happiness over time', style: Theme.of(context).textTheme.titleMedium),
                const SizedBox(height: 8),
                Sparkline(data: happinessSeries, height: 60),
                const SizedBox(height: 4),
                Text('Currently ${state.happiness}/1000', style: Theme.of(context).textTheme.bodySmall),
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
                Text('Achievements (${state.achievements.length})', style: Theme.of(context).textTheme.titleMedium),
                const SizedBox(height: 8),
                if (state.achievements.isEmpty)
                  const Text('No achievements yet. Most unlock at year-end.')
                else
                  Wrap(
                    spacing: 12,
                    runSpacing: 12,
                    children: [
                      for (final id in state.achievements)
                        if (milestoneById(id) case final m?)
                          SizedBox(
                            width: 96,
                            child: Column(
                              children: [
                                Text(m.emoji, style: const TextStyle(fontSize: 28)),
                                Text(m.label, textAlign: TextAlign.center, style: Theme.of(context).textTheme.bodySmall),
                              ],
                            ),
                          ),
                    ],
                  ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
