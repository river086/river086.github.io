import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/milestones.dart';
import '../../domain/models/game_command.dart';
import '../../domain/models/psp_system.dart';
import '../../state/derived_providers.dart';
import '../../state/game_notifier.dart';
import '../format.dart';
import '../modals/psp_dialogs.dart';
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
        if (state.pspSystem != null) ...[
          const SizedBox(height: 12),
          _PspCard(psp: state.pspSystem!, disabled: state.gameOver != null),
        ],
      ],
    );
  }
}

class _PspCard extends ConsumerWidget {
  const _PspCard({required this.psp, required this.disabled});

  final PspSystem psp;
  final bool disabled;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    void dispatch(GameCommand command) => ref.read(gameNotifierProvider.notifier).dispatch(command);

    Future<void> onNewProject() async {
      final name = await showProjectNameDialog(context);
      if (name == null) return; // cancelled -- do nothing, never fall back to a default
      dispatch(PspProjectCreate(name: name));
    }

    Future<void> onNewTask() async {
      final task = await showTaskDialog(context);
      if (task == null) return;
      dispatch(PspTaskAdd(title: task.title, estimateHours: task.hours));
    }

    Future<void> onRecordTime() async {
      final hours = await showRecordTimeDialog(context);
      if (hours == null) return;
      dispatch(PspRecordTime(hours: hours));
    }

    Future<void> onRecordDefects() async {
      final result = await showRecordDefectsDialog(context);
      if (result == null) return;
      dispatch(PspRecordDefects(defects: result.defects, loc: result.loc));
    }

    final canConsult = !disabled &&
        psp.monthsSinceLastConsult >= 6 &&
        psp.productivityScore >= 70 &&
        psp.qualityScore >= 65;

    return Card(
      color: Theme.of(context).colorScheme.secondaryContainer,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('🎓 Personal Software Process', style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 8),
            _PspStat('Productivity', '${psp.productivityScore.toStringAsFixed(0)} / 100'),
            _PspStat('Quality', '${psp.qualityScore.toStringAsFixed(0)} / 100'),
            _PspStat('Defect rate', '${psp.defectRate.toStringAsFixed(1)} / 1k LOC'),
            _PspStat('Projects', '${psp.completedProjects} / ${psp.totalProjects}'),
            _PspStat('Hours logged', psp.totalHoursTracked.toStringAsFixed(0)),
            _PspStat('Consulting earned', money(psp.consultingIncome)),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                OutlinedButton(onPressed: disabled ? null : onNewProject, child: const Text('+ Project')),
                OutlinedButton(onPressed: disabled ? null : onNewTask, child: const Text('+ Task')),
                OutlinedButton(onPressed: disabled ? null : onRecordTime, child: const Text('Record time')),
                OutlinedButton(onPressed: disabled ? null : onRecordDefects, child: const Text('Record defects')),
                FilledButton(
                  onPressed: canConsult ? () => dispatch(const PspConsult()) : null,
                  child: const Text('💼 Consult'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _PspStat extends StatelessWidget {
  const _PspStat(this.label, this.value);

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [Text(label), Text(value, style: Theme.of(context).textTheme.titleSmall)],
      ),
    );
  }
}
