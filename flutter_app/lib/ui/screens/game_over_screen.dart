import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/data_repository.dart';
import '../../domain/milestones.dart';
import '../../state/derived_providers.dart';
import '../../state/game_notifier.dart';
import '../format.dart';
import '../widgets/sparkline.dart';

class GameOverScreen extends ConsumerWidget {
  const GameOverScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(gameNotifierProvider);
    final netWorth = ref.watch(netWorthProvider);
    final series = [...state.yearHistory.map((s) => s.netWorth), netWorth];
    final monthsPlayed = (state.currentYear - 2000) * 12 + (state.currentMonth - 1);
    final profession = state.professionId == null ? null : DataRepository.getProfession(state.professionId!);

    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(24),
          children: [
            Text('🏁 Final Score', style: Theme.of(context).textTheme.headlineMedium, textAlign: TextAlign.center),
            if (state.gameOver != null)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Text(state.gameOver!.reason, textAlign: TextAlign.center),
              ),
            const SizedBox(height: 20),
            Wrap(
              alignment: WrapAlignment.center,
              spacing: 24,
              runSpacing: 12,
              children: [
                _Stat('Net worth', money(netWorth)),
                _Stat('Happiness', '${state.happiness} / 1000'),
                _Stat('Months played', '$monthsPlayed / 300'),
                _Stat('Achievements', '${state.achievements.length}'),
              ],
            ),
            if (profession != null)
              Padding(
                padding: const EdgeInsets.only(top: 12),
                child: Text('Played as ${profession.title}', textAlign: TextAlign.center),
              ),
            if (series.length >= 2) ...[
              const SizedBox(height: 20),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Your journey', style: Theme.of(context).textTheme.titleMedium),
                      const SizedBox(height: 8),
                      Sparkline(data: series, height: 120),
                    ],
                  ),
                ),
              ),
            ],
            if (state.achievements.isNotEmpty) ...[
              const SizedBox(height: 12),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Achievements earned', style: Theme.of(context).textTheme.titleMedium),
                      const SizedBox(height: 8),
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
            const SizedBox(height: 20),
            FilledButton(
              onPressed: () => ref.read(gameNotifierProvider.notifier).resetGame(),
              style: FilledButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 16)),
              child: const Text('Play Again'),
            ),
          ],
        ),
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat(this.label, this.value);

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(label, style: Theme.of(context).textTheme.labelMedium),
        Text(value, style: Theme.of(context).textTheme.titleLarge),
      ],
    );
  }
}
