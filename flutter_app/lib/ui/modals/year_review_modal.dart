import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/milestones.dart';
import '../../domain/models/game_event.dart';
import '../../state/game_notifier.dart';
import '../format.dart';

class YearReviewModal extends ConsumerWidget {
  const YearReviewModal({super.key, required this.event});

  final YearEnded event;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final snap = event.snapshot;
    final state = ref.watch(gameNotifierProvider);
    final priorIndex = state.yearHistory.indexWhere((s) => s.year == snap.year);
    final prior = priorIndex > 0 ? state.yearHistory[priorIndex - 1] : null;
    final change = prior == null ? null : snap.netWorth - prior.netWorth;

    return AlertDialog(
      title: Column(
        children: [
          Text('🎂 You\'re now ${state.ageYears}', style: Theme.of(context).textTheme.bodyMedium),
          Text('${snap.year} in review'),
        ],
      ),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _Row('Net worth', money(snap.netWorth)),
          if (change != null)
            _Row(
              'Change vs last year',
              money(change, sign: true),
              color: change >= 0 ? Colors.green : Theme.of(context).colorScheme.error,
            ),
          _Row('Cash on hand', money(snap.cash)),
          _Row('Annual salary', money(snap.grossAnnual)),
          _Row('Happiness', '${snap.happiness}/1000'),
          if (event.newAchievements.isNotEmpty) ...[
            const SizedBox(height: 12),
            Text('🏆 New achievements', style: Theme.of(context).textTheme.titleSmall),
            for (final id in event.newAchievements)
              if (milestoneById(id) case final m?) Text('${m.emoji} ${m.label}'),
          ],
        ],
      ),
      actions: [
        FilledButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text('Continue to ${snap.year + 1}'),
        ),
      ],
    );
  }
}

class _Row extends StatelessWidget {
  const _Row(this.label, this.value, {this.color});

  final String label;
  final String value;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label),
          Text(value, style: Theme.of(context).textTheme.titleSmall?.copyWith(color: color)),
        ],
      ),
    );
  }
}
