import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/data_repository.dart';
import '../../state/game_notifier.dart';
import '../../state/ui_state.dart';
import '../format.dart';
import '../tabs/assets_tab.dart';
import '../tabs/home_tab.dart';
import '../tabs/invest_tab.dart';
import '../tabs/money_tab.dart';
import '../tabs/stats_tab.dart';

class GameShell extends ConsumerWidget {
  const GameShell({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(gameNotifierProvider);
    final tab = ref.watch(tabProvider);
    final profession = state.professionId == null ? null : DataRepository.getProfession(state.professionId!);

    return Scaffold(
      appBar: AppBar(
        title: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(profession?.title ?? '—', overflow: TextOverflow.ellipsis),
            Text(monthLabel(state.currentYear, state.currentMonth), style: Theme.of(context).textTheme.bodyMedium),
          ],
        ),
        automaticallyImplyLeading: false,
      ),
      body: switch (tab) {
        GameTab.home => const HomeTab(),
        GameTab.money => const MoneyTab(),
        GameTab.invest => const InvestTab(),
        GameTab.assets => const AssetsTab(),
        GameTab.stats => const StatsTab(),
      },
      bottomNavigationBar: NavigationBar(
        selectedIndex: tab.index,
        onDestinationSelected: (i) => ref.read(tabProvider.notifier).set(GameTab.values[i]),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.home_outlined), selectedIcon: Icon(Icons.home), label: 'Home'),
          NavigationDestination(
            icon: Icon(Icons.account_balance_wallet_outlined),
            selectedIcon: Icon(Icons.account_balance_wallet),
            label: 'Money',
          ),
          NavigationDestination(
            icon: Icon(Icons.trending_up_outlined),
            selectedIcon: Icon(Icons.trending_up),
            label: 'Invest',
          ),
          NavigationDestination(
            icon: Icon(Icons.directions_car_outlined),
            selectedIcon: Icon(Icons.directions_car),
            label: 'Assets',
          ),
          NavigationDestination(icon: Icon(Icons.bar_chart_outlined), selectedIcon: Icon(Icons.bar_chart), label: 'Stats'),
        ],
      ),
    );
  }
}
