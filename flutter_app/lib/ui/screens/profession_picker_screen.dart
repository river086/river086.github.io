import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/data_repository.dart';
import '../../domain/models/data_tables.dart';
import '../../domain/models/game_command.dart';
import '../../state/game_notifier.dart';
import '../../state/ui_state.dart';

const _recommended = ['teacher_elementary', 'registered_nurse', 'electrician'];

class ProfessionPickerScreen extends ConsumerStatefulWidget {
  const ProfessionPickerScreen({super.key});

  @override
  ConsumerState<ProfessionPickerScreen> createState() => _ProfessionPickerScreenState();
}

class _ProfessionPickerScreenState extends ConsumerState<ProfessionPickerScreen> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final all = DataRepository.listProfessions();
    final q = _query.trim().toLowerCase();
    final filtered = q.isEmpty
        ? all
        : all.where((p) => p.id.contains(q) || p.data.title.toLowerCase().contains(q)).toList();
    final recommended = all.where((p) => _recommended.contains(p.id)).toList();
    final others = q.isEmpty ? filtered.where((p) => !_recommended.contains(p.id)).toList() : filtered;

    void start(String id) => ref.read(gameNotifierProvider.notifier).dispatch(StartGame(profession: id));

    return Scaffold(
      appBar: AppBar(
        title: const Text('Pick your career'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => ref.read(screenProvider.notifier).set(Screen.welcome),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(
            'Age 24, \$500 starting cash. Salary randomized within range.',
            style: Theme.of(context).textTheme.bodyMedium,
          ),
          const SizedBox(height: 16),
          if (q.isEmpty) ...[
            Text('⭐ Recommended for first-timers', style: Theme.of(context).textTheme.titleSmall),
            const SizedBox(height: 8),
            _ProfessionGrid(items: recommended, onPick: start),
            const SizedBox(height: 20),
          ],
          Text(q.isEmpty ? 'All ${all.length} careers' : 'Matching "$_query"',
              style: Theme.of(context).textTheme.titleSmall),
          const SizedBox(height: 8),
          TextField(
            decoration: const InputDecoration(
              hintText: 'Search by name…',
              prefixIcon: Icon(Icons.search),
              isDense: true,
              border: OutlineInputBorder(),
            ),
            onChanged: (v) => setState(() => _query = v),
          ),
          const SizedBox(height: 8),
          if (others.isEmpty)
            const Padding(padding: EdgeInsets.all(16), child: Text('No matches.'))
          else
            _ProfessionGrid(items: others, onPick: start),
        ],
      ),
    );
  }
}

class _ProfessionGrid extends StatelessWidget {
  const _ProfessionGrid({required this.items, required this.onPick});

  final List<({String id, ProfessionData data})> items;
  final ValueChanged<String> onPick;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        for (final item in items)
          SizedBox(
            width: 220,
            child: Card(
              child: InkWell(
                onTap: () => onPick(item.id),
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(item.data.title, style: Theme.of(context).textTheme.titleSmall),
                      const SizedBox(height: 4),
                      Text(
                        '\$${item.data.minSalary.round()}–\$${item.data.maxSalary.round()} '
                        '· ${(item.data.raise * 100).round()}% raise/yr',
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                      const SizedBox(height: 2),
                      if (item.data.studentLoan.principal > 0)
                        Text(
                          '\$${item.data.studentLoan.principal.round()} loan @ '
                          '${(item.data.studentLoan.annualRate * 100).round()}%',
                          style: Theme.of(context).textTheme.bodySmall,
                        )
                      else
                        Text('No student loan ✓', style: Theme.of(context).textTheme.bodySmall),
                    ],
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}
